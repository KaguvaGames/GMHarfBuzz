// GMHarfBuzz's functions for GameMaker, over the engine in src/core. spec.gmidl describes each of them
#include "GMHarfBuzz_native.h"

#include "core/hb_core.h"

#include <algorithm>
#include <cmath>
#include <cstring>
#include <map>
#include <set>

using namespace gmhb;
using gm::wire::GMBuffer;
using gm::wire::GMFunction;

namespace
{
constexpr const char* VERSION = "1.0.0";
enum Code : std::int32_t { Ok = 0, InvalidHandle = -1, InvalidArgument = -2, NotAFont = -3, BufferTooSmall = -5, AtlasFull = -7 };

struct Store
{
    std::map<std::uint64_t, FontRef> fonts;
    std::vector<std::weak_ptr<Font>> dead; // destroyed, perhaps still in use by layouts or as fallbacks
    std::map<std::uint64_t, std::unique_ptr<Layout>> layouts;
    std::uint64_t next_layout = 1;
    std::vector<std::uint8_t> result; // the answer that waits for __harfbuzz_result_read
    std::int32_t code = Ok;
    std::string error;
};
// Never destroyed: other static objects may still need it when the game ends
Store& store() { static Store* s = new Store; return *s; }

std::int32_t succeed() { store().code = Ok; store().error.clear(); return Ok; }
std::int32_t fail(Code code, std::string why) { store().code = code; store().error = std::move(why); return code; }
double nothing(Code code, std::string why) { fail(code, std::move(why)); return 0; }

FontRef font_of(double id)
{
    const auto f = id > 0 ? store().fonts.find(static_cast<std::uint64_t>(id)) : store().fonts.end();
    if (f != store().fonts.end()) { succeed(); return f->second; }
    fail(InvalidHandle, "there is no font " + std::to_string(static_cast<std::int64_t>(id)));
    return nullptr;
}

Layout* layout_of(double id)
{
    const auto l = id > 0 ? store().layouts.find(static_cast<std::uint64_t>(id)) : store().layouts.end();
    if (l != store().layouts.end()) { succeed(); return l->second.get(); }
    fail(InvalidHandle, "there is no layout " + std::to_string(static_cast<std::int64_t>(id)));
    return nullptr;
}

double keep(FontRef f)
{
    const std::uint32_t id = f->id;
    store().fonts[id] = std::move(f);
    succeed();
    return id;
}

// Two fonts can be each other's fallback, which would keep both for ever after they were destroyed
void free_unused()
{
    Store& s = store();
    s.dead.erase(std::remove_if(s.dead.begin(), s.dead.end(), [](const auto& f) { return f.expired(); }), s.dead.end());
    if (s.dead.empty()) return;
    std::set<const Font*> used;
    std::vector<const Font*> open;
    const auto use = [&](const Font* f) { if (f != nullptr && used.insert(f).second) open.push_back(f); };
    for (const auto& f : s.fonts) use(f.second.get());
    for (const auto& l : s.layouts) l.second->each_font(use);
    while (!open.empty())
    {
        const Font* f = open.back();
        open.pop_back();
        for (const Font::Fallback& b : f->fallbacks) use(b.font.get());
    }
    std::vector<Font::Fallback> kept; // freed at the end, not while we look at them
    for (const auto& w : s.dead)
        if (const FontRef f = w.lock(); f && used.count(f.get()) == 0)
        {
            kept.insert(kept.end(), f->fallbacks.begin(), f->fallbacks.end());
            f->fallbacks.clear();
        }
}

// HTML5: GameMaker's buffers are copied into WebAssembly's memory and back. These two say how much of one
#if defined(__EMSCRIPTEN__)
extern "C" void gmhb_reading(const void* p, double from, double size);
extern "C" void gmhb_written(const void* p, double from, double size);
void reading(const GMBuffer& b, double from, double size) { gmhb_reading(b.data(), from, size); }
void written(const GMBuffer& b, double from, double size) { gmhb_written(b.data(), from, size); }
#else
void reading(const GMBuffer&, double, double) {}
void written(const GMBuffer&, double, double) {}
#endif

// Part of a buffer that has to be inside it. size -1 = to the end
std::string_view part(const GMBuffer& b, double offset, double size)
{
    const double all = static_cast<double>(b.length());
    if (b.data() == nullptr) { fail(InvalidArgument, "this is not a buffer, or it is empty"); return {}; }
    if (size < 0) size = all - offset;
    if (!(offset >= 0) || !(size > 0) || offset + size > all)
    {
        fail(InvalidArgument, "the buffer has " + std::to_string(static_cast<std::uint64_t>(all)) + " bytes: the offset or the size goes beyond");
        return {};
    }
    reading(b, offset, size);
    succeed();
    return {reinterpret_cast<const char*>(b.data()) + static_cast<std::size_t>(offset), static_cast<std::size_t>(size)};
}

// The answer that waits
struct Answer
{
    std::vector<std::uint8_t>& to = store().result;
    Answer() { to.clear(); }
    void bytes(const void* p, std::size_t n) { const auto* b = static_cast<const std::uint8_t*>(p); to.insert(to.end(), b, b + n); }
    template<class T> void whole(T v) { const std::int32_t n = static_cast<std::int32_t>(v); bytes(&n, 4); }
    void decimal(float v) { bytes(&v, 4); }
    void words(const std::string& s) { bytes(s.c_str(), std::strlen(s.c_str()) + 1); }
    double size() const { return static_cast<double>(to.size()); }
};

bool finite(std::initializer_list<double> all)
{
    for (const double v : all) if (!std::isfinite(v)) { fail(InvalidArgument, "a number is infinite or not a number"); return false; }
    return true;
}

gm_structs::HarfbuzzHit hit_of(const Spot& s)
{
    gm_structs::HarfbuzzHit h{};
    h.index = static_cast<std::int32_t>(s.index);
    h.character = s.character;
    h.after = s.after;
    return h;
}

std::uint32_t place(std::int32_t index) { return index < 0 ? 0 : static_cast<std::uint32_t>(index); }
}

