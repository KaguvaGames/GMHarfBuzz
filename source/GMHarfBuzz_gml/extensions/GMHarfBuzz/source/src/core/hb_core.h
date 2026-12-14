// GMHarfBuzz without GameMaker: fonts, Unicode's rules, layouts and their triangles
#pragma once
#include "hb_atlas.h"

#include <hb-ot.h>
#include <hb.h>

#include <cstdint>
#include <memory>
#include <string>
#include <string_view>
#include <unordered_map>
#include <vector>

namespace gmhb
{
using Text = std::u32string;
Text from_utf8(std::string_view s); // also GameMaker's HTML5 form of letters above U+FFFF; damaged bytes become U+FFFD
std::string to_utf8(const Text& t);

// --- Fonts ------------------------------------------------------------------------------------------------------------
enum class Emoji { None, Vector, Pictures };

struct Font
{
    std::uint32_t id = 0;
    hb_blob_t* blob = nullptr;
    hb_face_t* face = nullptr;
    hb_font_t* font = nullptr; // scale = units per em
    std::vector<hb_feature_t> features;
    float units = 1000;
    float ascender = 0, descender = 0, gap = 0; // share of the size, descender above 0
    float underline = -0.1f, thickness = 0.05f, strike = 0.3f; // up from the baseline
    Emoji emoji = Emoji::None;
    int faces = 1;
    bool variable = false;
    struct Fallback { std::shared_ptr<Font> font; std::vector<hb_script_t> scripts; };
    std::vector<Fallback> fallbacks;

