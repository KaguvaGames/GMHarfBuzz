#include "hb_atlas.h"

#include <algorithm>
#include <cstddef>
#include <cstring>

namespace gmhb
{
namespace
{
constexpr int GAP = 1;   // texels between pictures, so that smoothing never reaches the next one
constexpr int STEP = 8;  // shelves have few different heights: a later letter of about the same size fits
}

void Atlas::configure(int size, int max_pages)
{
    size_ = size;
    max_pages_ = max_pages;
    clear();
}

void Atlas::clear()
{
    const bool same = pages_.empty() || pages_[0].texels.size() == static_cast<std::size_t>(size_) * static_cast<std::size_t>(size_) * 4;
    if (!same || pages() > max_pages_) pages_.clear();
    for (Page& p : pages_) if (p.filled > 0) reset(p, p.color);
}

void Atlas::reset(Page& page, bool color)
{
    page.color = color;
    for (Layer& l : page.layers) { l.shelves.clear(); l.bottom = 0; }
    std::fill(page.texels.begin(), page.texels.end(), std::uint8_t{0});
    page.filled = 0;
    // Old pictures are still on the graphics card, also in the gaps between the new ones: send all of it
    page.x0 = page.y0 = 0;
    page.x1 = page.y1 = size_;
    page.generation = ++generations_;
}

bool Atlas::place(Page& page, int layer, int width, int height, Place& out) const
{
    Layer& l = page.layers[layer < 0 ? 0 : layer];
    const int w = width + GAP, h = height + GAP;
    Shelf* best = nullptr;
    for (Shelf& s : l.shelves)
        if (s.height >= h && s.x + w <= size_ && (best == nullptr || s.height < best->height)) best = &s;
    const int tall = std::min((h + STEP - 1) / STEP * STEP, size_ - l.bottom);
    // A shelf that is much too high is only used when there is no room for a new one
    if ((best == nullptr || best->height > tall + STEP) && tall >= h && w <= size_)
    {
        l.shelves.push_back({l.bottom, tall, 0});
        l.bottom += tall;
        best = &l.shelves.back();
    }
    if (best == nullptr) return false;
    out.layer = layer;
    out.x = best->x;
    out.y = best->y;
    out.width = width;
    out.height = height;
    best->x += w;
    return true;
}

bool Atlas::find(int page, int width, int height, bool color, Place& out)
{
    Page& p = pages_[static_cast<std::size_t>(page)];
    if (p.color != color) return false;
    for (int layer = color ? -1 : 0; layer < (color ? 0 : 4); ++layer)
        if (place(p, layer, width, height, out)) { out.page = page; return true; }
    return false;
}

Place Atlas::add(const std::uint8_t* texels, int width, int height, bool color, std::uint64_t protect)
{
    Place at;
    if (width <= 0 || height <= 0 || width + GAP > size_ || height + GAP > size_) return at;
    for (int i = 0; i < pages() && at.page < 0; ++i) find(i, width, height, color, at);
    if (at.page < 0 && pages() < max_pages_)
    {
        Page p;
        p.color = color;
        p.generation = ++generations_;
        p.texels.resize(static_cast<std::size_t>(size_) * static_cast<std::size_t>(size_) * 4);
        pages_.push_back(std::move(p));
        find(pages() - 1, width, height, color, at);
    }
    if (at.page < 0)
    {
        int oldest = -1;
        for (int i = 0; i < pages(); ++i)
            if (pages_[static_cast<std::size_t>(i)].used < protect && (oldest < 0 || pages_[static_cast<std::size_t>(i)].used < pages_[static_cast<std::size_t>(oldest)].used)) oldest = i;
        if (oldest < 0) return at;
        reset(pages_[static_cast<std::size_t>(oldest)], color);
        ++evictions_;
        find(oldest, width, height, color, at);
    }
    Page& p = pages_[static_cast<std::size_t>(at.page)];
    const std::size_t line = static_cast<std::size_t>(size_) * 4, w = static_cast<std::size_t>(width);
    for (int y = 0; y < height; ++y)
    {
        std::uint8_t* to = p.texels.data() + static_cast<std::size_t>(at.y + y) * line + static_cast<std::size_t>(at.x) * 4;
        const std::uint8_t* from = texels + static_cast<std::size_t>(y) * w * (color ? 4 : 1);
        if (color) std::memcpy(to, from, w * 4);
        else for (std::size_t x = 0; x < w; ++x) to[x * 4 + static_cast<std::size_t>(at.layer)] = from[x];
    }
    p.filled += static_cast<double>(width + GAP) * (height + GAP);
    p.used = clock_;
    if (p.x1 == p.x0) { p.x0 = at.x; p.y0 = at.y; p.x1 = at.x + width; p.y1 = at.y + height; }
    else { p.x0 = std::min(p.x0, at.x); p.y0 = std::min(p.y0, at.y); p.x1 = std::max(p.x1, at.x + width); p.y1 = std::max(p.y1, at.y + height); }
    return at;
}

bool Atlas::next_change(Part& part)
{
    for (int i = 0; i < pages(); ++i)
    {
        Page& p = pages_[static_cast<std::size_t>(i)];
        if (p.x1 == p.x0) continue;
        part = {i, p.x0, p.y0, p.x1 - p.x0, p.y1 - p.y0};
        p.x0 = p.x1 = p.y0 = p.y1 = 0;
        return true;
    }
    return false;
}

void Atlas::read(const Part& part, std::uint8_t* out) const
{
    const Page& p = pages_[static_cast<std::size_t>(part.page)];
    const std::size_t line = static_cast<std::size_t>(part.width) * 4;
    for (int y = 0; y < part.height; ++y)
        std::memcpy(out + static_cast<std::size_t>(y) * line, p.texels.data() + (static_cast<std::size_t>(part.y + y) * static_cast<std::size_t>(size_) + static_cast<std::size_t>(part.x)) * 4, line);
}

void Atlas::lost(int page)
{
    if (page < 0 || page >= pages()) return;
    Page& p = pages_[static_cast<std::size_t>(page)];
    p.x0 = p.y0 = 0;
    p.x1 = p.y1 = size_;
}

double Atlas::used() const
{
    double all = 0, room = 0;
    for (const Page& p : pages_) { all += p.filled; room += static_cast<double>(size_) * size_ * (p.color ? 1 : 4); }
    return room > 0 ? all / room : 0;
}
}