// ---------------------------------------------------------------------------------------------------------------------
// General
// ---------------------------------------------------------------------------------------------------------------------
std::string harfbuzz_get_version() { return std::string("GMHarfBuzz ") + VERSION + " (HarfBuzz " + hb_version_string() + ")"; }
bool harfbuzz_is_ready() { return true; }
std::int32_t harfbuzz_on_ready(const GMFunction& callback) { callback.call(); return succeed(); }
std::string harfbuzz_last_error() { return store().error; }
std::int32_t harfbuzz_last_error_code() { return store().code; }

std::int32_t harfbuzz_shutdown()
{
    Store& s = store();
    s.layouts.clear();
    for (const auto& f : s.fonts) s.dead.push_back(f.second);
    s.fonts.clear();
    free_unused();
    s.dead.clear();
    clear_words();
    glyphs().clear();
    s.result = {};
    return succeed();
}

std::int32_t __harfbuzz_result_read(GMBuffer buffer, double offset)
{
    const std::vector<std::uint8_t>& r = store().result;
    const double room = buffer.data() != nullptr && offset >= 0 ? static_cast<double>(buffer.length()) - offset : 0;
    if (!(room >= static_cast<double>(r.size()))) return fail(BufferTooSmall, "the buffer needs " + std::to_string(r.size()) + " bytes from the offset on");
    if (!r.empty())
    {
        std::memcpy(static_cast<std::uint8_t*>(static_cast<void*>(buffer.data())) + static_cast<std::size_t>(offset), r.data(), r.size());
        written(buffer, offset, static_cast<double>(r.size()));
    }
    succeed();
    return static_cast<std::int32_t>(r.size());
}

