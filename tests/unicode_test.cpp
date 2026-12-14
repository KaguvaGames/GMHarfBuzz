// Unicode's own test files through breaks() and Bidi: unicode_test <BidiCharacterTest.txt> <GraphemeBreakTest.txt> <WordBreakTest.txt> <LineBreakTest.txt>
#include "hb_core.h"

#include <cstdio>
#include <fstream>
#include <sstream>

using namespace gmhb;
static int failed = 0;

static void bidi(const char* path)
{
    std::ifstream in(path);
    int n = 0, bad = 0;
    for (std::string row; std::getline(in, row);)
    {
        if (row.empty() || row[0] == '#' || row[0] == '\r') continue;
        std::stringstream f(row);
        std::string points, direction, base, levels, order, s;
        std::getline(f, points, ';'); std::getline(f, direction, ';'); std::getline(f, base, ';'); std::getline(f, levels, ';'); std::getline(f, order, ';');
        Text t;
        for (std::stringstream p(points); p >> s;) t.push_back(static_cast<char32_t>(std::stoul(s, nullptr, 16)));
        // Our paragraphs end before a line end; U+001C to U+001E inside are left out
        bool inside = false;
        for (std::size_t i = 0; i < t.size(); ++i) if (is_paragraph_end(t[i]) || (t[i] >= 0x1C && t[i] <= 0x1E)) inside = true;
        if (inside) continue;
        ++n;
        Bidi b(t.data(), t.size(), direction == "0" ? 1 : direction == "1" ? 2 : 0);
        bool good = b.rtl() == (std::stoi(base) % 2 != 0);
        // The order on the screen, without the characters that rule X9 removes
        std::vector<std::string> want;
        for (std::stringstream l(levels); l >> s;) want.push_back(s);
        std::string got;
        for (const Bidi::Run& r : b.line(0, t.size()))
            for (std::size_t k = 0; k < r.length; ++k)
            {
                const std::size_t i = (r.level & 1) != 0 ? r.first + r.length - 1 - k : r.first + k;
                if (want[i] == "x") continue;
                if (std::to_string(static_cast<int>(r.level)) != want[i]) good = false;
                got += (got.empty() ? "" : " ") + std::to_string(i);
            }
        while (!order.empty() && (order.back() == '\r' || order.back() == ' ')) order.pop_back();
        if (got != order) good = false;
        if (!good && ++bad <= 5) std::printf("bidi: %s\n  got %s\n", row.c_str(), got.c_str());
    }
    std::printf("%-22s %6d cases, %d wrong\n", "bidi", n, bad);
    failed += bad + (n == 0);
}

static void cuts(const char* path, Break kind, const char* name)
{
    std::ifstream in(path);
    int n = 0, bad = 0;
    for (std::string row; std::getline(in, row);)
    {
        const std::string data = row.substr(0, row.find('#'));
        if (data.find("\xC3") == std::string::npos) continue;
        Text t;
        std::vector<int> want;
        std::stringstream f(data);
        for (std::string s; f >> s;)
        {
            if (s == "\xC3\x97") want.push_back(0);       // multiplication sign: no break
            else if (s == "\xC3\xB7") want.push_back(1);  // division sign: a break
            else t.push_back(static_cast<char32_t>(std::stoul(s, nullptr, 16)));
        }
        ++n;
        const std::vector<std::uint8_t> got = breaks(t.data(), t.size(), kind, "");
        bool good = true;
        for (std::size_t i = 0; i + 1 < t.size(); ++i) if ((got[i] != 0) != (want[i + 1] != 0)) good = false;
        if (!good && ++bad <= 5) std::printf("%s: %s\n", name, row.c_str());
    }
    std::printf("%-22s %6d cases, %d wrong\n", name, n, bad);
    failed += bad + (n == 0);
}

int main(int argc, char** argv)
{
    if (argc < 5) return 2;
    bidi(argv[1]);
    cuts(argv[2], Break::Letter, "letters (graphemes)");
    cuts(argv[3], Break::Word, "words");
    cuts(argv[4], Break::Line, "lines");
    return failed != 0;
}
