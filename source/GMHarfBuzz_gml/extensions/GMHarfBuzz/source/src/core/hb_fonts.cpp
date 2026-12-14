#include "hb_core.h"

namespace gmhb
{
namespace
{
std::uint32_t next_font = 1;

std::string_view trim(std::string_view s)
{
    while (!s.empty() && (s.front() == ' ' || s.front() == '\t')) s.remove_prefix(1);
    while (!s.empty() && (s.back() == ' ' || s.back() == '\t')) s.remove_suffix(1);
    return s;
}

// f for each part between commas, until it returns false
template<class F> bool each_part(std::string_view text, F f)
{
    while (!text.empty())
    {
        const std::size_t comma = text.find(',');
        const std::string_view part = trim(text.substr(0, comma));
        text = comma == std::string_view::npos ? std::string_view{} : text.substr(comma + 1);
        if (!part.empty() && !f(part)) return false;
    }
    return true;
}

void measure(Font& f)
{
    f.units = static_cast<float>(hb_face_get_upem(f.face));
    hb_font_extents_t e{};
    hb_font_get_h_extents(f.font, &e);
    f.ascender = static_cast<float>(e.ascender) / f.units;
    f.descender = static_cast<float>(-e.descender) / f.units;
    f.gap = static_cast<float>(e.line_gap) / f.units;
    if (f.ascender + f.descender <= 0) { f.ascender = 0.8f; f.descender = 0.2f; }
    const auto metric = [&](hb_ot_metrics_tag_t tag, float& to)
    {
        hb_position_t v = 0;
        if (hb_ot_metrics_get_position(f.font, tag, &v)) to = static_cast<float>(v) / f.units;
    };
    metric(HB_OT_METRICS_TAG_UNDERLINE_OFFSET, f.underline);
    metric(HB_OT_METRICS_TAG_UNDERLINE_SIZE, f.thickness);
    metric(HB_OT_METRICS_TAG_STRIKEOUT_OFFSET, f.strike);
    if (f.thickness <= 0) f.thickness = 0.05f;
#if defined(GMHB_NO_COLOR)
    f.emoji = Emoji::None;
#else
    if (hb_ot_color_has_paint(f.face) || hb_ot_color_has_layers(f.face)) f.emoji = Emoji::Vector;
    else f.emoji = hb_ot_color_has_png(f.face) ? Emoji::Pictures : Emoji::None;
#endif
    f.variable = hb_ot_var_has_data(f.face) != 0;
}

FontRef copy(const Font& from)
{
    FontRef f = std::make_shared<Font>();
    f->id = next_font++;
    f->blob = hb_blob_reference(from.blob);
    f->face = hb_face_reference(from.face);
    f->font = hb_font_create(f->face);
    f->features = from.features;
    f->faces = from.faces;
    f->fallbacks = from.fallbacks;
    unsigned n = 0;
    const int* at = hb_font_get_var_coords_normalized(from.font, &n);
    if (n > 0) hb_font_set_var_coords_normalized(f->font, at, n);
    float x = 0, y = 0;
    hb_bool_t in_place = 0;
    hb_font_get_synthetic_bold(from.font, &x, &y, &in_place);
    hb_font_set_synthetic_bold(f->font, x, y, in_place);
    hb_font_set_synthetic_slant(f->font, hb_font_get_synthetic_slant(from.font));
    return f;
}
}

Font::~Font()
{
    glyphs().forget(id);
    hb_font_destroy(font);
    hb_face_destroy(face);
    hb_blob_destroy(blob);
}

bool Font::has(char32_t c) const
{
    hb_codepoint_t g = 0;
    return hb_font_get_nominal_glyph(font, c, &g) != 0 && g != 0;
}

std::string Font::name(hb_ot_name_id_t what) const
{
    char text[256];
    unsigned n = sizeof text;
    hb_ot_name_get_utf8(face, what, hb_language_from_string("en", -1), &n, text);
    return {text, n};
}

// Is every table inside the file? HarfBuzz takes one that isn't for missing, and half a download would then open as a font
static bool complete(const std::uint8_t* b, std::size_t size, unsigned index)
{
    const auto u32 = [&](std::size_t at) { return at + 4 > size ? 0xFFFFFFFFu : (std::uint32_t{b[at]} << 24) | (std::uint32_t{b[at + 1]} << 16) | (std::uint32_t{b[at + 2]} << 8) | b[at + 3]; };
    const std::size_t start = u32(0) == HB_TAG('t', 't', 'c', 'f') ? u32(12 + std::size_t{index} * 4) : 0;
    if (start + 12 > size) return false;
    const std::size_t tables = (std::size_t{b[start + 4]} << 8) | b[start + 5];
    for (std::size_t i = 0; i < tables; ++i)
    {
        const std::size_t at = start + 12 + i * 16;
        if (std::uint64_t{u32(at + 8)} + u32(at + 12) > size) return false;
    }
    return true;
}

FontRef open_font(const void* bytes, std::size_t size, unsigned index, std::string& error)
{
    hb_blob_t* blob = hb_blob_create_or_fail(static_cast<const char*>(bytes), static_cast<unsigned>(size), HB_MEMORY_MODE_DUPLICATE, nullptr, nullptr);
    if (blob == nullptr) { error = "there is not enough memory for the font"; return nullptr; }
    const unsigned faces = hb_face_count(blob);
    if (index >= faces)
    {
        hb_blob_destroy(blob);
        error = faces == 0 ? "this is not a TrueType or OpenType font" : "the file has " + std::to_string(faces) + " fonts: there is no number " + std::to_string(index);
        return nullptr;
    }
    if (!complete(static_cast<const std::uint8_t*>(bytes), size, index))
    {
        hb_blob_destroy(blob);
        error = "the font file is damaged: its end is missing";
        return nullptr;
    }
    FontRef f = std::make_shared<Font>();
    f->blob = blob;
    f->face = hb_face_create(blob, index);
    hb_face_make_immutable(f->face);
    f->font = hb_font_create(f->face);
    f->faces = static_cast<int>(faces);
    // A damaged file can still begin like a font
    hb_set_t* letters = hb_set_create();
    hb_face_collect_unicodes(f->face, letters);
    const bool empty = hb_face_get_glyph_count(f->face) == 0 || hb_set_is_empty(letters);
    hb_set_destroy(letters);
    if (empty) { error = "the font is damaged or has no letters"; return nullptr; }
    f->id = next_font++;
    measure(*f);
    return f;
}

FontRef vary_font(const Font& from, std::string_view axes, std::string& error)
{
    if (!from.variable) { error = "this font has no axes: it isn't a variable font"; return nullptr; }
    std::vector<hb_variation_t> list;
    const bool good = each_part(axes, [&](std::string_view part)
    {
        hb_variation_t v;
        if (!hb_variation_from_string(part.data(), static_cast<int>(part.size()), &v))
        {
            error = "\"" + std::string(part) + "\" is not an axis and a number, such as wght=700";
            return false;
        }
        hb_ot_var_axis_info_t info;
        if (!hb_ot_var_find_axis_info(from.face, v.tag, &info))
        {
            error = "the font has no axis \"" + std::string(part.substr(0, 4)) + "\"";
            return false;
        }
        list.push_back(v);
        return true;
    });
    if (!good) return nullptr;
    FontRef f = copy(from);
    hb_font_set_variations(f->font, list.data(), static_cast<unsigned>(list.size()));
    measure(*f);
    return f;
}

FontRef style_font(const Font& from, float bold, float slant)
{
    FontRef f = copy(from);
    hb_font_set_synthetic_bold(f->font, bold, bold, 0);
    hb_font_set_synthetic_slant(f->font, slant);
    measure(*f);
    return f;
}

namespace { std::uint64_t rules_now = 1; }
void rules_changed() { ++rules_now; }
std::uint64_t rules() { return rules_now; }

bool parse_features(std::string_view text, std::vector<hb_feature_t>& out, std::string& error)
{
    out.clear();
    return each_part(text, [&](std::string_view part)
    {
        hb_feature_t f;
        if (!hb_feature_from_string(part.data(), static_cast<int>(part.size()), &f))
        {
            error = "\"" + std::string(part) + "\" is not an OpenType feature, such as liga=0";
            return false;
        }
        out.push_back(f);
        return true;
    });
}

bool parse_scripts(std::string_view text, std::vector<hb_script_t>& out, std::string& error)
{
    out.clear();
    return each_part(text, [&](std::string_view part)
    {
        const hb_script_t s = part.size() == 4 ? hb_script_from_string(part.data(), 4) : HB_SCRIPT_INVALID;
        if (s == HB_SCRIPT_INVALID || s == HB_SCRIPT_UNKNOWN)
        {
            error = "\"" + std::string(part) + "\" is not a script of ISO 15924, such as Arab";
            return false;
        }
        out.push_back(s);
        return true;
    });
}

std::vector<Shaped> shape(const Font& font, const char32_t* text, std::size_t length, std::size_t from, std::size_t count, hb_direction_t direction,
                          hb_script_t script, hb_language_t language, const std::vector<hb_feature_t>& features)
{
    static hb_buffer_t* b = hb_buffer_create(); // kept: its memory is used again
    hb_buffer_reset(b);
    hb_buffer_add_codepoints(b, reinterpret_cast<const hb_codepoint_t*>(text), static_cast<int>(length), static_cast<unsigned>(from), static_cast<int>(count));
    hb_buffer_set_flags(b, static_cast<hb_buffer_flags_t>((from == 0 ? HB_BUFFER_FLAG_BOT : 0) | (from + count == length ? HB_BUFFER_FLAG_EOT : 0)));
    if (direction != HB_DIRECTION_INVALID) hb_buffer_set_direction(b, direction);
    if (script != HB_SCRIPT_INVALID) hb_buffer_set_script(b, script);
    if (language != HB_LANGUAGE_INVALID) hb_buffer_set_language(b, language);
    hb_buffer_guess_segment_properties(b);
    hb_shape(font.font, b, features.data(), static_cast<unsigned>(features.size()));
    unsigned n = 0;
    const hb_glyph_info_t* info = hb_buffer_get_glyph_infos(b, &n);
    const hb_glyph_position_t* at = hb_buffer_get_glyph_positions(b, &n);
    std::vector<Shaped> out;
    out.reserve(n);
    for (unsigned i = 0; i < n; ++i)
        out.push_back({info[i].codepoint, info[i].cluster, static_cast<float>(at[i].x_offset), static_cast<float>(at[i].y_offset),
                       static_cast<float>(at[i].x_advance), static_cast<float>(at[i].y_advance)});
    return out;
}
}