// ---------------------------------------------------------------------------------------------------------------------
// Fonts
// ---------------------------------------------------------------------------------------------------------------------
double harfbuzz_font_create(GMBuffer buffer, double offset, double size, std::int32_t face)
{
    const std::string_view bytes = part(buffer, offset, size);
    if (bytes.empty()) return 0;
    std::string error;
    FontRef f = open_font(bytes.data(), bytes.size(), face < 0 ? 0 : static_cast<unsigned>(face), error);
    return f ? keep(std::move(f)) : nothing(NotAFont, std::move(error));
}

double harfbuzz_font_create_variation(double font, std::string_view axes)
{
    const FontRef from = font_of(font);
    if (!from) return 0;
    std::string error;
    FontRef f = vary_font(*from, axes, error);
    return f ? keep(std::move(f)) : nothing(InvalidArgument, std::move(error));
}

double harfbuzz_font_create_styled(double font, double bold, double slant)
{
    const FontRef from = font_of(font);
    if (!from || !finite({bold, slant})) return 0;
    return keep(style_font(*from, static_cast<float>(std::clamp(bold, -0.2, 0.2)), static_cast<float>(std::clamp(slant, -1.0, 1.0))));
}

std::int32_t harfbuzz_font_destroy(double font)
{
    if (!font_of(font)) return InvalidHandle;
    const auto f = store().fonts.find(static_cast<std::uint64_t>(font));
    store().dead.push_back(f->second);
    store().fonts.erase(f);
    free_unused();
    return Ok;
}

bool harfbuzz_font_exists(double font) { return font > 0 && store().fonts.count(static_cast<std::uint64_t>(font)) != 0; }

gm_structs::HarfbuzzFontInfo harfbuzz_font_get_info(double font)
{
    gm_structs::HarfbuzzFontInfo i{};
    const FontRef f = font_of(font);
    if (!f) return i;
    // Families with more than the four usual styles have their real names under other numbers
    i.family = f->name(HB_OT_NAME_ID_TYPOGRAPHIC_FAMILY);
    if (i.family.empty()) i.family = f->name(HB_OT_NAME_ID_FONT_FAMILY);
    i.style = f->name(HB_OT_NAME_ID_TYPOGRAPHIC_SUBFAMILY);
    if (i.style.empty()) i.style = f->name(HB_OT_NAME_ID_FONT_SUBFAMILY);
    i.units = static_cast<std::int32_t>(f->units);
    i.ascender = f->ascender;
    i.descender = f->descender;
    i.line_gap = f->gap;
    i.glyphs = static_cast<std::int32_t>(hb_face_get_glyph_count(f->face));
    i.faces = f->faces;
    i.variable = f->variable;
    i.has_color = f->emoji != Emoji::None;
    return i;
}

double __harfbuzz_font_axes(double font)
{
    const FontRef f = font_of(font);
    Answer a;
    if (!f) return 0;
    std::vector<hb_ot_var_axis_info_t> axes(hb_ot_var_get_axis_count(f->face));
    unsigned n = static_cast<unsigned>(axes.size());
    hb_ot_var_get_axis_infos(f->face, 0, &n, axes.data());
    for (unsigned i = 0; i < n; ++i)
    {
        char tag[5] = {};
        hb_tag_to_string(axes[i].tag, tag);
        a.words(tag);
        a.words(f->name(axes[i].name_id));
        a.decimal(axes[i].min_value);
        a.decimal(axes[i].default_value);
        a.decimal(axes[i].max_value);
    }
    return a.size();
}

std::int32_t harfbuzz_font_add_fallback(double font, double fallback, std::string_view scripts)
{
    const FontRef f = font_of(font);
    if (!f) return InvalidHandle;
    const FontRef other = font_of(fallback);
    if (!other) return InvalidHandle;
    if (f == other) return fail(InvalidArgument, "a font can't be its own fallback");
    std::vector<hb_script_t> list;
    std::string error;
    if (!parse_scripts(scripts, list, error)) return fail(InvalidArgument, std::move(error));
    f->fallbacks.push_back({other, std::move(list)});
    rules_changed();
    return Ok;
}

