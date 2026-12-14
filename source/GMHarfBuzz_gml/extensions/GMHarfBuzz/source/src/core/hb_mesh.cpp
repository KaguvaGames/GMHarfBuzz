// The triangles of a layout: shadows first, then outlines, then the letters
#include "hb_core.h"

#include <algorithm>
#include <cmath>

namespace gmhb
{
namespace
{
std::uint64_t versions = 0;

std::uint32_t paint(std::uint32_t color, float alpha)
{
    return (color & 0xFFFFFF) | static_cast<std::uint32_t>(std::lround(std::clamp(alpha, 0.0f, 1.0f) * 255)) << 24;
}

struct Quad
{
    std::int32_t pass, page;
    float x0, y0, x1, y1, u0, v0, u1, v1;
    std::uint32_t letter, color;
    int kind;
    float range, grow, blur;
};
}

std::uint64_t Layout::mesh(float scale, bool& full)
{
    update();
    Atlas& atlas = gmhb::glyphs().atlas;
    atlas.tick();
    bool good = version_ != 0 && !full_ && scale > scale_low_ && scale <= scale_high_;
    for (const Seen& s : seen_) good = good && s.page < atlas.pages() && atlas.generation(s.page) == s.generation;
    if (good) for (const Seen& s : seen_) atlas.use(s.page);
    else
    {
        build(scale, full_);
        version_ = ++versions;
    }
    full = full_;
    return version_;
}

void Layout::build(float scale, bool& full)
{
    Glyphs& all = gmhb::glyphs();
    Atlas& atlas = all.atlas;
    const std::uint64_t protect = atlas.now();
    full = false;
    scale_low_ = 0;
    scale_high_ = 1e9f;
    std::vector<Quad> quads;
    quads.reserve(glyphs_.size() + decorations_.size());

    const auto add = [&](const Quad& q, const Style& s, bool picture)
    {
        const float most = s.size * RANGE;
        const float outline = picture ? 0 : std::clamp(s.outline, 0.0f, most);
        if (s.shadow_alpha > 0)
        {
            Quad d = q;
            d.pass = 0;
            d.x0 += s.shadow_x; d.x1 += s.shadow_x; d.y0 += s.shadow_y; d.y1 += s.shadow_y;
            d.color = paint(s.shadow_color, s.shadow_alpha * s.alpha);
            d.kind = picture ? KIND_SHADOW_OF_COLOR : q.kind & 7;
            d.grow = outline;
            d.blur = std::clamp(s.shadow_blur, 0.0f, most);
            quads.push_back(d);
        }
        if (outline > 0 && s.outline_alpha > 0)
        {
            Quad d = q;
            d.pass = 1;
            d.color = paint(s.outline_color, s.outline_alpha * s.alpha);
            d.kind = q.kind & 7;
            d.grow = outline;
            if (q.page < 0) { d.x0 -= outline; d.x1 += outline; d.y0 -= outline; d.y1 += outline; } // underlines
            quads.push_back(d);
        }
        quads.push_back(q);
    };

    for (const Decoration& d : decorations_)
    {
        const Style& s = styles_[d.style];
        add({2, -1, d.x0, d.y0, d.x1, d.y1, 0, 0, 0, 0, d.first, paint(s.color < 0 ? 0xFFFFFF : static_cast<std::uint32_t>(s.color), s.alpha),
             KIND_SOLID + (s.color < 0 ? KIND_TINTED : 0), s.size * RANGE, 0, 0}, s, false);
    }
    const float texel = 1.0f / static_cast<float>(atlas.size());
    for (const Glyph& g : glyphs_)
    {
        const Style& s = styles_[g.style];
        float low = 0, high = 0;
        Glyphs::same(*g.font, s.size * scale, low, high);
        scale_low_ = std::max(scale_low_, low / s.size);
        scale_high_ = std::min(scale_high_, high / s.size);
        const Picture* p = all.get(*g.font, g.glyph, s.size * scale, protect);
        if (p == nullptr) { full = true; continue; }
        if (p->empty) continue;
        const float k = p->texel * s.size;
        const bool picture = p->place.layer < 0, tinted = !picture && s.color < 0;
        const float x = g.x + p->left * k, y = g.y + p->top * k;
        const float u = static_cast<float>(p->place.x) * texel, v = static_cast<float>(p->place.y) * texel;
        add({2, p->place.page, x, y, x + static_cast<float>(p->place.width) * k, y + static_cast<float>(p->place.height) * k, u, v,
             u + static_cast<float>(p->place.width) * texel, v + static_cast<float>(p->place.height) * texel, g.first,
             paint(picture || tinted ? 0xFFFFFF : static_cast<std::uint32_t>(s.color), s.alpha), picture ? KIND_COLOR : p->place.layer + (tinted ? KIND_TINTED : 0),
             s.size * RANGE, 0, 0}, s, picture);
    }

    // Underlines need no page: they join the first one of their pass, or any
    std::stable_sort(quads.begin(), quads.end(), [](const Quad& a, const Quad& b) { return a.pass != b.pass ? a.pass < b.pass : a.page < b.page; });
    for (std::size_t i = quads.size(); i-- > 0;) if (quads[i].page < 0 && i + 1 < quads.size()) quads[i].page = quads[i + 1].page;
    for (std::size_t i = 1; i < quads.size(); ++i) if (quads[i].page < 0) quads[i].page = quads[i - 1].page;

    vertices_.clear();
    batches_.clear();
    seen_.clear();
    vertices_.reserve(quads.size() * 6);
    for (const Quad& q : quads)
    {
        if (batches_.empty() || batches_.back().page != q.page) batches_.push_back({q.page, static_cast<std::uint32_t>(vertices_.size()), 0});
        batches_.back().count += 6;
        if (q.page >= 0 && std::none_of(seen_.begin(), seen_.end(), [&](const Seen& s) { return s.page == q.page; })) seen_.push_back({q.page, atlas.generation(q.page)});
        const float letter = static_cast<float>(q.letter), kind = static_cast<float>(q.kind);
        const Vertex a{q.x0, q.y0, letter, q.u0, q.v0, q.color, kind, q.range, q.grow, q.blur}, b{q.x1, q.y0, letter, q.u1, q.v0, q.color, kind, q.range, q.grow, q.blur};
        const Vertex c{q.x0, q.y1, letter, q.u0, q.v1, q.color, kind, q.range, q.grow, q.blur}, d{q.x1, q.y1, letter, q.u1, q.v1, q.color, kind, q.range, q.grow, q.blur};
        vertices_.insert(vertices_.end(), {a, b, c, b, d, c});
    }
}
}