    Font() = default;
    Font(const Font&) = delete;
    Font& operator=(const Font&) = delete;
    ~Font();
    bool has(char32_t c) const;
    std::string name(hb_ot_name_id_t id) const;
};
using FontRef = std::shared_ptr<Font>;

// nullptr and a reason when the bytes are no font
FontRef open_font(const void* bytes, std::size_t size, unsigned face, std::string& error);
// "wght=700, wdth=80"
FontRef vary_font(const Font& from, std::string_view axes, std::string& error);
FontRef style_font(const Font& from, float bold, float slant);
// Fallbacks, features or word lists are others: layouts have to be worked out again
void rules_changed();
std::uint64_t rules();
bool parse_features(std::string_view text, std::vector<hb_feature_t>& out, std::string& error);
bool parse_scripts(std::string_view text, std::vector<hb_script_t>& out, std::string& error);

struct Shaped { std::uint32_t glyph, cluster; float dx, dy, ax, ay; }; // font units, y up
// Part of a text, seen together with what is around it. Results in visual order, left to right
std::vector<Shaped> shape(const Font& font, const char32_t* text, std::size_t length, std::size_t from, std::size_t count, hb_direction_t direction,
                          hb_script_t script, hb_language_t language, const std::vector<hb_feature_t>& features);

// --- Unicode ----------------------------------------------------------------------------------------------------------
enum class Break : std::int32_t { Letter, Word, Line };
// For each character whether a break may follow: 0 = no, 1 = yes, 2 = must (only lines)
std::vector<std::uint8_t> breaks(const char32_t* text, std::size_t length, Break kind, const std::string& language);
bool add_words(const std::uint8_t* bytes, std::size_t size, std::string& error);
void clear_words();
bool is_space(char32_t c);
bool is_paragraph_end(char32_t c);
bool emoji_by_default(char32_t c);
bool is_pictograph(char32_t c);
bool starts_right_to_left(const Text& t);
struct ScriptRun { std::size_t first, length; hb_script_t script; };
std::vector<ScriptRun> script_runs(const char32_t* text, std::size_t length);
// The levels of one paragraph (direction: 0 = automatic, 1 = left to right, 2 = right to left) and of its lines
class Bidi
{
public:
    Bidi(const char32_t* text, std::size_t length, int direction);
    ~Bidi();
    Bidi(const Bidi&) = delete;
    Bidi& operator=(const Bidi&) = delete;
    const std::uint8_t* levels() const { return levels_; }
    bool rtl() const { return (base_ & 1) != 0; }
    struct Run { std::size_t first, length; std::uint8_t level; };
    // From left to right
    std::vector<Run> line(std::size_t first, std::size_t length) const;

private:
    const void* algorithm_ = nullptr;
    const void* paragraph_ = nullptr;
    const std::uint8_t* levels_ = nullptr;
    std::vector<std::uint8_t> plain_; // when SheenBidi can't help
    std::uint8_t base_ = 0;
};

// --- Layouts ----------------------------------------------------------------------------------------------------------
struct Style
{
    FontRef font;
    float size = 16;
    std::int32_t color = -1; // GameMaker's order (red lowest); -1 = the draw colour
    float alpha = 1;
    bool underline = false, strike = false;
    float shift = 0, spacing = 0;
    float outline = 0;
    std::uint32_t outline_color = 0;
    float outline_alpha = 1;
    float shadow_x = 0, shadow_y = 0, shadow_blur = 0;
    std::uint32_t shadow_color = 0;
    float shadow_alpha = 0;
    std::vector<hb_feature_t> features;
};

struct Glyph
{
    std::uint32_t glyph, first; // first character it shows
    FontRef font;
    float x, y;                 // origin from the layout's top left, y down
    float advance;
    std::uint32_t style;
};
// What a reader takes for one letter, or the end of a paragraph
struct Cell { std::uint32_t first, last; float left, right; bool rtl, end; };
struct Line
{
    std::uint32_t first = 0, last = 0;
    float left = 0, top = 0, width = 0, height = 0, baseline = 0;
    bool rtl = false;
    bool soft = false;       // the paragraph goes on in the next line
    std::vector<Cell> cells; // left to right
    std::uint32_t glyph0 = 0, glyph1 = 0, mark0 = 0, mark1 = 0; // its glyphs and underlines
};
struct Spot { std::uint32_t index = 0; std::int32_t character = -1; bool after = false; };
struct CaretPlace { float x = 0, top = 0, height = 0; std::uint32_t line = 0; bool rtl = false; };

struct Options
{
    float width = 0;
    std::int32_t align = 0, direction = 0, wrap = 0;
    float line_height = 0, letter_spacing = 0, word_spacing = 0;
    std::int32_t max_lines = 0;
    float tab = 0;
    bool operator==(const Options& o) const
    {
        return width == o.width && align == o.align && direction == o.direction && wrap == o.wrap && line_height == o.line_height &&
               letter_spacing == o.letter_spacing && word_spacing == o.word_spacing && max_lines == o.max_lines && tab == o.tab;
    }
    bool operator!=(const Options& o) const { return !(*this == o); }
};

struct Vertex { float x, y, letter, u, v; std::uint32_t color; float kind, range, grow, blur; };
static_assert(sizeof(Vertex) == 40);
struct Batch { std::int32_t page; std::uint32_t first, count; };

struct Span { std::uint32_t first, last; std::int32_t what; float value; FontRef font; std::vector<hb_feature_t> features; };
constexpr std::int32_t SPAN_FEATURES = 100;

// The letters that neither the font nor its fallbacks have, each once
Text missing_letters(const FontRef& font, const Text& text);

struct Run;
struct Paragraph;

class Layout
{
public:
    Layout(FontRef font, float size, Text text);
    void set_text(Text t);
    void set_options(const Options& o);
    const Options& options() const { return options_; }
    void set_language(std::string_view l);
    void add_span(Span s);
    void clear_spans();

    const Text& text() const { return text_; }
    template<class F> void each_font(F f) const { f(base_.font.get()); for (const Span& s : spans_) f(s.font.get()); }
    const std::vector<Line>& lines() { update(); return lines_; }
    const std::vector<Glyph>& glyphs() { update(); return glyphs_; }
    float width() { update(); return width_; }
    float height() { update(); return height_; }
    int missing() { update(); return missing_; }
    bool truncated() { update(); return truncated_; }