std::int32_t harfbuzz_font_clear_fallbacks(double font)
{
    const FontRef f = font_of(font);
    if (!f) return InvalidHandle;
    f->fallbacks.clear();
    rules_changed();
    return Ok;
}

std::int32_t harfbuzz_font_set_features(double font, std::string_view features)
{
    const FontRef f = font_of(font);
    if (!f) return InvalidHandle;
    std::vector<hb_feature_t> list;
    std::string error;
    if (!parse_features(features, list, error)) return fail(InvalidArgument, std::move(error));
    f->features = std::move(list);
    rules_changed();
    return Ok;
}

std::string harfbuzz_font_get_missing(double font, std::string_view text)
{
    const FontRef f = font_of(font);
    return f ? to_utf8(missing_letters(f, from_utf8(text))) : std::string();
}

// ---------------------------------------------------------------------------------------------------------------------
// The rules of Unicode
// ---------------------------------------------------------------------------------------------------------------------
double __harfbuzz_text_breaks(std::string_view text, std::int32_t kind, std::string_view language)
{
    Answer a;
    if (kind < 0 || kind > 2) return nothing(InvalidArgument, "kind is a HarfbuzzBreak");
    succeed();
    const Text t = from_utf8(text);
    const std::vector<std::uint8_t> b = breaks(t.data(), t.size(), static_cast<Break>(kind), std::string(language));
    for (std::size_t i = 0; i < b.size(); ++i) if (b[i] != 0) a.whole(i + 1);
    return a.size();
}

bool harfbuzz_text_is_right_to_left(std::string_view text) { return starts_right_to_left(from_utf8(text)); }

std::int32_t harfbuzz_words_add(GMBuffer buffer, double offset, double size)
{
    const std::string_view bytes = part(buffer, offset, size);
    if (bytes.empty()) return InvalidArgument;
    std::string error;
    if (!add_words(reinterpret_cast<const std::uint8_t*>(bytes.data()), bytes.size(), error)) return fail(InvalidArgument, std::move(error));
    rules_changed();
    return Ok;
}

double __harfbuzz_shape(double font, std::string_view text, std::int32_t direction, std::string_view script, std::string_view language, std::string_view features)
{
    const FontRef f = font_of(font);
    Answer a;
    if (!f) return 0;
    std::string error;
    std::vector<hb_feature_t> list;
    std::vector<hb_script_t> scripts;
    if (!parse_features(features, list, error) || !parse_scripts(script, scripts, error)) return nothing(InvalidArgument, std::move(error));
    list.insert(list.begin(), f->features.begin(), f->features.end());
    const Text t = from_utf8(text);
    if (t.empty()) return 0;
    const std::string lang = language.empty() ? "und" : std::string(language);
    for (const Shaped& s : shape(*f, t.data(), t.size(), 0, t.size(), direction == 1 ? HB_DIRECTION_LTR : direction == 2 ? HB_DIRECTION_RTL : HB_DIRECTION_INVALID,
                                 scripts.empty() ? HB_SCRIPT_INVALID : scripts[0], hb_language_from_string(lang.c_str(), -1), list))
    {
        a.whole(s.glyph);
        a.whole(s.cluster);
        a.decimal(s.dx);
        a.decimal(s.dy);
        a.decimal(s.ax);
        a.decimal(s.ay);
    }
    return a.size();
}

// ---------------------------------------------------------------------------------------------------------------------
// Layouts
// ---------------------------------------------------------------------------------------------------------------------
double harfbuzz_layout_create(double font, double size, std::string_view text)
{
    const FontRef f = font_of(font);
    if (!f) return 0;
    if (!(size > 0 && size <= 10000)) return nothing(InvalidArgument, "the size has to be above 0 and up to 10000 pixels");
    const std::uint64_t id = store().next_layout++;
    store().layouts[id] = std::make_unique<Layout>(f, static_cast<float>(size), from_utf8(text));
    return static_cast<double>(id);
}

