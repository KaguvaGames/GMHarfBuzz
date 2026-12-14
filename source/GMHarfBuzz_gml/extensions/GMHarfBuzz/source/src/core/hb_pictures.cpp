#include "hb_core.h"
#include "hb_sdf.h"

#include <algorithm>
#include <cmath>
#if !defined(GMHB_NO_COLOR)
#include <hb-raster.h>
#include "gmhb_png.h"
#endif

namespace gmhb
{
namespace
{
// Texels per em. A letter is stretched by a third at most, up to the largest size
constexpr int SIZES[] = {48, 96, 192};
constexpr int COLOR_SIZES[] = {40, 80, 160};
constexpr float STRETCH = 4.0f / 3.0f;

float limit(bool color, int s) { return color ? static_cast<float>(COLOR_SIZES[s]) : static_cast<float>(SIZES[s]) * STRETCH; }
int size_for(bool color, float pixels) { return pixels <= limit(color, 0) ? 0 : pixels <= limit(color, 1) ? 1 : 2; }

struct Pen
{
    Outline* outline;
    float scale;
    Point at(float x, float y) const { return {x * scale, -y * scale}; }
};

hb_draw_funcs_t* draw_funcs()
{
    static hb_draw_funcs_t* f = []
    {
        hb_draw_funcs_t* d = hb_draw_funcs_create();
        hb_draw_funcs_set_move_to_func(d, [](hb_draw_funcs_t*, void* p, hb_draw_state_t*, float x, float y, void*)
        { const Pen& pen = *static_cast<Pen*>(p); pen.outline->move(pen.at(x, y)); }, nullptr, nullptr);
        hb_draw_funcs_set_line_to_func(d, [](hb_draw_funcs_t*, void* p, hb_draw_state_t*, float x, float y, void*)
        { const Pen& pen = *static_cast<Pen*>(p); pen.outline->line(pen.at(x, y)); }, nullptr, nullptr);
        hb_draw_funcs_set_quadratic_to_func(d, [](hb_draw_funcs_t*, void* p, hb_draw_state_t*, float cx, float cy, float x, float y, void*)
        { const Pen& pen = *static_cast<Pen*>(p); pen.outline->quadratic(pen.at(cx, cy), pen.at(x, y)); }, nullptr, nullptr);
        hb_draw_funcs_set_cubic_to_func(d, [](hb_draw_funcs_t*, void* p, hb_draw_state_t*, float ax, float ay, float bx, float by, float x, float y, void*)
        { const Pen& pen = *static_cast<Pen*>(p); pen.outline->cubic(pen.at(ax, ay), pen.at(bx, by), pen.at(x, y)); }, nullptr, nullptr);
        hb_draw_funcs_set_close_path_func(d, [](hb_draw_funcs_t*, void* p, hb_draw_state_t*, void*)
        { static_cast<Pen*>(p)->outline->close(); }, nullptr, nullptr);
        hb_draw_funcs_make_immutable(d);
        return d;
    }();
    return f;
}

#if !defined(GMHB_NO_COLOR)
// Pictures (CBDT, sbix): the file has PNGs
bool from_png(const Font& font, std::uint32_t glyph, float pixels, ColorPicture& out)
{
    hb_font_set_ppem(font.font, static_cast<unsigned>(pixels), static_cast<unsigned>(pixels));
    hb_blob_t* png = hb_ot_color_glyph_reference_png(font.font, glyph);
    unsigned n = 0;
    const char* bytes = hb_blob_get_data(png, &n);
    int w = 0, h = 0;
    std::uint8_t* read = n > 0 ? gmhb_png_read(bytes, static_cast<int>(n), &w, &h) : nullptr;
    hb_blob_destroy(png);
    hb_glyph_extents_t e{};
    if (read == nullptr || w < 1 || h < 1 || !hb_font_get_glyph_extents(font.font, glyph, &e) || e.width <= 0) { gmhb_png_free(read); return false; }
    std::vector<std::uint8_t> a(read, read + static_cast<std::size_t>(w) * static_cast<std::size_t>(h) * 4);
    gmhb_png_free(read);
    for (std::size_t i = 0; i < a.size(); i += 4)
        for (std::size_t k = 0; k < 3; ++k) a[i + k] = static_cast<std::uint8_t>((a[i + k] * a[i + 3] + 127) / 255);
    // Halved while it is twice as large as needed: the graphics card alone would skip texels
    const float wanted = static_cast<float>(e.width) / font.units * pixels;
    while (static_cast<float>(w) >= wanted * 2 && w > 1 && h > 1)
    {
        const std::size_t w2 = static_cast<std::size_t>(w / 2), h2 = static_cast<std::size_t>(h / 2), row = static_cast<std::size_t>(w) * 4;
        std::vector<std::uint8_t> b(w2 * h2 * 4);
        for (std::size_t y = 0; y < h2; ++y)
            for (std::size_t x = 0; x < w2 * 4; ++x)
            {
                const std::size_t i = y * 2 * row + x / 4 * 8 + x % 4;
                b[y * w2 * 4 + x] = static_cast<std::uint8_t>((a[i] + a[i + 4] + a[i + row] + a[i + row + 4] + 2) / 4);
            }
        a.swap(b);
        w /= 2;
        h /= 2;
    }
    out.texel = static_cast<float>(e.width) / font.units / static_cast<float>(w);
    out.left = static_cast<int>(std::lround(static_cast<float>(e.x_bearing) / font.units / out.texel));
    out.top = static_cast<int>(std::lround(static_cast<float>(-e.y_bearing) / font.units / out.texel));
    out.width = w;
    out.height = h;
    out.texels.swap(a);
    return true;
}

// Vectors (COLR): HarfBuzz paints them
bool from_paint(const Font& font, std::uint32_t glyph, float pixels, ColorPicture& out)
{
    static hb_raster_paint_t* paint = hb_raster_paint_create_or_fail();
    hb_glyph_extents_t e{};
    if (paint == nullptr || !hb_font_get_glyph_extents(font.font, glyph, &e) || e.width == 0 || e.height == 0) return false;
    const float k = pixels / font.units;
    hb_raster_paint_reset(paint);
    hb_raster_paint_set_transform(paint, k, 0, 0, k, 0, 0);
    hb_raster_paint_set_foreground(paint, HB_COLOR(255, 255, 255, 255));
    const float left = static_cast<float>(e.x_bearing) * k, top = static_cast<float>(e.y_bearing) * k;
    const float right = left + static_cast<float>(e.width) * k, bottom = top + static_cast<float>(e.height) * k;
    hb_raster_extents_t box{};
    box.x_origin = static_cast<int>(std::floor(left)) - 1;
    box.y_origin = static_cast<int>(std::floor(bottom)) - 1;
    box.width = static_cast<unsigned>(static_cast<int>(std::ceil(right)) + 1 - box.x_origin);
    box.height = static_cast<unsigned>(static_cast<int>(std::ceil(top)) + 1 - box.y_origin);
    if (box.width > 1000 || box.height > 1000) return false;
    hb_raster_paint_set_extents(paint, &box);
    if (!hb_raster_paint_glyph_or_fail(paint, font.font, glyph)) return false;
    hb_raster_image_t* image = hb_raster_paint_render(paint);
    if (image == nullptr) return false;
    hb_raster_image_get_extents(image, &box);
    const std::uint8_t* from = hb_raster_image_get_buffer(image);
    const bool good = from != nullptr && hb_raster_image_get_format(image) == HB_RASTER_FORMAT_BGRA32 && box.width > 0 && box.height > 0;
    if (good)
    {
        out.width = static_cast<int>(box.width);
        out.height = static_cast<int>(box.height);
        out.left = box.x_origin;
        out.top = -(box.y_origin + out.height);
        out.texel = 1 / pixels;
        out.texels.resize(static_cast<std::size_t>(box.width) * box.height * 4);
        for (std::size_t y = 0; y < box.height; ++y)
        {
            const std::uint8_t* a = from + (box.height - 1 - y) * box.stride; // its first row is the lowest one
            std::uint8_t* b = out.texels.data() + y * box.width * 4;
            for (std::size_t x = 0; x < box.width; ++x, a += 4, b += 4) { b[0] = a[2]; b[1] = a[1]; b[2] = a[0]; b[3] = a[3]; }
        }
    }
    hb_raster_paint_recycle_image(paint, image);
    return good;
}
#endif
}

bool color_picture(const Font& font, std::uint32_t glyph, float pixels, ColorPicture& out)
{
#if defined(GMHB_NO_COLOR)
    (void)font; (void)glyph; (void)pixels; (void)out;
    return false;
#else
    return font.emoji == Emoji::Pictures ? from_png(font, glyph, pixels, out) : font.emoji == Emoji::Vector && from_paint(font, glyph, pixels, out);
#endif
}

Glyphs& glyphs()
{
    static Glyphs* g = new Glyphs; // never destroyed: fonts may be freed after it
    return *g;
}

void Glyphs::same(const Font& font, float pixels, float& low, float& high)
{
    const bool color = font.emoji != Emoji::None;
    const int s = size_for(color, pixels);
    low = s == 0 ? 0 : limit(color, s - 1);
    high = s == 2 ? 1e9f : limit(color, s);
}

const Picture* Glyphs::get(const Font& font, std::uint32_t glyph, float pixels, std::uint64_t protect)
{
    const bool color = font.emoji != Emoji::None;
    // When there is no room for the right size, a smaller one is better than nothing
    for (int s = size_for(color, pixels); s >= 0; --s)
    {
        const std::uint64_t key = static_cast<std::uint64_t>(font.id) << 34 | static_cast<std::uint64_t>(s) << 32 | glyph;
        Picture& p = all_[key];
        if (p.empty) return &p;
        if (p.place.page >= 0 && p.place.page < atlas.pages() && atlas.generation(p.place.page) == p.generation)
        {
            atlas.use(p.place.page);
            return &p;
        }
        ColorPicture c;
        const bool colored = color && color_picture(font, glyph, static_cast<float>(COLOR_SIZES[s]), c);
        if (!colored)
        {
            Outline o;
            Pen pen{&o, static_cast<float>(SIZES[s]) / font.units};
            hb_font_draw_glyph(font.font, glyph, draw_funcs(), &pen);
            o.close();
            Field f = make_field(o, static_cast<int>(static_cast<float>(SIZES[s]) * RANGE));
            if (f.texels.empty()) { p.empty = true; return &p; }
            c.left = f.left;
            c.top = f.top;
            c.width = f.width;
            c.height = f.height;
            c.texel = 1.0f / static_cast<float>(SIZES[s]);
            c.texels = std::move(f.texels);
        }
        const Place at = atlas.add(c.texels.data(), c.width, c.height, colored, protect);
        if (atlas.evictions() != swept_)
        {
            // What was on the emptied page is gone
            swept_ = atlas.evictions();
            for (auto i = all_.begin(); i != all_.end();)
            {
                const Picture& q = i->second;
                if (&q != &p && !q.empty && (q.place.page < 0 || atlas.generation(q.place.page) != q.generation)) i = all_.erase(i);
                else ++i;
            }
        }
        if (at.page < 0) { all_.erase(key); continue; }
        p.place = at;
        p.generation = atlas.generation(at.page);
        p.left = static_cast<float>(c.left);
        p.top = static_cast<float>(c.top);
        p.texel = c.texel;
        ++made_;
        return &p;
    }
    return nullptr;
}

void Glyphs::forget(std::uint32_t font)
{
    for (auto i = all_.begin(); i != all_.end();)
    {
        if (i->first >> 34 == font) i = all_.erase(i);
        else ++i;
    }
}

void Glyphs::clear()
{
    all_.clear();
    atlas.clear();
}
}
