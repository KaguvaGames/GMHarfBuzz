#include "hb_core.h"

#include <algorithm>
#include <cmath>

namespace gmhb
{
struct Run
{
    enum class Kind { Letters, Tab, Nothing };
    std::uint32_t first = 0, last = 0; // characters of the paragraph
    std::uint8_t level = 0;
    hb_script_t script = HB_SCRIPT_COMMON;
    std::uint32_t style = 0;
    FontRef font;
    Kind kind = Kind::Letters;
    std::vector<Shaped> glyphs; // of all of it, left to right
};

struct Paragraph
{
    const char32_t* text;
    std::uint32_t first, length, next; // next: where the following paragraph begins, after the line end
    Bidi bidi;
    std::vector<Run> runs; // in the order of the text
    std::vector<std::uint8_t> lines, letters;
    std::vector<float> advance; // the width of each group of letters, at its first character
    Paragraph(const char32_t* t, std::uint32_t f, std::uint32_t n, std::uint32_t e, int direction)
        : text(t), first(f), length(n), next(e), bidi(t, n, direction), advance(n, 0.0f) {}
};

namespace
{
// Characters that belong together in a font, such as a ligature or a syllable
struct Cluster { std::uint32_t first, last; std::size_t from, to; float advance; };

std::vector<Cluster> clusters(const std::vector<Shaped>& g, std::uint32_t first, std::uint32_t last, bool rtl, float k)
{
    std::vector<Cluster> out;
    for (std::size_t i = 0; i < g.size();)
    {
        Cluster c{g[i].cluster, last, i, i, 0};
        for (; i < g.size() && g[i].cluster == c.first; ++i) c.advance += g[i].ax * k;
        c.to = i;
        out.push_back(c);
    }
    if (out.empty()) return out;
    if (rtl)
    {
        out.back().first = first;
        for (std::size_t i = 1; i < out.size(); ++i) out[i].last = out[i - 1].first;
    }
    else
    {
        out.front().first = first;
        for (std::size_t i = 0; i + 1 < out.size(); ++i) out[i].last = out[i + 1].first;
    }
    return out;
}

// Letters of these scripts hang together: space between them would tear words apart
bool joined(hb_script_t s)
{
    switch (static_cast<std::uint32_t>(s))
    {
    case HB_SCRIPT_ARABIC: case HB_SCRIPT_SYRIAC: case HB_SCRIPT_MONGOLIAN: case HB_SCRIPT_NKO: case HB_SCRIPT_MANDAIC: case HB_SCRIPT_MANICHAEAN:
    case HB_SCRIPT_PSALTER_PAHLAVI: case HB_SCRIPT_PHAGS_PA: case HB_SCRIPT_ADLAM: case HB_SCRIPT_HANIFI_ROHINGYA: case HB_SCRIPT_SOGDIAN:
    case HB_SCRIPT_DEVANAGARI: case HB_SCRIPT_BENGALI: case HB_SCRIPT_GURMUKHI: case HB_SCRIPT_TIBETAN: return true;
    default: return false;
    }
}

// Lines of these scripts are justified between their letters when they have no spaces
bool without_spaces(hb_script_t s)
{
    switch (static_cast<std::uint32_t>(s))
    {
    case HB_SCRIPT_HAN: case HB_SCRIPT_HIRAGANA: case HB_SCRIPT_KATAKANA: case HB_SCRIPT_BOPOMOFO: case HB_SCRIPT_THAI: case HB_SCRIPT_LAO:
    case HB_SCRIPT_KHMER: case HB_SCRIPT_MYANMAR: return true;
    default: return false;
    }
}

bool word_space(char32_t c) { return c == ' ' || c == 0xA0; }

// Characters without a picture: no font has to have them
bool unseen(char32_t c)
{
    return c < 0x20 || (c >= 0x7F && c < 0xA0) || c == 0xAD || c == 0x034F || c == 0x061C || (c >= 0x115F && c <= 0x1160) || (c >= 0x17B4 && c <= 0x17B5) ||
           (c >= 0x180B && c <= 0x180F) || (c >= 0x200B && c <= 0x200F) || (c >= 0x2028 && c <= 0x202E) || (c >= 0x2060 && c <= 0x206F) ||
           (c >= 0xFE00 && c <= 0xFE0F) || c == 0xFEFF || (c >= 0xE0000 && c <= 0xE0FFF);
}

bool can_show(const Font& f, char32_t c, int depth = 0)
{
    if (f.has(c)) return true;
    hb_codepoint_t a = 0, b = 0;
    return depth < 4 && hb_unicode_decompose(hb_unicode_funcs_get_default(), c, &a, &b) && can_show(f, a, depth + 1) && (b == 0 || can_show(f, b, depth + 1));
}

// Can the font show this letter with its marks? A font without loose marks may have the two in one
bool covers(const Font& f, const char32_t* text, std::size_t length)
{
    char32_t before = 0;
    for (std::size_t i = 0; i < length; ++i)
    {
        const char32_t c = text[i];
        if (unseen(c)) continue;
        hb_codepoint_t both = 0;
        if (before != 0 && hb_unicode_compose(hb_unicode_funcs_get_default(), before, c, &both) && f.has(both)) { before = both; continue; }
        if (!can_show(f, c)) return false;
        before = c;
    }
    return true;
}

// The font that shows a letter with its marks
FontRef font_for(const FontRef& first, const char32_t* text, std::size_t length, hb_script_t script, bool& missing)
{
    missing = false;
    const Font& main = *first;
    if (main.fallbacks.empty())
    {
        missing = !covers(main, text, length);
        return first;
    }
    bool picture = emoji_by_default(text[0]), letter = false;
    for (std::size_t i = 1; i < length; ++i)
    {
        if (text[i] == 0xFE0F || text[i] == 0x20E3) picture = true;
        if (text[i] == 0xFE0E) letter = true;
    }
    const auto good = [&](const Font& f) { return covers(f, text, length); };
    if (picture && !letter)
    {
        if (main.emoji != Emoji::None && good(main)) return first;
        for (const Font::Fallback& f : main.fallbacks) if (f.font->emoji != Emoji::None && good(*f.font)) return f.font;
    }
    else
        for (const Font::Fallback& f : main.fallbacks)
            if (std::find(f.scripts.begin(), f.scripts.end(), script) != f.scripts.end() && good(*f.font)) return f.font;
    if (good(main)) return first;
    for (const Font::Fallback& f : main.fallbacks) if (f.font->emoji == Emoji::None && good(*f.font)) return f.font;
    for (const Font::Fallback& f : main.fallbacks) if (f.font->emoji != Emoji::None && good(*f.font)) return f.font;
    // None has all of it: the first one that has the letter without its marks
    if (length > 1 && !unseen(text[0]))
    {
        if (main.has(text[0])) return first;
        for (const Font::Fallback& f : main.fallbacks) if (f.font->has(text[0])) return f.font;
    }
    missing = true;
    return first;
}

bool same_features(const std::vector<hb_feature_t>& a, const std::vector<hb_feature_t>& b)
{
    return a.size() == b.size() && std::equal(a.begin(), a.end(), b.begin(), [](const hb_feature_t& x, const hb_feature_t& y)
    { return x.tag == y.tag && x.value == y.value && x.start == y.start && x.end == y.end; });
}

// Do two styles differ only in how letters are painted?
bool same_shape(const Style& a, const Style& b)
{
    return a.font == b.font && a.size == b.size && a.shift == b.shift && a.spacing == b.spacing && same_features(a.features, b.features);
}

void apply(const Span& s, Style& to)
{
    const float v = s.value;
    const std::uint32_t color = static_cast<std::uint32_t>(static_cast<std::int64_t>(v)) & 0xFFFFFF;
    switch (s.what)
    {
    case 0: if (s.font) to.font = s.font; break;
    case 1: to.size = v; break;
    case 2: to.color = v < 0 ? -1 : static_cast<std::int32_t>(color); break;
    case 3: to.alpha = v; break;
    case 4: to.underline = v > 0.5f; break;
    case 5: to.strike = v > 0.5f; break;
    case 6: to.shift = v; break;
    case 7: to.spacing = v; break;
    case 8: to.outline = v; break;
    case 9: to.outline_color = color; break;
    case 10: to.outline_alpha = v; break;
    case 11: to.shadow_x = v; break;
    case 12: to.shadow_y = v; break;
    case 13: to.shadow_blur = v; break;
    case 14: to.shadow_color = color; break;
    case 15: to.shadow_alpha = v; break;
    case SPAN_FEATURES: to.features = s.features; break;
    default: break;
    }
}
}

Text missing_letters(const FontRef& font, const Text& text)
{
    Text out;
    const std::vector<std::uint8_t> letters = breaks(text.data(), text.size(), Break::Letter, "");
    for (std::size_t i = 0; i < text.size();)
    {
        std::size_t end = i + 1;
        while (end < text.size() && letters[end - 1] == 0) ++end;
        bool missing = false;
        font_for(font, text.data() + i, end - i, HB_SCRIPT_COMMON, missing);
        for (; i < end; ++i) if (missing && !unseen(text[i]) && out.find(text[i]) == Text::npos) out.push_back(text[i]);
    }
    return out;
}

// --- What the text is ---------------------------------------------------------------------------------------------------
Layout::Layout(FontRef font, float size, Text text) : text_(std::move(text))
{
    base_.font = std::move(font);
    base_.size = size;
}

void Layout::set_text(Text t) { if (t != text_) { text_ = std::move(t); dirty_ = true; } }
void Layout::set_options(const Options& o) { options_ = o; dirty_ = true; }
void Layout::set_language(std::string_view l) { if (l != language_) { language_ = l; dirty_ = true; } }
void Layout::add_span(Span s) { if (s.last > s.first) { spans_.push_back(std::move(s)); dirty_ = true; } }
void Layout::clear_spans() { if (!spans_.empty()) { spans_.clear(); dirty_ = true; } }

void Layout::make_styles()
{
    const std::uint32_t n = static_cast<std::uint32_t>(text_.size());
    Style base = base_;
    base.spacing = options_.letter_spacing;
    styles_.assign(1, base);
    style_of_.assign(n, 0);
    if (spans_.empty()) return;
    std::vector<std::uint32_t> edges{0, n};
    for (const Span& s : spans_) { edges.push_back(std::min(s.first, n)); edges.push_back(std::min(s.last, n)); }
    std::sort(edges.begin(), edges.end());
    edges.erase(std::unique(edges.begin(), edges.end()), edges.end());
    for (std::size_t e = 0; e + 1 < edges.size(); ++e)
    {
        Style style = base;
        bool own = false;
        for (const Span& s : spans_) if (s.first <= edges[e] && s.last > edges[e]) { apply(s, style); own = true; }
        if (!own) continue;
        styles_.push_back(std::move(style));
        std::fill(style_of_.begin() + edges[e], style_of_.begin() + edges[e + 1], static_cast<std::uint32_t>(styles_.size() - 1));
    }
}

const Style& Layout::style_at(std::uint32_t index) const
{
    if (style_of_.empty()) return styles_[0];
    return styles_[style_of_[std::min<std::size_t>(index, style_of_.size() - 1)]];
}

// --- From characters to glyphs --------------------------------------------------------------------------------------------
std::vector<Shaped> Layout::shape_run(const Paragraph& p, const Run& r, std::uint32_t from, std::uint32_t to, bool rtl) const
{
    const Style& s = styles_[r.style];
    const bool wide = s.spacing != 0 && !joined(r.script);
    std::vector<hb_feature_t> features;
    if (wide)
    {
        features.push_back({HB_TAG('l', 'i', 'g', 'a'), 0, HB_FEATURE_GLOBAL_START, HB_FEATURE_GLOBAL_END});
        features.push_back({HB_TAG('c', 'l', 'i', 'g'), 0, HB_FEATURE_GLOBAL_START, HB_FEATURE_GLOBAL_END});
    }
    features.insert(features.end(), r.font->features.begin(), r.font->features.end());
    features.insert(features.end(), s.features.begin(), s.features.end());
    const hb_language_t language = hb_language_from_string(language_.empty() ? "und" : language_.c_str(), -1);
    std::vector<Shaped> g = shape(*r.font, p.text, p.length, from, to - from, rtl ? HB_DIRECTION_RTL : HB_DIRECTION_LTR, r.script, language, features);
    if (!wide && options_.word_spacing == 0) return g;
    const float k = r.font->units / s.size;
    for (const Cluster& c : clusters(g, from, to, rtl, 1))
    {
        float more = 0;
        for (std::uint32_t i = c.first; i < c.last; ++i)
        {
            if (wide && p.letters[i] != 0) more += s.spacing;
            if (word_space(p.text[i])) more += options_.word_spacing;
        }
        if (rtl)
        {
            // To the left of the letter: its first glyph starts further right, and the others follow
            g[c.from].dx += more * k;
            g[c.from].ax += more * k;
        }
        else g[c.to - 1].ax += more * k;
    }
    return g;
}

void Layout::runs(Paragraph& p)
{
    if (p.length == 0) return;
    const std::uint8_t* levels = p.bidi.levels();
    const std::vector<ScriptRun> scripts = script_runs(p.text, p.length);
    std::size_t script = 0;
    for (std::uint32_t i = 0; i < p.length;)
    {
        std::uint32_t end = i + 1;
        while (end < p.length && p.letters[end - 1] == 0) ++end;
        while (script + 1 < scripts.size() && scripts[script].first + scripts[script].length <= i) ++script;
        Run r;
        r.first = i;
        r.last = end;
        r.level = levels[i];
        r.script = script < scripts.size() ? scripts[script].script : HB_SCRIPT_COMMON;
        r.style = style_of_[p.first + i];
        const Style& s = styles_[r.style];
        const char32_t c = p.text[i];
        Run* before = p.runs.empty() || p.runs.back().kind != Run::Kind::Letters ? nullptr : &p.runs.back();
        if (c == '\t') r.kind = Run::Kind::Tab;
        else if (c < 0x20 || c == 0x2028) r.kind = Run::Kind::Nothing;
        const bool same = before != nullptr && (before->style == r.style || same_shape(styles_[before->style], s));
        bool missing = false;
        if (r.kind != Run::Kind::Letters) r.font = s.font;
        // Spaces and unseen marks stay in the font of the word before them
        else if (same && (unseen(c) || (is_space(c) && before->font->has(c)))) r.font = before->font;
        else r.font = font_for(s.font, p.text + i, end - i, r.script, missing);
        if (missing) ++missing_;
        if (same && r.kind == Run::Kind::Letters && before->level == r.level && before->font == r.font && before->script == r.script) before->last = end;
        else p.runs.push_back(std::move(r));
        i = end;
    }
    for (Run& r : p.runs)
    {
        if (r.kind != Run::Kind::Letters) continue;
        const bool rtl = (r.level & 1) != 0;
        r.glyphs = shape_run(p, r, r.first, r.last, rtl);
        for (const Cluster& c : clusters(r.glyphs, r.first, r.last, rtl, styles_[r.style].size / r.font->units)) p.advance[c.first] = c.advance;
    }
}

// --- From glyphs to lines -------------------------------------------------------------------------------------------------
void Layout::update()
{
    if (!dirty_ && rules_ == rules()) return;
    dirty_ = false;
    rules_ = rules();
    version_ = 0;
    lines_.clear();
    glyphs_.clear();
    decorations_.clear();
    missing_ = 0;
    truncated_ = false;
    make_styles();
    const std::uint32_t n = static_cast<std::uint32_t>(text_.size());
    std::uint32_t at = 0;
    for (;;)
    {
        std::uint32_t last = at;
        while (last < n && !is_paragraph_end(text_[last])) ++last;
        std::uint32_t next = last;
        if (next < n) next += text_[next] == '\r' && next + 1 < n && text_[next + 1] == '\n' ? 2 : 1;
        if (!paragraph(at, last, next) || next == last) break;
        at = next;
    }
    finish();
}

// The "..." of a text that was cut
Run Layout::dots_for(const Paragraph& p, std::uint32_t at) const
{
    static constexpr char32_t one[] = {0x2026}, three[] = {'.', '.', '.'};
    Run r;
    r.first = at;
    r.style = style_of_.empty() ? 0 : style_of_[std::min<std::size_t>(p.first + (at > 0 ? at - 1 : 0), style_of_.size() - 1)];
    bool missing = false;
    r.font = font_for(styles_[r.style].font, one, 1, r.script, missing);
    const hb_language_t language = hb_language_from_string("und", -1);
    r.glyphs = shape(*r.font, missing ? three : one, missing ? 3 : 1, 0, missing ? 3 : 1, HB_DIRECTION_LTR, r.script, language, {});
    return r;
}

// Returns false when no more lines are wanted
bool Layout::paragraph(std::uint32_t first, std::uint32_t last, std::uint32_t next)
{
    Paragraph p(text_.data() + first, first, last - first, next, options_.direction);
    p.letters = breaks(p.text, p.length, Break::Letter, language_);
    const auto line_end = [](char32_t c) { return c == 0x0B || c == 0x0C || c == 0x2028; };
    if (options_.width > 0 || std::any_of(p.text, p.text + p.length, line_end)) p.lines = breaks(p.text, p.length, Break::Line, language_);
    else p.lines.assign(p.length, 0);
    runs(p);

    const float limit = options_.wrap == 2 ? 0 : options_.width;
    const auto tab = [&](std::uint32_t i, float x)
    {
        const Style& s = style_at(p.first + i);
        float stop = options_.tab;
        if (stop <= 0)
        {
            hb_codepoint_t g = 0;
            const bool has = hb_font_get_nominal_glyph(s.font->font, ' ', &g) != 0;
            stop = has ? static_cast<float>(hb_font_get_glyph_h_advance(s.font->font, g)) * s.size / s.font->units * 8 : s.size * 2;
        }
        stop = std::max(stop, 1.0f);
        return (std::floor(x / stop + 0.001f) + 1) * stop - x;
    };
    std::uint32_t from = 0;
    bool more = true;
    while (more)
    {
        std::uint32_t to = p.length, cut = from;
        bool hard = false;
        float x = 0;
        for (std::uint32_t i = from; i < p.length; ++i)
        {
            const char32_t c = p.text[i];
            if (c == '\t') p.advance[i] = tab(i, x);
            x += p.advance[i];
            if (limit > 0 && x > limit + 0.01f && !is_space(c))
            {
                // A word longer than the line is cut between letters, after one at least
                if (cut == from) for (std::uint32_t j = i; j > from; --j) if (p.letters[j - 1] != 0) { cut = j; break; }
                if (cut > from) { to = cut; break; }
            }
            if (p.lines[i] == 2) { to = i + 1; hard = true; break; }
            if (options_.wrap == 1 ? p.letters[i] != 0 : p.lines[i] == 1) cut = i + 1;
        }
        more = to < p.length || hard;
        if (options_.max_lines > 0 && static_cast<std::int32_t>(lines_.size()) + 1 >= options_.max_lines && (more || next > last))
        {
            const bool rest = std::any_of(text_.begin() + first + to, text_.end(), [](char32_t c) { return !is_space(c); });
            if (rest)
            {
                truncated_ = true;
                if (options_.width > 0)
                {
                    const Run dots = dots_for(p, to);
                    float room = options_.width;
                    for (const Shaped& g : dots.glyphs) room -= g.ax * styles_[dots.style].size / dots.font->units;
                    float w = 0;
                    std::uint32_t good = from;
                    for (std::uint32_t i = from; i < to; ++i)
                    {
                        w += p.advance[i];
                        if (w > room + 0.01f) break;
                        // Letters that share their glyphs are in or out together
                        if (p.letters[i] != 0 && (i + 1 == to || p.advance[i + 1] != 0)) good = i + 1;
                    }
                    to = good;
                }
                while (to > from && is_space(p.text[to - 1])) --to;
            }
            place(p, from, to, false, rest);
            return false;
        }
        place(p, from, to, more && !hard, false);
        from = to;
    }
    return true;
}

// soft: the paragraph goes on in the next line. dots: the text was cut here
void Layout::place(Paragraph& p, std::uint32_t from, std::uint32_t to, bool soft, bool dots)
{
    struct Unit { Cluster c; const Run* run; const std::vector<Shaped>* glyphs; bool rtl; };
    std::vector<Unit> units;                               // from left to right
    std::vector<std::unique_ptr<std::vector<Shaped>>> kept; // parts of runs, shaped again
    const bool rtl = p.bidi.rtl();
    for (const Bidi::Run& b : p.bidi.line(from, to - from))
    {
        const std::uint32_t b0 = static_cast<std::uint32_t>(b.first), b1 = static_cast<std::uint32_t>(b.first + b.length);
        const bool back = (b.level & 1) != 0;
        std::size_t r0 = 0;
        while (r0 < p.runs.size() && p.runs[r0].last <= b0) ++r0;
        std::size_t r1 = r0;
        while (r1 < p.runs.size() && p.runs[r1].first < b1) ++r1;
        for (std::size_t i = 0; i < r1 - r0; ++i)
        {
            const Run& r = p.runs[back ? r1 - 1 - i : r0 + i];
            const std::uint32_t a = std::max(r.first, b0), z = std::min(r.last, b1);
            if (r.kind != Run::Kind::Letters)
            {
                for (std::uint32_t j = 0; j < z - a; ++j)
                {
                    const std::uint32_t c = back ? z - 1 - j : a + j;
                    units.push_back({{c, c + 1, 0, 0, p.advance[c]}, &r, &r.glyphs, back});
                }
                continue;
            }
            const std::vector<Shaped>* g = &r.glyphs;
            if (a != r.first || z != r.last || back != ((r.level & 1) != 0))
            {
                kept.push_back(std::make_unique<std::vector<Shaped>>(shape_run(p, r, a, z, back)));
                g = kept.back().get();
            }
            for (const Cluster& c : clusters(*g, a, z, back, styles_[r.style].size / r.font->units)) units.push_back({c, &r, g, back});
        }
    }

    // Spaces where a line breaks hang over its edge
    std::uint32_t seen = to;
    if (soft) while (seen > from && is_space(p.text[seen - 1])) --seen;
    float wide = 0, hang = 0;
    for (const Unit& u : units) (u.c.first < seen ? wide : hang) += u.c.advance;

    if (options_.align == 5 && soft && options_.width > wide)
    {
        const auto is_gap = [&](const Unit& u, bool spaces)
        {
            if (u.c.last >= seen) return false;
            if (spaces) return word_space(p.text[u.c.first]) || p.text[u.c.first] == 0x3000;
            return u.run->kind == Run::Kind::Letters && without_spaces(u.run->script);
        };
        for (const bool spaces : {true, false})
        {
            const std::ptrdiff_t n = std::count_if(units.begin(), units.end(), [&](const Unit& u) { return is_gap(u, spaces); });
            if (n == 0) continue;
            const float more = (options_.width - wide) / static_cast<float>(n);
            for (Unit& u : units) if (is_gap(u, spaces)) u.c.advance += more;
            wide = options_.width;
            break;
        }
    }

    Run end;
    float dots_wide = 0;
    if (dots)
    {
        end = dots_for(p, to);
        for (const Shaped& g : end.glyphs) dots_wide += g.ax * styles_[end.style].size / end.font->units;
        wide += dots_wide;
    }

    Line l;
    l.first = p.first + from;
    l.last = p.first + to;
    l.rtl = rtl;
    l.soft = soft;
    l.width = wide;
    l.top = lines_.empty() ? 0 : lines_.back().top + lines_.back().height;
    float up = 0, down = 0, gap = 0;
    const auto tall = [&](const Font& f, const Style& s)
    {
        up = std::max(up, f.ascender * s.size + s.shift);
        down = std::max(down, f.descender * s.size - s.shift);
        gap = std::max(gap, f.gap * s.size);
    };
    if (options_.line_height > 0)
    {
        // Even steps, whatever is in the line
        tall(*base_.font, base_);
        l.height = options_.line_height;
        up += (l.height - up - down) / 2;
    }
    else
    {
        const Run* before = nullptr;
        for (const Unit& u : units) if (u.run != before) { before = u.run; tall(*u.run->font, styles_[u.run->style]); }
        if (units.empty()) { const Style& s = style_at(l.first); tall(*s.font, s); }
        if (dots) tall(*end.font, styles_[end.style]);
        l.height = up + down + gap;
    }
    l.baseline = std::floor(l.top + up + 0.5f);
    l.glyph0 = static_cast<std::uint32_t>(glyphs_.size());
    l.mark0 = static_cast<std::uint32_t>(decorations_.size());

    const auto draw = [&](const std::vector<Shaped>& g, std::size_t a, std::size_t z, const FontRef& font, std::uint32_t style, std::uint32_t first, float x)
    {
        const Style& s = styles_[style];
        const float k = s.size / font->units;
        for (std::size_t i = a; i < z; ++i)
        {
            glyphs_.push_back({g[i].glyph, first, font, x + g[i].dx * k, l.baseline - s.shift - g[i].dy * k, g[i].ax * k, style});
            x += g[i].ax * k;
        }
    };
    float x = rtl ? -hang : 0;
    if (dots && rtl) { draw(end.glyphs, 0, end.glyphs.size(), end.font, end.style, l.last, x); x += dots_wide; }
    for (const Unit& u : units)
    {
        const std::uint32_t style = style_of_[p.first + u.c.first];
        const Style& s = styles_[style];
        draw(*u.glyphs, u.c.from, u.c.to, u.run->font, style, p.first + u.c.first, x);
        const float right = x + u.c.advance;
        if (u.c.first < seen && right > x)
        {
            const auto mark = [&](float at) // the middle of the stroke, up from the baseline
            {
                const float high = std::max(s.font->thickness * s.size, 1.0f), y = l.baseline - s.shift - at * s.size - high / 2;
                decorations_.push_back({x, right, y, y + high, style, p.first + u.c.first});
            };
            if (s.underline) mark(s.font->underline);
            if (s.strike) mark(s.font->strike);
        }
        // The letters of a ligature share its width equally
        std::uint32_t n = 0;
        for (std::uint32_t i = u.c.first; i < u.c.last; ++i) n += p.letters[i] != 0;
        n = std::max(n, 1u);
        const float part = u.c.advance / static_cast<float>(n);
        const std::ptrdiff_t before = static_cast<std::ptrdiff_t>(l.cells.size());
        std::uint32_t a = u.c.first;
        for (std::uint32_t i = 0; i < n; ++i)
        {
            std::uint32_t z = a + 1;
            while (z < u.c.last && (p.letters[z - 1] == 0 || i + 1 == n)) ++z;
            const std::uint32_t where = u.rtl ? n - 1 - i : i;
            l.cells.push_back({p.first + a, p.first + z, x + part * static_cast<float>(where), x + part * static_cast<float>(where + 1), u.rtl, false});
            a = z;
        }
        if (u.rtl) std::reverse(l.cells.begin() + before, l.cells.end());
        x = right;
    }
    if (dots && !rtl) draw(end.glyphs, 0, end.glyphs.size(), end.font, end.style, l.last, x);

    // The end of the paragraph counts as a letter too: it can be selected and deleted
    if (!soft && !dots && to == p.length && p.next > p.first + p.length && (to == 0 || p.lines[to - 1] != 2 || from == to))
    {
        const Cell c{p.first + p.length, p.next, rtl ? 0 : x, rtl ? 0 : x, rtl, true};
        l.cells.insert(rtl ? l.cells.begin() : l.cells.end(), c);
        l.last = p.next;
    }
    l.glyph1 = static_cast<std::uint32_t>(glyphs_.size());
    l.mark1 = static_cast<std::uint32_t>(decorations_.size());
    lines_.push_back(std::move(l));
}

void Layout::finish()
{
    width_ = 0;
    for (const Line& l : lines_) width_ = std::max(width_, l.width);
    const float box = options_.width > 0 ? options_.width : width_;
    for (Line& l : lines_)
    {
        bool right = l.rtl;
        if (options_.align == 1) right = !l.rtl;
        if (options_.align == 2) right = false;
        if (options_.align == 4) right = true;
        const float x = options_.align == 3 ? (box - l.width) / 2 : right ? box - l.width : 0;
        l.left = x;
        for (Cell& c : l.cells) { c.left += x; c.right += x; }
        for (std::uint32_t i = l.glyph0; i < l.glyph1; ++i) glyphs_[i].x += x;
        for (std::uint32_t i = l.mark0; i < l.mark1; ++i) { decorations_[i].x0 += x; decorations_[i].x1 += x; }
    }
    height_ = lines_.empty() ? 0 : lines_.back().top + lines_.back().height;
}

// --- Carets ---------------------------------------------------------------------------------------------------------------
namespace
{
struct Range { std::size_t first, last; };
// The cells without the line end
Range letters_of(const Line& l)
{
    Range r{0, l.cells.size()};
    if (r.first < r.last && l.cells[r.first].end) ++r.first;
    if (r.first < r.last && l.cells[r.last - 1].end) --r.last;
    return r;
}
Spot left_of(const Cell& c) { return c.rtl ? Spot{c.last, -1, true} : Spot{c.first, -1, false}; }
Spot right_of(const Cell& c) { return c.rtl ? Spot{c.first, -1, false} : Spot{c.last, -1, true}; }
}

std::uint32_t Layout::line_at(std::uint32_t index, bool after) const
{
    std::uint32_t i = 0;
    const std::uint32_t n = static_cast<std::uint32_t>(lines_.size());
    while (i + 1 < n && (index > lines_[i].last || (index == lines_[i].last && !(after && lines_[i].soft)))) ++i;
    return i;
}

std::size_t Layout::slot_at(const Line& l, std::uint32_t index, bool after) const
{
    const Range r = letters_of(l);
    for (std::size_t i = r.first; after && i < r.last; ++i)
    {
        const Cell& c = l.cells[i];
        if (index > c.first && index <= c.last) return i + (c.rtl ? 0 : 1);
    }
    for (std::size_t i = r.first; i < r.last; ++i)
    {
        const Cell& c = l.cells[i];
        if (index >= c.first && index < c.last) return i + (c.rtl ? 1 : 0);
    }
    return l.rtl ? r.first : r.last; // the end of the line
}

CaretPlace Layout::caret(std::uint32_t index, bool after)
{
    update();
    index = std::min(index, static_cast<std::uint32_t>(text_.size()));
    const std::uint32_t i = line_at(index, after);
    const Line& l = lines_[i];
    const std::size_t s = slot_at(l, index, after);
    const Range r = letters_of(l);
    CaretPlace p;
    p.line = i;
    p.top = l.top;
    p.height = l.height;
    p.rtl = l.rtl;
    if (r.first == r.last) p.x = l.left;
    else p.x = s < r.last ? l.cells[s].left : l.cells[r.last - 1].right;
    for (std::size_t k = r.first; k < r.last; ++k)
    {
        const Cell& c = l.cells[k];
        if (after ? index > c.first && index <= c.last : index >= c.first && index < c.last) p.rtl = c.rtl;
    }
    return p;
}

Spot Layout::line_end(const Line& l) const
{
    for (const Cell& c : l.cells) if (c.end) return {c.first, -1, false};
    return {l.last, -1, l.soft};
}

Spot Layout::hit_line(const Line& l, float x) const
{
    const Range r = letters_of(l);
    if (r.first == r.last) return {l.first, -1, false};
    if (x < l.cells[r.first].left) return l.rtl && !l.soft ? line_end(l) : left_of(l.cells[r.first]);
    if (x >= l.cells[r.last - 1].right) return !l.rtl && !l.soft ? line_end(l) : right_of(l.cells[r.last - 1]);
    std::size_t i = r.first;
    while (i + 1 < r.last && x >= l.cells[i].right) ++i;
    const Cell& c = l.cells[i];
    Spot s = x < (c.left + c.right) / 2 ? left_of(c) : right_of(c);
    s.character = static_cast<std::int32_t>(c.first);
    return s;
}

Spot Layout::hit(float x, float y)
{
    update();
    std::size_t i = 0;
    while (i + 1 < lines_.size() && y >= lines_[i].top + lines_[i].height) ++i;
    Spot s = hit_line(lines_[i], x);
    if (y < 0 || y >= height_) s.character = -1;
    return s;
}

Spot Layout::move(std::uint32_t index, bool after, int how, float goal)
{
    update();
    const std::uint32_t n = static_cast<std::uint32_t>(text_.size());
    index = std::min(index, n);
    const std::uint32_t at = line_at(index, after);
    const Line& l = lines_[at];
    const Spot stay{index, -1, after};
    // Over the letter next to the caret, as seen on the screen
    const auto cross = [&](const Line& line, std::size_t slot, bool right, Spot& out)
    {
        const Range r = letters_of(line);
        if (right ? slot >= r.last : slot <= r.first) return false;
        out = right ? right_of(line.cells[slot]) : left_of(line.cells[slot - 1]);
        // The end of a line that goes on is the same place as the start of the next one
        if (line.soft && out.index == line.last) out.after = false;
        return true;
    };
    switch (how)
    {
    case 0: case 1:
    {
        const bool right = how == 1;
        Spot s;
        if (cross(l, slot_at(l, index, after), right, s)) return s;
        if (right != l.rtl) return at + 1 < lines_.size() ? Spot{lines_[at + 1].first, -1, false} : stay;
        if (at == 0) return stay;
        const Line& before = lines_[at - 1];
        const Spot e = line_end(before);
        if (before.soft && cross(before, slot_at(before, e.index, e.after), right, s)) return s;
        return e;
    }
    case 2: case 3:
    {
        if (n == 0) return stay;
        const std::vector<std::uint8_t> words = breaks(text_.data(), n, Break::Word, language_);
        const auto begins = [&](std::uint32_t i) { return i == 0 || i == n || (words[i - 1] != 0 && (!is_space(text_[i]) || is_paragraph_end(text_[i]))); };
        if ((how == 3) != l.rtl) { while (index < n) if (begins(++index)) break; }
        else { while (index > 0) if (begins(--index)) break; }
        return {index, -1, false};
    }
    case 4: case 5:
    {
        if (how == 4 && at == 0) return {0, -1, false};
        if (how == 5 && at + 1 >= lines_.size()) return line_end(l);
        Spot s = hit_line(lines_[how == 4 ? at - 1 : at + 1], goal >= 0 ? goal : caret(index, after).x);
        s.character = -1;
        return s;
    }
    case 6: return {l.first, -1, false};
    case 7: return line_end(l);
    default: return stay;
    }
}

std::vector<float> Layout::selection(std::uint32_t first, std::uint32_t last)
{
    update();
    std::vector<float> out;
    for (const Line& l : lines_)
    {
        bool open = false; // the rectangle before goes on
        for (const Cell& c : l.cells)
        {
            if (c.first >= last || c.last <= first) { open = false; continue; }
            float a = c.left, b = c.right;
            if (c.end)
            {
                const float w = style_at(c.first).size / 4;
                if (c.rtl) a -= w; else b += w;
            }
            if (b <= a) continue;
            if (open) out[out.size() - 2] = b;
            else out.insert(out.end(), {a, l.top, b, l.top + l.height});
            open = true;
        }
    }
    return out;
}
}