std::int32_t harfbuzz_layout_destroy(double layout)
{
    if (layout_of(layout) == nullptr) return InvalidHandle;
    store().layouts.erase(static_cast<std::uint64_t>(layout));
    free_unused();
    return Ok;
}

bool harfbuzz_layout_exists(double layout) { return layout > 0 && store().layouts.count(static_cast<std::uint64_t>(layout)) != 0; }

std::int32_t harfbuzz_layout_set_text(double layout, std::string_view text)
{
    Layout* l = layout_of(layout);
    if (l == nullptr) return InvalidHandle;
    l->set_text(from_utf8(text));
    return Ok;
}

std::int32_t harfbuzz_layout_set_option(double layout, std::int32_t option, double value)
{
    Layout* l = layout_of(layout);
    if (l == nullptr) return InvalidHandle;
    if (!finite({value})) return InvalidArgument;
    Options o = l->options();
    const float v = static_cast<float>(std::clamp(value, -100000.0, 10000000.0)), positive = std::max(v, 0.0f);
    const auto choice = [&](std::int32_t& to, int most) { if (value < 0 || value > most) return false; to = static_cast<std::int32_t>(value); return true; };
    bool good = true;
    switch (option)
    {
    case 0: o.width = positive; break;
    case 1: good = choice(o.align, 5); break;
    case 2: good = choice(o.direction, 2); break;
    case 3: good = choice(o.wrap, 2); break;
    case 4: o.line_height = positive; break;
    case 5: o.letter_spacing = v; break;
    case 6: o.word_spacing = v; break;
    case 7: o.max_lines = static_cast<std::int32_t>(positive); break;
    case 8: o.tab = positive; break;
    default: return fail(InvalidArgument, "option is a HarfbuzzOption");
    }
    if (!good) return fail(InvalidArgument, "the option doesn't have this value");
    if (o != l->options()) l->set_options(o);
    return Ok;
}

double harfbuzz_layout_get_option(double layout, std::int32_t option)
{
    const Layout* l = layout_of(layout);
    if (l == nullptr) return 0;
    const Options& o = l->options();
    switch (option)
    {
    case 0: return o.width;
    case 1: return o.align;
    case 2: return o.direction;
    case 3: return o.wrap;
    case 4: return o.line_height;
    case 5: return o.letter_spacing;
    case 6: return o.word_spacing;
    case 7: return o.max_lines;
    case 8: return o.tab;
    default: return nothing(InvalidArgument, "option is a HarfbuzzOption");
    }
}

std::int32_t harfbuzz_layout_set_language(double layout, std::string_view language)
{
    Layout* l = layout_of(layout);
    if (l == nullptr) return InvalidHandle;
    l->set_language(language);
    return Ok;
}

std::int32_t harfbuzz_layout_span(double layout, std::int32_t first, std::int32_t last, std::int32_t what, double value)
{
    Layout* l = layout_of(layout);
    if (l == nullptr) return InvalidHandle;
    if (!finite({value})) return InvalidArgument;
    Span s{place(first), last < 0 ? 0xFFFFFFFF : static_cast<std::uint32_t>(last), what, static_cast<float>(value), nullptr, {}};
    if (what < 0 || what > 15) return fail(InvalidArgument, "what is a HarfbuzzSpan");
    if (what == 0)
    {
        s.font = font_of(value);
        if (!s.font) return InvalidHandle;
    }
    if (what == 1 && !(value > 0 && value <= 10000)) return fail(InvalidArgument, "the size has to be above 0 and up to 10000 pixels");
    l->add_span(std::move(s));
    return Ok;
}

