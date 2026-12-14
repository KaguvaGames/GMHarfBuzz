#include "hb_core.h"

#include <SheenBidi/SheenBidi.h>
extern "C" {
#include "unibreakdef.h"
#include "emojidef.h"
#include "graphemebreak.h"
#include "linebreak.h"
#include "wordbreak.h"
}

#include <algorithm>
#include <cstring>

namespace gmhb
{
Text from_utf8(std::string_view s)
{
    Text out;
    out.reserve(s.size());
    const auto at = [&](std::size_t i) { return i < s.size() ? static_cast<unsigned char>(s[i]) : 0u; };
    const auto low = [&](std::size_t i) { return static_cast<char32_t>(at(i) & 0x3F); };
    const auto tail = [&](std::size_t i) { return (at(i) & 0xC0) == 0x80; };
    for (std::size_t i = 0; i < s.size();)
    {
        const unsigned c = at(i);
        char32_t u = 0xFFFD;
        std::size_t n = 1;
        if (c < 0x80) u = c;
        else if (c >= 0xC2 && c < 0xE0 && tail(i + 1)) { u = (c & 0x1Fu) << 6 | low(i + 1); n = 2; }
        else if (c >= 0xE0 && c < 0xF0 && tail(i + 1) && tail(i + 2))
        {
            u = (c & 0x0Fu) << 12 | low(i + 1) << 6 | low(i + 2);
            n = 3;
            if (u >= 0xD800 && u < 0xDC00 && at(i + 3) == 0xED && at(i + 4) >= 0xB0 && tail(i + 4) && tail(i + 5))
            {
                // Two halves with three bytes each: how GameMaker writes an emoji on HTML5
                u = 0x10000 + ((u - 0xD800) << 10) + ((low(i + 4) & 0x0F) << 6 | low(i + 5));
                n = 6;
            }
            else if (u < 0x800 || (u >= 0xD800 && u < 0xE000)) u = 0xFFFD;
        }
        else if (c >= 0xF0 && c < 0xF5 && tail(i + 1) && tail(i + 2) && tail(i + 3))
        {
            u = (c & 0x07u) << 18 | low(i + 1) << 12 | low(i + 2) << 6 | low(i + 3);
            n = 4;
            if (u < 0x10000 || u > 0x10FFFF) u = 0xFFFD;
        }
        out.push_back(u);
        i += n;
    }
    return out;
}

std::string to_utf8(const Text& t)
{
    std::string out;
    const auto put = [&](char32_t b) { out += static_cast<char>(b); };
    for (const char32_t c : t)
    {
        if (c < 0x80) { put(c); continue; }
        if (c < 0x800) put(0xC0 | c >> 6);
        else
        {
            if (c < 0x10000) put(0xE0 | c >> 12);
            else { put(0xF0 | c >> 18); put(0x80 | (c >> 12 & 0x3F)); }
            put(0x80 | (c >> 6 & 0x3F));
        }
        put(0x80 | (c & 0x3F));
    }
    return out;
}

bool is_paragraph_end(char32_t c) { return c == '\n' || c == '\r' || c == 0x85 || c == 0x2029; }

bool is_space(char32_t c)
{
    return c == ' ' || (c >= 0x09 && c <= 0x0D) || is_paragraph_end(c) || c == 0x2028 || c == 0x1680 || (c >= 0x2000 && c <= 0x200B && c != 0x2007) || c == 0x205F || c == 0x3000;
}

bool is_pictograph(char32_t c) { return ub_is_extended_pictographic(c); }

// Emoji_Presentation of emoji-data.txt. Above U+1F000 nearly all pictographs have it
bool emoji_by_default(char32_t c)
{
    static constexpr char32_t some[][2] = {
        {0x231A, 0x231B}, {0x23E9, 0x23EC}, {0x23F0, 0x23F0}, {0x23F3, 0x23F3}, {0x25FD, 0x25FE}, {0x2614, 0x2615}, {0x2648, 0x2653}, {0x267F, 0x267F},
        {0x2693, 0x2693}, {0x26A1, 0x26A1}, {0x26AA, 0x26AB}, {0x26BD, 0x26BE}, {0x26C4, 0x26C5}, {0x26CE, 0x26CE}, {0x26D4, 0x26D4}, {0x26EA, 0x26EA},
        {0x26F2, 0x26F3}, {0x26F5, 0x26F5}, {0x26FA, 0x26FA}, {0x26FD, 0x26FD}, {0x2705, 0x2705}, {0x270A, 0x270B}, {0x2728, 0x2728}, {0x274C, 0x274C},
        {0x274E, 0x274E}, {0x2753, 0x2755}, {0x2757, 0x2757}, {0x2795, 0x2797}, {0x27B0, 0x27B0}, {0x27BF, 0x27BF}, {0x2B1B, 0x2B1C}, {0x2B50, 0x2B50},
        {0x2B55, 0x2B55}};
    if (c >= 0x1F000)
        return (c >= 0x1F1E6 && c <= 0x1F1FF) || (c >= 0x1F3FB && c <= 0x1F3FF) || (is_pictograph(c) && !(c >= 0x1F321 && c <= 0x1F32C));
    for (const auto& r : some) if (c >= r[0] && c <= r[1]) return true;
    return false;
}

bool starts_right_to_left(const Text& t)
{
    for (const char32_t c : t)
    {
        const SBBidiType b = SBCodepointGetBidiType(c);
        if (b == SBBidiTypeL) return false;
        if (b == SBBidiTypeR || b == SBBidiTypeAL) return true;
    }
    return false;
}

std::vector<ScriptRun> script_runs(const char32_t* text, std::size_t length)
{
    std::vector<ScriptRun> out;
    if (length == 0) return out;
    static SBScriptLocatorRef locator = SBScriptLocatorCreate();
    const SBCodepointSequence all{SBStringEncodingUTF32, text, length};
    SBScriptLocatorLoadCodepoints(locator, &all);
    const SBScriptAgent* a = SBScriptLocatorGetAgent(locator);
    while (SBScriptLocatorMoveNext(locator)) out.push_back({a->offset, a->length, hb_script_from_iso15924_tag(SBScriptGetUnicodeTag(a->script))});
    return out;
}

// --- Right to left ----------------------------------------------------------------------------------------------------
Bidi::Bidi(const char32_t* text, std::size_t length, int direction)
{
    base_ = direction == 2 ? 1 : 0;
    if (length == 0) return;
    plain_.assign(length, base_);
    levels_ = plain_.data();
    const SBCodepointSequence all{SBStringEncodingUTF32, text, length};
    const SBAlgorithmRef a = SBAlgorithmCreate(&all);
    if (a == nullptr) return;
    algorithm_ = a;
    const SBParagraphRef p = SBAlgorithmCreateParagraph(a, 0, length, direction == 0 ? SBLevelDefaultLTR : direction == 2 ? 1 : 0);
    if (p == nullptr) return;
    paragraph_ = p;
    base_ = SBParagraphGetBaseLevel(p);
    if (SBParagraphGetLength(p) < length)
    {
        // A control character that ends paragraphs for Unicode, but not for us (U+001C to U+001E)
        SBParagraphRelease(p);
        paragraph_ = nullptr;
        plain_.assign(length, base_);
        levels_ = plain_.data();
    }
    else levels_ = SBParagraphGetLevelsPtr(p);
}

Bidi::~Bidi()
{
    if (paragraph_ != nullptr) SBParagraphRelease(static_cast<SBParagraphRef>(const_cast<void*>(paragraph_)));
    if (algorithm_ != nullptr) SBAlgorithmRelease(static_cast<SBAlgorithmRef>(const_cast<void*>(algorithm_)));
}

std::vector<Bidi::Run> Bidi::line(std::size_t first, std::size_t length) const
{
    std::vector<Run> out;
    if (length == 0) return out;
    if (paragraph_ == nullptr) return {{first, length, base_}};
    const SBLineRef l = SBParagraphCreateLine(static_cast<SBParagraphRef>(const_cast<void*>(paragraph_)), first, length);
    if (l == nullptr) return out;
    const SBRun* r = SBLineGetRunsPtr(l);
    for (SBUInteger i = 0; i < SBLineGetRunCount(l); ++i) out.push_back({r[i].offset, r[i].length, r[i].level});
    SBLineRelease(l);
    return out;
}

// --- Words of languages without spaces ----------------------------------------------------------------------------------
// A .hbwords file (tools/make_words.py), little-endian: "HBW1", the first and the last character of the script, the number of edges, the
// edges. An edge: character minus the first one (10 bits), last of its node (1), ends a word (1), where its node's children start (20)
namespace
{
struct Words { char32_t low, high; std::vector<std::uint32_t> edges; };
std::vector<Words> all_words;

const Words* words_for(char32_t c)
{
    for (const Words& w : all_words) if (c >= w.low && c <= w.high) return &w;
    return nullptr;
}

constexpr std::uint32_t UNKNOWN = 1000, NEVER = 0xFFFFFFFF;
struct Way { std::uint32_t cost = NEVER; std::uint32_t from = 0; bool word = false; };

// The way through the run with the fewest unknown letters, then the fewest words. letters[i]: a letter ends after i
void split_words(const Words& w, const char32_t* text, std::size_t length, const std::uint8_t* letters, std::uint8_t* out)
{
    std::vector<Way> way(length + 1);
    way[0].cost = 0;
    const auto offer = [&](std::size_t to, std::size_t from, std::uint32_t cost, bool word)
    {
        if (cost < way[to].cost) way[to] = {cost, static_cast<std::uint32_t>(from), word}; // the first one stays: its last word is the longest
    };
    for (std::size_t i = 0; i < length; ++i)
    {
        const std::uint32_t cost = way[i].cost;
        if (cost == NEVER) continue;
        std::uint32_t node = 0;
        for (std::size_t j = i; j < length; ++j)
        {
            const std::uint32_t c = text[j] - w.low;
            std::size_t e = node;
            while (e < w.edges.size() && (w.edges[e] & 0x3FF) != c && (w.edges[e] & 0x400) == 0) ++e;
            if (e >= w.edges.size() || (w.edges[e] & 0x3FF) != c) break;
            if ((w.edges[e] & 0x800) != 0 && letters[j] != 0) offer(j + 1, i, cost + 1, true);
            node = w.edges[e] >> 12;
            if (node == 0) break;
        }
        std::size_t next = i + 1;
        while (next < length && letters[next - 1] == 0) ++next;
        offer(next, i, cost + UNKNOWN, false);
    }
    for (std::size_t i = length; i > 0; i = way[i].from)
    {
        const std::size_t before = way[i].from;
        // Unknown letters next to each other stay one word
        if (before > 0 && (way[i].word || way[before].word)) out[before - 1] = 1;
    }
}

// Signs of these scripts that never begin a line: repetition, abbreviation, full stops
bool never_first(char32_t c)
{
    return c == 0x0E2F || c == 0x0E46 || c == 0x0EAF || c == 0x0EC6 || c == 0x104A || c == 0x104B || (c >= 0x17D4 && c <= 0x17D7) || c == 0x17DA;
}
}

bool add_words(const std::uint8_t* bytes, std::size_t size, std::string& error)
{
    const auto number = [&](std::size_t i) { std::uint32_t v = 0; std::memcpy(&v, bytes + i, 4); return v; };
    if (size < 20 || std::memcmp(bytes, "HBW1", 4) != 0) { error = "this is not a .hbwords file"; return false; }
    Words w;
    w.low = number(4);
    w.high = number(8);
    const std::size_t n = number(12);
    if (w.high < w.low || w.high - w.low > 0x3FF || n == 0 || n > (size - 16) / 4) { error = "the .hbwords file is damaged"; return false; }
    w.edges.resize(n);
    std::memcpy(w.edges.data(), bytes + 16, n * 4);
    all_words.erase(std::remove_if(all_words.begin(), all_words.end(), [&](const Words& o) { return o.low == w.low; }), all_words.end());
    all_words.push_back(std::move(w));
    return true;
}

void clear_words() { all_words.clear(); }

std::vector<std::uint8_t> breaks(const char32_t* text, std::size_t length, Break kind, const std::string& language)
{
    std::vector<std::uint8_t> out(length, 0);
    if (length == 0) return out;
    const utf32_t* t = reinterpret_cast<const utf32_t*>(text);
    const char* lang = language.c_str();
    std::vector<char> raw(length);
    const char32_t end = text[length - 1];
    if (kind == Break::Letter)
    {
        set_graphemebreaks_utf32(t, length, lang, raw.data());
        for (std::size_t i = 0; i < length; ++i) out[i] = raw[i] == GRAPHEMEBREAK_BREAK;
        out[length - 1] = 1;
        return out;
    }
    if (kind == Break::Word)
    {
        set_wordbreaks_utf32(t, length, lang, raw.data());
        for (std::size_t i = 0; i < length; ++i) out[i] = raw[i] == WORDBREAK_BREAK;
        out[length - 1] = 1;
    }
    else
    {
        // Strict, as Unicode's own rules: no small kana at the start of a line
        set_linebreaks_utf32(t, length, (language + "-strict").c_str(), raw.data());
        for (std::size_t i = 0; i < length; ++i) out[i] = raw[i] == LINEBREAK_MUSTBREAK ? 2 : raw[i] == LINEBREAK_ALLOWBREAK ? 1 : 0;
        // libunibreak doesn't judge the end of the text
        out[length - 1] = is_paragraph_end(end) || end == 0x0B || end == 0x0C || end == 0x2028 ? 2 : 1;
    }
    if (all_words.empty()) return out;
    std::vector<std::uint8_t> letters;
    for (std::size_t i = 0; i < length;)
    {
        const Words* w = words_for(text[i]);
        std::size_t stop = i + 1;
        while (stop < length && words_for(text[stop]) == w) ++stop;
        if (w != nullptr && stop - i > 1)
        {
            if (letters.empty()) letters = breaks(text, length, Break::Letter, language);
            std::vector<std::uint8_t> cuts(stop - i, 0);
            split_words(*w, text + i, stop - i, letters.data() + i, cuts.data());
            for (std::size_t k = i; k + 1 < stop; ++k)
            {
                if (cuts[k - i] != 0 && !never_first(text[k + 1])) out[k] = 1;
                else if (kind == Break::Word) out[k] = 0;
            }
        }
        i = stop;
    }
    return out;
}
}
