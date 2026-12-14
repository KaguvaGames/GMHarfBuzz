// Layouts with real fonts: layout_test <folder with the Noto fonts> <folder with the .hbwords files>
#include "hb_core.h"

#include <chrono>
#include <cmath>
#include <cstdio>
#include <fstream>
#include <random>
#include <sstream>

using namespace gmhb;
static int good = 0, bad = 0;
#define CHECK(x) ((x) ? void(++good) : (void(++bad), void(std::printf("FAILED line %d: %s\n", __LINE__, #x))))

static std::string fonts;
static std::string slurp(const std::string& p) { std::ifstream f(p, std::ios::binary); std::stringstream s; s << f.rdbuf(); return s.str(); }
static FontRef load(const char* name)
{
    const std::string b = slurp(fonts + "/" + name + ".ttf");
    std::string e;
    FontRef f = open_font(b.data(), b.size(), 0, e);
    if (!f) { std::printf("%s: %s\n", name, e.c_str()); std::exit(2); }
    return f;
}
static bool near(float a, float b, float by = 0.05f) { return std::fabs(a - b) <= by; }

// What has to hold for every layout
static bool sound(Layout& l, std::string& why)
{
    const std::uint32_t n = static_cast<std::uint32_t>(l.text().size());
    const auto& lines = l.lines();
    if (lines.empty()) { why = "no lines"; return false; }
    std::uint32_t at = 0;
    float top = 0;
    for (const Line& k : lines)
    {
        if (k.first != at) { why = "a hole between lines"; return false; }
        at = k.last;
        if (!near(k.top, top, 0.1f)) { why = "lines apart"; return false; }
        top = k.top + k.height;
        std::vector<int> seen(k.last - k.first, 0);
        for (std::size_t i = 0; i < k.cells.size(); ++i)
        {
            const Cell& c = k.cells[i];
            if (c.first >= c.last || c.first < k.first || c.last > k.last) { why = "a cell outside its line"; return false; }
            for (std::uint32_t j = c.first; j < c.last; ++j) ++seen[j - k.first];
            if (i > 0 && !near(k.cells[i - 1].right, c.left, 0.1f)) { why = "a hole between cells"; return false; }
        }
        for (const int s : seen) if (s != 1) { why = "a character without a cell, or with two"; return false; }
    }
    if (!l.truncated() && at != n && !(l.options().max_lines > 0)) { why = "text without a line"; return false; }
    // Right takes the caret through the whole text (left in a text from right to left)
    bool mixed = false; // "right" goes forward in one paragraph and back in the next
    for (const Line& k : lines) mixed = mixed || k.rtl != lines[0].rtl;
    for (const int how : {1, 3, 5})
    {
        if (mixed && how != 5) continue;
        Spot s{0, -1, false};
        std::uint32_t steps = 0;
        for (; steps < 3 * n + 10; ++steps)
        {
            const Spot t = l.move(s.index, s.after, lines[0].rtl && how != 5 ? how - 1 : how, how == 5 ? 10.0f : -1.0f);
            if (t.index > n) { why = "a caret outside the text"; return false; }
            if (t.index == s.index && t.after == s.after) break;
            s = t;
        }
        if (steps >= 3 * n + 10) { why = "the caret runs in circles, move " + std::to_string(how); return false; }
    }
    // A caret is where a click on it puts it
    for (std::uint32_t i = 0; i <= n; ++i)
    {
        const CaretPlace p = l.caret(i, false);
        if (!(p.height > 0) || p.line >= lines.size()) { why = "a caret without a line"; return false; }
        const Line& k = lines[p.line];
        bool overlap = false; // a letter of width 0
        for (const Cell& c : k.cells) overlap = overlap || c.right <= c.left;
        if (overlap || l.truncated() || l.options().max_lines > 0) continue;
        const Spot h = l.hit(p.x, p.top + p.height / 2);
        const CaretPlace q = l.caret(h.index, h.after);
        if (q.line != p.line || !near(q.x, p.x, 0.1f)) { why = "caret " + std::to_string(i) + " at " + std::to_string(p.x) + ", the click goes to " + std::to_string(h.index) + " at " + std::to_string(q.x); return false; }
    }
    return true;
}