std::int32_t harfbuzz_layout_span_features(double layout, std::int32_t first, std::int32_t last, std::string_view features)
{
    Layout* l = layout_of(layout);
    if (l == nullptr) return InvalidHandle;
    Span s{place(first), last < 0 ? 0xFFFFFFFF : static_cast<std::uint32_t>(last), SPAN_FEATURES, 0, nullptr, {}};
    std::string error;
    if (!parse_features(features, s.features, error)) return fail(InvalidArgument, std::move(error));
    l->add_span(std::move(s));
    return Ok;
}

std::int32_t harfbuzz_layout_clear_spans(double layout)
{
    Layout* l = layout_of(layout);
    if (l == nullptr) return InvalidHandle;
    l->clear_spans();
    return Ok;
}

gm_structs::HarfbuzzSize harfbuzz_layout_get_size(double layout)
{
    gm_structs::HarfbuzzSize s{};
    Layout* l = layout_of(layout);
    if (l == nullptr) return s;
    s.width = l->width();
    s.height = l->height();
    s.lines = static_cast<std::int32_t>(l->lines().size());
    s.missing = l->missing();
    s.truncated = l->truncated();
    s.right_to_left = l->lines()[0].rtl;
    return s;
}

double __harfbuzz_layout_lines(double layout)
{
    Layout* l = layout_of(layout);
    Answer a;
    if (l == nullptr) return 0;
    for (const Line& k : l->lines())
    {
        a.whole(k.first);
        a.whole(k.last);
        a.whole(k.rtl ? 1 : 0);
        a.decimal(k.left);
        a.decimal(k.top);
        a.decimal(k.width);
        a.decimal(k.height);
        a.decimal(k.baseline);
    }
    return a.size();
}

double __harfbuzz_layout_glyphs(double layout)
{
    Layout* l = layout_of(layout);
    Answer a;
    if (l == nullptr) return 0;
    const std::vector<Line>& lines = l->lines();
    for (std::size_t k = 0; k < lines.size(); ++k)
        for (std::uint32_t i = lines[k].glyph0; i < lines[k].glyph1; ++i)
        {
            const Glyph& g = l->glyphs()[i];
            a.whole(g.glyph);
            a.whole(g.font->id);
            a.whole(g.first);
            a.whole(k);
            a.decimal(g.x);
            a.decimal(g.y);
            a.decimal(g.advance);
        }
    return a.size();
}

gm_structs::HarfbuzzCaret harfbuzz_layout_get_caret(double layout, std::int32_t index, bool after)
{
    gm_structs::HarfbuzzCaret c{};
    Layout* l = layout_of(layout);
    if (l == nullptr) return c;
    const CaretPlace p = l->caret(place(index), after);
    c.left = p.x;
    c.top = p.top;
    c.height = p.height;
    c.line = static_cast<std::int32_t>(p.line);
    c.right_to_left = p.rtl;
    return c;
}

gm_structs::HarfbuzzHit harfbuzz_layout_hit(double layout, double x, double y)
{
    Layout* l = layout_of(layout);
    if (l == nullptr || !finite({x, y})) return hit_of({});
    return hit_of(l->hit(static_cast<float>(x), static_cast<float>(y)));
}

gm_structs::HarfbuzzHit harfbuzz_layout_move_caret(double layout, std::int32_t index, bool after, std::int32_t move, double goal_x)
{
    Layout* l = layout_of(layout);
    if (l == nullptr || !finite({goal_x})) return hit_of({});
    if (move < 0 || move > 7) fail(InvalidArgument, "move is a HarfbuzzMove");
    return hit_of(l->move(place(index), after, move, static_cast<float>(goal_x)));
}

double __harfbuzz_layout_selection(double layout, std::int32_t first, std::int32_t last)
{
    Layout* l = layout_of(layout);
    Answer a;
    if (l == nullptr) return 0;
    const std::vector<float> r = l->selection(place(std::min(first, last)), place(std::max(first, last)));
    a.bytes(r.data(), r.size() * 4);
    return a.size();
}