    CaretPlace caret(std::uint32_t index, bool after);
    Spot hit(float x, float y);
    Spot move(std::uint32_t index, bool after, int how, float goal);
    std::vector<float> selection(std::uint32_t first, std::uint32_t last);

    // Returns the version of the triangles for this scale. full = letters are missing for want of room
    std::uint64_t mesh(float scale, bool& full);
    const std::vector<Vertex>& vertices() const { return vertices_; }
    const std::vector<Batch>& batches() const { return batches_; }

private:
    void update();
    void make_styles();
    bool paragraph(std::uint32_t first, std::uint32_t last, std::uint32_t next);
    void runs(Paragraph& p);
    std::vector<Shaped> shape_run(const Paragraph& p, const Run& r, std::uint32_t from, std::uint32_t to, bool rtl) const;
    void place(Paragraph& p, std::uint32_t from, std::uint32_t to, bool soft, bool dots);
    Run dots_for(const Paragraph& p, std::uint32_t at) const;
    const Style& style_at(std::uint32_t index) const;
    void finish();
    void build(float scale, bool& full);
    std::uint32_t line_at(std::uint32_t index, bool after) const;
    std::size_t slot_at(const Line& l, std::uint32_t index, bool after) const; // before which cell the caret is
    Spot line_end(const Line& l) const;
    Spot hit_line(const Line& l, float x) const;

    Style base_;
    Text text_;
    Options options_;
    std::string language_;
    std::vector<Span> spans_;

    bool dirty_ = true;
    std::uint64_t rules_ = 0;
    std::vector<Style> styles_;
    std::vector<std::uint32_t> style_of_; // one for each character
    std::vector<Line> lines_;
    std::vector<Glyph> glyphs_;
    struct Decoration { float x0, x1, y0, y1; std::uint32_t style, first; };
    std::vector<Decoration> decorations_;
    float width_ = 0, height_ = 0;
    int missing_ = 0;
    bool truncated_ = false;

    std::vector<Vertex> vertices_;
    std::vector<Batch> batches_;
    struct Seen { std::int32_t page; std::uint32_t generation; };
    std::vector<Seen> seen_;
    float scale_low_ = 0, scale_high_ = 0;
    std::uint64_t version_ = 0;
    bool full_ = false;
};

// --- Pictures of glyphs, shared by all layouts --------------------------------------------------------------------------
struct Picture
{
    Place place;
    std::uint32_t generation = 0;
    float left = 0, top = 0; // of the picture from the glyph's origin, texels, y down
    float texel = 0;         // size of a texel at size 1
    bool empty = false;      // nothing to see, such as a space
};

class Glyphs
{
public:
    Atlas atlas;
    // pixels: how large the size is on the screen. nullptr = no room
    const Picture* get(const Font& font, std::uint32_t glyph, float pixels, std::uint64_t protect);
    void forget(std::uint32_t font);
    void clear();
    std::size_t count() const { return all_.size(); }
    std::uint64_t made() const { return made_; }
    // The sizes at which get() gives the same picture as for `pixels`
    static void same(const Font& font, float pixels, float& low, float& high);

private:
    std::unordered_map<std::uint64_t, Picture> all_;
    std::uint64_t swept_ = 0, made_ = 0;
};
Glyphs& glyphs();

struct ColorPicture
{
    int left = 0, top = 0, width = 0, height = 0;
    float texel = 0;                  // size of a texel at size 1
    std::vector<std::uint8_t> texels; // red, green, blue (times alpha), alpha
};
// False = this glyph has no colours
bool color_picture(const Font& font, std::uint32_t glyph, float pixels, ColorPicture& out);

constexpr float RANGE = 1.0f / 6.0f; // how far distance fields reach, share of the size
constexpr int KIND_SOLID = 4, KIND_COLOR = 5, KIND_SHADOW_OF_COLOR = 6, KIND_TINTED = 8;
}