int main(int argc, char** argv)
{
    if (argc < 3) return 2;
    fonts = argv[1];
    FontRef sans = load("NotoSans"), arab = load("NotoNaskhArabic"), hebr = load("NotoSansHebrew"), deva = load("NotoSansDevanagari"), thai = load("NotoSansThai"),
            sc = load("NotoSansSC"), colr = load("Noto-COLRv1"), cbdt = load("NotoColorEmoji"), khmr = load("NotoSansKhmer"), mymr = load("NotoSansMyanmar"), nast = load("NotoNastaliqUrdu");
    sans->fallbacks = {{arab, {HB_SCRIPT_ARABIC}}, {hebr, {}}, {deva, {}}, {thai, {}}, {khmr, {}}, {mymr, {}}, {sc, {}}, {colr, {}}};
    CHECK(colr->emoji == Emoji::Vector && cbdt->emoji == Emoji::Pictures && sans->emoji == Emoji::None);
    CHECK(sans->variable && sans->name(HB_OT_NAME_ID_FONT_FAMILY) == "Noto Sans");
    std::string e;
    const auto make = [&](const char* t, float width = 0, int align = 0, int lines = 0) { Layout l(sans, 32, from_utf8(t)); Options o; o.width = width; o.align = align; o.max_lines = lines; l.set_options(o); return l; };

    {   // Plain text
        Layout l = make("Hello");
        CHECK(l.lines().size() == 1 && l.glyphs().size() == 5 && l.missing() == 0);
        float w = 0;
        for (const Glyph& g : l.glyphs()) w += g.advance;
        CHECK(near(w, l.width()) && near(l.height(), (sans->ascender + sans->descender) * 32));
        CHECK(near(l.caret(0, false).x, 0) && near(l.caret(5, false).x, l.width()));
        Layout two = make("a\nb\r\n\nc");
        CHECK(two.lines().size() == 4 && two.lines()[2].width == 0 && two.lines()[1].last == 5);
        Layout ends = make("abc\n");
        CHECK(ends.lines().size() == 2 && ends.caret(4, false).line == 1 && ends.caret(3, false).line == 0);
        Layout none = make("");
        CHECK(none.lines().size() == 1 && none.height() > 30 && none.caret(0, false).x == 0);
    }
    {   // Lines
        Layout l = make("The quick brown fox jumps over the lazy dog", 200);
        CHECK(l.lines().size() >= 4);
        for (const Line& k : l.lines()) CHECK(k.width <= 200.01f && l.text()[k.last - 1 - (k.soft ? 1 : 0)] != ' ');
        Layout word = make("Donaudampfschifffahrtsgesellschaft", 100);
        CHECK(word.lines().size() > 4);
        for (const Line& k : word.lines()) CHECK(k.width <= 101);
        Layout narrow = make("abc", 1);
        CHECK(narrow.lines().size() == 3);
        Layout just = make("The quick brown fox jumps over the lazy dog", 200, 5);
        for (const Line& k : just.lines()) if (k.soft) { CHECK(near(k.width, 200)); float right = 0; for (const Cell& c : k.cells) if (!is_space(just.text()[c.first])) right = std::max(right, c.right); CHECK(near(right, 200, 0.2f)); }
        Layout cjk = make("\xE6\x97\xA5\xE6\x9C\xAC\xE8\xAA\x9E\xE3\x81\xAE\xE6\x96\x87\xE7\xAB\xA0\xE3\x80\x82\xE6\x97\xA5\xE6\x9C\xAC\xE8\xAA\x9E", 150, 5);
        CHECK(cjk.lines().size() == 3 && near(cjk.lines()[0].width, 150) && cjk.missing() == 0);
        Layout cut = make("The quick brown fox jumps over the lazy dog", 200, 0, 2);
        CHECK(cut.lines().size() == 2 && cut.truncated() && cut.width() <= 200.01f);
        CHECK(cut.glyphs().back().glyph == [&] { hb_codepoint_t g = 0; hb_font_get_nominal_glyph(sans->font, 0x2026, &g); return g; }());
        Layout fits = make("one two", 500, 0, 1);
        CHECK(!fits.truncated());
        Layout right = make("ab\nabcd", 0, 4);
        CHECK(near(right.lines()[0].left + right.lines()[0].width, right.width()) && right.lines()[1].left == 0);
        Layout tab = make("a\tb\tc");
        hb_codepoint_t sp = 0;
        hb_font_get_nominal_glyph(sans->font, ' ', &sp);
        const float stop = static_cast<float>(hb_font_get_glyph_h_advance(sans->font, sp)) / sans->units * 32 * 8;
        CHECK(near(tab.caret(2, false).x, stop) && near(tab.caret(4, false).x, stop * 2));
    }
    {   // From right to left
        Layout l = make("\xD7\xA9\xD7\x9C\xD7\x95\xD7\x9D"); // shalom
        CHECK(l.lines()[0].rtl && l.missing() == 0);
        CHECK(near(l.caret(0, false).x, l.width()) && near(l.caret(4, false).x, 0));
        CHECK(l.glyphs()[0].first == 3 && l.move(0, false, 0, -1).index == 1 && l.move(1, false, 1, -1).index == 0);
        Layout wide = make("\xD7\xA9\xD7\x9C\xD7\x95\xD7\x9D", 300);
        CHECK(near(wide.lines()[0].left + wide.width(), 300));
        // lam + alef share one glyph: the caret goes through its middle
        Layout lam = make("\xD9\x84\xD8\xA7");
        CHECK(lam.lines()[0].cells.size() == 2 && lam.caret(1, false).x > 2 && lam.caret(1, false).x < lam.width() - 2);
        // "abc SHALOM def": the click left of the Hebrew word and the selection across the border
        Layout mix = make("abc \xD7\xA9\xD7\x9C\xD7\x95\xD7\x9D def");
        CHECK(!mix.lines()[0].rtl && mix.selection(2, 6).size() == 8);
        CHECK(mix.selection(0, 12).size() == 4 && mix.caret(4, true).x < mix.caret(4, false).x);
        std::vector<std::uint32_t> path;
        Spot s{0, -1, false};
        for (int i = 0; i < 40; ++i) { const Spot t = mix.move(s.index, s.after, 1, -1); if (t.index == s.index && t.after == s.after) break; const float x0 = mix.caret(s.index, s.after).x, x1 = mix.caret(t.index, t.after).x; CHECK(x1 > x0 - 0.01f); s = t; path.push_back(s.index); }
        CHECK(path.size() >= 12 && path.back() == 12);
        Layout dots = make("\xD7\xA9\xD7\x9C\xD7\x95\xD7\x9D \xD7\xA9\xD7\x9C\xD7\x95\xD7\x9D \xD7\xA9\xD7\x9C\xD7\x95\xD7\x9D", 150, 0, 1);
        CHECK(dots.truncated() && dots.glyphs()[0].x >= -0.01f + dots.lines()[0].left);
    }
    {   // Words without spaces
        const char* thai_text = "\xE0\xB8\xAA\xE0\xB8\xA7\xE0\xB8\xB1\xE0\xB8\xAA\xE0\xB8\x94\xE0\xB8\xB5\xE0\xB8\x8A\xE0\xB8\xB2\xE0\xB8\xA7\xE0\xB9\x82\xE0\xB8\xA5\xE0\xB8\x81"; // sawatdi chao lok
        const Text t = from_utf8(thai_text);
        auto b = breaks(t.data(), t.size(), Break::Line, "th");
        CHECK(std::count(b.begin(), b.end(), 1) == 1);
        for (const char* w : {"thai", "khmer", "burmese", "lao"}) { const std::string f = slurp(std::string(argv[2]) + "/" + w + ".hbwords"); CHECK(add_words(reinterpret_cast<const std::uint8_t*>(f.data()), f.size(), e)); }
        b = breaks(t.data(), t.size(), Break::Line, "th");
        CHECK(b[5] == 1 && std::count(b.begin(), b.end(), 1) >= 2 && b[2] == 0);
        CHECK(!add_words(reinterpret_cast<const std::uint8_t*>("HBW1xxxxxxxxxxxxxxxxxxx"), 20, e));
    }
    {   // Styles
        Layout l = make("plain big plain");
        l.add_span({6, 9, 1, 64, nullptr, {}});
        CHECK(l.height() > 80);
        l.add_span({0, 5, 2, 255, nullptr, {}});
        l.add_span({0, 5, 4, 1, nullptr, {}});
        l.add_span({0, 5, 8, 2, nullptr, {}});
        l.add_span({0, 5, 15, 1, nullptr, {}});
        bool full = false;
        const std::uint64_t v = l.mesh(1, full);
        CHECK(!full && l.vertices().size() == (13 + 5 + 10 + 10) * 6);
        CHECK(l.mesh(1, full) == v && l.mesh(0.9f, full) == v && l.mesh(6, full) != v);
        l.clear_spans();
        CHECK(near(l.height(), (sans->ascender + sans->descender) * 32));
        Layout wide = make("abc");
        const float w = wide.width();
        Options o; o.letter_spacing = 10;
        wide.set_options(o);
        CHECK(near(wide.width(), w + 30));
        Layout ar = make("\xD8\xB3\xD9\x84\xD8\xA7\xD9\x85");
        const float aw = ar.width();
        ar.set_options(o);
        CHECK(near(ar.width(), aw));
    }
    {   // Emoji
        Layout l = make("a\xF0\x9F\x91\xA8\xE2\x80\x8D\xF0\x9F\x91\xA9\xE2\x80\x8D\xF0\x9F\x91\xA7" "b\xE2\x9D\xA4\xEF\xB8\x8F 1\xEF\xB8\x8F\xE2\x83\xA3"); // a family, a red heart, a keycap
        CHECK(l.missing() == 0 && l.glyphs().size() == 6 && l.glyphs()[1].font == colr && l.glyphs()[5].font == colr && l.lines()[0].cells.size() == 6);
        for (const FontRef& f : {colr, cbdt})
        {
            hb_codepoint_t g = 0;
            hb_font_get_nominal_glyph(f->font, 0x1F600, &g);
            for (const float size : {40.0f, 160.0f})
            {
                ColorPicture p;
                CHECK(color_picture(*f, g, size, p));
                std::printf("emoji %s at %g: %d x %d, left %d, top %d\n", f == colr ? "COLR" : "PNG", size, p.width, p.height, p.left, p.top);
                CHECK(p.width > size * 0.8f && p.width < size * 2 && p.height > size * 0.79f);
                CHECK(p.top < 0 && p.top + p.height > 0 && static_cast<float>(p.top + p.height) * p.texel < 0.5f);
                // The face is yellow; a smile is in the lower half, so the upper half is brighter at the mouth's column
                const std::size_t mid = (static_cast<std::size_t>(p.height) / 8 * static_cast<std::size_t>(p.width) + static_cast<std::size_t>(p.width) / 2) * 4;
                CHECK(p.texels[mid + 3] > 200 && p.texels[mid] > 200 && p.texels[mid + 2] < 140);
                if (std::getenv("PICTURES") != nullptr)
                {
                    std::ofstream o(std::string(std::getenv("PICTURES")) + (f == colr ? "/colr" : "/cbdt") + std::to_string(static_cast<int>(size)) + ".ppm", std::ios::binary);
                    o << "P6 " << p.width << " " << p.height << " 255\n";
                    for (std::size_t i = 0; i < p.texels.size(); i += 4) o.write(reinterpret_cast<const char*>(&p.texels[i]), 3);
                }
            }
        }
        Layout half(sans, 20, from_utf8("\xED\xA0\xBD\xED\xB8\x80")); // GameMaker's HTML5 halves
        CHECK(half.text().size() == 1 && half.text()[0] == 0x1F600);
    }
    {   // Fonts
        CHECK(!open_font("hello", 5, 0, e) && !e.empty());
        FontRef bold = vary_font(*sans, "wght=900", e), thin = vary_font(*sans, "wght=100, wdth=62.5", e);
        CHECK(bold && thin && !vary_font(*sans, "abcd=1", e) && !vary_font(*sans, "wght", e));
        CHECK(Layout(bold, 32, U"Hello").width() > Layout(sans, 32, U"Hello").width() && Layout(thin, 32, U"Hello").width() < Layout(sans, 32, U"Hello").width());
        CHECK(Layout(style_font(*sans, 0.03f, 0.2f), 32, U"Hello").width() > Layout(sans, 32, U"Hello").width());
        Layout urdu(nast, 32, from_utf8("\xD8\xA7\xD8\xB1\xD8\xAF\xD9\x88"));
        CHECK(urdu.missing() == 0 && urdu.lines()[0].rtl);
    }
    // Anything goes: random texts of all scripts, options and spans
    glyphs().atlas.configure(1024, 4);
    const char32_t pool[] = {'a', 'b', 'f', 'i', ' ', ' ', ' ', '.', '-', '(', ')', '1', '2', '\t', '\n', '\r', 0x2028, 0x0B, 0x1C, 0, 0x300, 0x301, 0xE9, 0x5D0, 0x5D1, 0x5E9, 0x5B8, 0x627, 0x644, 0x628, 0x633, 0x64E, 0x651, 0x6F1, 0x661,
        0x915, 0x94D, 0x937, 0x93F, 0x930, 0xE2A, 0xE27, 0xE31, 0xE35, 0xE33, 0x1780, 0x17D2, 0x1781, 0x17C1, 0x1000, 0x1039, 0x1031, 0x65E5, 0x672C, 0x3042, 0x3002, 0x1F468, 0x200D, 0x1F469, 0xFE0F, 0xFE0E, 0x1F1EA, 0x1F1F8, 0x1F3FD, 0x2764,
        0x200F, 0x200E, 0x202B, 0x202C, 0x2067, 0x2069, 0xAD, 0x200B, 0xA0, 0xFFFD, 0x10FFFF, 0x1100, 0x1161, 0x11A8, 0xAC00};
    const int rounds = std::getenv("ROUNDS") != nullptr ? std::atoi(std::getenv("ROUNDS")) : 1500;
    std::mt19937 dice(7);
    const auto roll = [&](std::uint32_t n) { return static_cast<std::uint32_t>(dice() % n); };
    int wrong = 0;
    for (int i = 0; i < rounds && wrong < 8; ++i)
    {
        Text t;
        const std::uint32_t n = roll(40), from = roll(std::size(pool)), many = 1 + roll(std::size(pool));
        for (std::uint32_t k = 0; k < n; ++k) t.push_back(roll(4) == 0 ? pool[roll(std::size(pool))] : pool[(from + roll(many)) % std::size(pool)]);
        Layout l(sans, 8 + static_cast<float>(roll(40)), t);
        Options o;
        if (roll(3) != 0) o.width = static_cast<float>(1 + roll(400));
        o.align = static_cast<int>(roll(6)); o.direction = static_cast<int>(roll(3)); o.wrap = static_cast<int>(roll(3));
        if (roll(4) == 0) o.line_height = 30;
        if (roll(4) == 0) o.letter_spacing = 3;
        if (roll(4) == 0) o.word_spacing = 5;
        if (roll(5) == 0) o.max_lines = static_cast<int>(1 + roll(3));
        l.set_options(o);
        for (std::uint32_t k = roll(4); k > 0; --k) { const std::uint32_t a = roll(40); l.add_span({a, a + 1 + roll(10), static_cast<int>(1 + roll(15)), static_cast<float>(1 + roll(20)), nullptr, {}}); }
        std::string why;
        bool full = false;
        l.mesh(0.5f + static_cast<float>(roll(6)), full);
        if (full) why = "no room in the atlas"; else if (sound(l, why)) continue;
        ++wrong;
        std::printf("round %d: %s\n  width %g align %d direction %d wrap %d max %d spacing %g:", i, why.c_str(), o.width, o.align, o.direction, o.wrap, o.max_lines, o.letter_spacing);
        for (const char32_t c : t) std::printf(" %04X", static_cast<unsigned>(c));
        std::printf("\n");
    }
    CHECK(wrong == 0);
    {
        const auto t0 = std::chrono::steady_clock::now();
        std::size_t n = 0;
        for (int i = 0; i < 200; ++i) { Layout l = make("The quick brown fox jumps over the lazy dog. The quick brown fox jumps over the lazy dog.", 400); n += l.glyphs().size(); }
        std::printf("a layout of 89 letters: %.3f ms (with sanitizers)\n", std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - t0).count() / 200);
        CHECK(n == 200 * 89);
    }
    std::printf("layouts: %d passed, %d failed\n", good, bad);
    return bad != 0;
}