// ---------------------------------------------------------------------------------------------------------------------
// The texture pages
// ---------------------------------------------------------------------------------------------------------------------
std::int32_t harfbuzz_atlas_configure(std::int32_t page_size, std::int32_t max_pages)
{
    if (page_size < 256 || page_size > 4096 || (page_size & (page_size - 1)) != 0) return fail(InvalidArgument, "a page is 256, 512, 1024, 2048 or 4096 pixels wide");
    if (max_pages < 1 || max_pages > 16) return fail(InvalidArgument, "max_pages is 1 to 16");
    glyphs().clear();
    glyphs().atlas.configure(page_size, max_pages);
    return succeed();
}

std::int32_t harfbuzz_atlas_clear()
{
    glyphs().clear();
    return succeed();
}

gm_structs::HarfbuzzAtlasInfo harfbuzz_atlas_get_info()
{
    const Atlas& a = glyphs().atlas;
    gm_structs::HarfbuzzAtlasInfo i{};
    i.pages = a.pages();
    i.page_size = a.size();
    i.max_pages = a.max_pages();
    i.glyphs = static_cast<std::int32_t>(glyphs().count());
    i.used = a.used();
    i.evictions = static_cast<double>(a.evictions());
    i.bytes = static_cast<double>(a.pages()) * a.size() * a.size() * 4;
    return i;
}

std::int32_t harfbuzz_preload(double font, double size, std::string_view text)
{
    const FontRef f = font_of(font);
    if (!f) return InvalidHandle;
    if (!(size > 0 && size <= 10000)) return fail(InvalidArgument, "the size has to be above 0 and up to 10000 pixels");
    const std::uint64_t before = glyphs().made();
    Layout l(f, static_cast<float>(size), from_utf8(text));
    bool full = false;
    l.mesh(1, full);
    if (full) return fail(AtlasFull, "all texture pages are full: harfbuzz_atlas_configure can allow more");
    return static_cast<std::int32_t>(glyphs().made() - before);
}

// ---------------------------------------------------------------------------------------------------------------------
// Drawing
// ---------------------------------------------------------------------------------------------------------------------
double __harfbuzz_mesh_prepare(double layout, double scale)
{
    Layout* l = layout_of(layout);
    if (l == nullptr) return 0;
    bool full = false;
    const std::uint64_t version = l->mesh(static_cast<float>(scale > 0.001 && scale < 1000 ? scale : 1), full);
    if (full) fail(AtlasFull, "this text needs more than all texture pages: harfbuzz_atlas_configure can allow more");
    return static_cast<double>(version);
}

double __harfbuzz_mesh_get(double layout)
{
    const Layout* l = layout_of(layout);
    Answer a;
    if (l == nullptr) return 0;
    a.whole(l->batches().size());
    for (const Batch& b : l->batches()) { a.whole(b.page); a.whole(b.first); a.whole(b.count); }
    a.bytes(l->vertices().data(), l->vertices().size() * sizeof(Vertex));
    return a.size();
}

double __harfbuzz_atlas_next()
{
    Answer a;
    Part p{};
    if (!glyphs().atlas.next_change(p)) return 0;
    // The pixels come first: on HTML5 buffer_set_surface gives a wrong picture with any offset but 0
    a.to.resize(static_cast<std::size_t>(p.width) * static_cast<std::size_t>(p.height) * 4);
    glyphs().atlas.read(p, a.to.data());
    a.whole(p.page);
    a.whole(p.x);
    a.whole(p.y);
    a.whole(p.width);
    a.whole(p.height);
    return a.size();
}

std::int32_t __harfbuzz_atlas_lost(std::int32_t page)
{
    Atlas& a = glyphs().atlas;
    if (page < 0 || page >= a.pages()) return fail(InvalidArgument, "there is no page " + std::to_string(page));
    a.lost(page);
    return succeed();
}
