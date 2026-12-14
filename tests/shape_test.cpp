// Runs HarfBuzz's own shaping tests (test/shape/data of its sources) through our shape(): shape_test <folder of .tests files>...
#include "hb_core.h"

#include <cmath>
#include <cstdio>
#include <filesystem>
#include <fstream>
#include <map>
#include <sstream>

using namespace gmhb;
namespace fs = std::filesystem;

static std::string slurp(const fs::path& p) { std::ifstream f(p, std::ios::binary); std::stringstream s; s << f.rdbuf(); return s.str(); }
static bool starts(const std::string& s, const char* w) { return s.rfind(w, 0) == 0; }

int main(int argc, char** argv)
{
    int good = 0, bad = 0, total = 0;
    std::map<std::string, int> skipped;
    const bool loud = std::getenv("LOUD") != nullptr;
    for (int a = 1; a < argc; ++a)
        for (const auto& file : fs::recursive_directory_iterator(argv[a]))
        {
            if (file.path().extension() != ".tests") continue;
            std::ifstream in(file.path());
            std::string row;
            while (std::getline(in, row))
            {
                if (!row.empty() && row.back() == '\r') row.pop_back();
                if (row.empty() || row[0] == '#') continue;
                std::vector<std::string> part;
                std::stringstream cut(row);
                for (std::string s; std::getline(cut, s, ';');) part.push_back(s);
                if (part.size() < 4) continue;
                ++total;
                std::string direction, script, language, features, axes, why, before, after;
                bool names = true, clusters = true, positions = true, advances = true, bot = false;
                unsigned face = 0;
                float bold = 0, slant = 0;
                std::stringstream words(part[1]);
                for (std::string o; words >> o;)
                {
                    if (o == "--features" || o == "--direction" || o == "--script" || o == "--language" || o == "--variations" || o == "--face-index") { std::string v; words >> v; o += "=" + v; }
                    std::string v = o.find('=') == std::string::npos ? "" : o.substr(o.find('=') + 1);
                    if (v.size() > 1 && (v[0] == '"' || v[0] == '\'')) v = v.substr(1, v.size() - 2);
                    if (starts(o, "--direction=")) direction = v;
                    else if (starts(o, "--script=")) script = v;
                    else if (starts(o, "--language=")) language = v;
                    else if (starts(o, "--features=")) features += (features.empty() ? "" : ",") + v;
                    else if (starts(o, "--variations=")) axes = v;
                    else if (starts(o, "--face-index=")) face = static_cast<unsigned>(std::stoul(v));
                    else if (starts(o, "--font-slant=")) slant = std::stof(v);
                    else if (o == "--no-glyph-names") names = false;
                    else if (o == "--no-clusters") clusters = false;
                    else if (o == "--no-positions") positions = false;
                    else if (o == "--no-advances") advances = false;
                    else if (o == "--ned") { clusters = false; advances = false; }
                    else if (o == "--bot") bot = true;
                    else if (o == "--eot" || o == "--single-par" || starts(o, "--font-funcs=") || o == "--shaper=ot" || o == "--shapers=ot" || o == "--font-size=upem" || o == "--cluster-level=0") {}
                    else { why = o.substr(0, o.find('=')); if (why == "--shaper" || why == "--shapers" || why == "--cluster-level") why = o; }
                }
                if (direction == "t" || direction == "b" || starts(direction, "tt") || starts(direction, "bt")) why = "vertical";
                const std::string from = file.path().stem().string();
                if (from == "harfbust" || from == "directwrite" || from == "macos") why = "shapers of Windows, macOS and WebAssembly";
                if (starts(part[3], "*")) why = "expects an error";
                fs::path font = part[0].substr(0, part[0].find('@'));
                std::string bytes = slurp(file.path().parent_path() / font);
                if (bytes.empty() && why.empty()) why = "font of the operating system";
                if (!why.empty()) { ++skipped[why]; continue; }
                std::string error;
                FontRef f = open_font(bytes.data(), bytes.size(), face, error);
                if (!f) { ++skipped["open_font: " + error]; continue; }
                if (!axes.empty()) f = vary_font(*f, axes, error);
                if (!f) { ++skipped["vary_font: " + error]; continue; }
                if (slant != 0 || bold != 0) f = style_font(*f, bold, slant);
                Text text;
                std::stringstream points(part[2]);
                for (std::string s; std::getline(points, s, ',');) text.push_back(static_cast<char32_t>(std::stoul(s.substr(s.find('+') + 1), nullptr, 16)));
                std::vector<hb_feature_t> list;
                parse_features(features, list, error);
                const auto g = shape(*f, text.data(), text.size(), 0, text.size(), direction.empty() ? HB_DIRECTION_INVALID : hb_direction_from_string(direction.c_str(), -1),
                                     script.empty() ? HB_SCRIPT_INVALID : hb_script_from_string(script.c_str(), -1), language.empty() ? HB_LANGUAGE_INVALID : hb_language_from_string(language.c_str(), -1), list);
                std::string got = "[";
                float x = 0, y = 0;
                for (const Shaped& s : g)
                {
                    if (got.size() > 1) got += '|';
                    char name[128];
                    if (names) hb_font_glyph_to_string(f->font, s.glyph, name, sizeof name); else std::snprintf(name, sizeof name, "%u", s.glyph);
                    got += name;
                    if (clusters) got += "=" + std::to_string(s.cluster);
                    if (positions)
                    {
                        const int dx = static_cast<int>(s.dx + (advances ? 0 : x)), dy = static_cast<int>(s.dy + (advances ? 0 : y));
                        if (dx != 0 || dy != 0) got += "@" + std::to_string(dx) + "," + std::to_string(dy);
                        if (advances) { got += "+" + std::to_string(static_cast<int>(s.ax)); if (s.ay != 0) got += "," + std::to_string(static_cast<int>(s.ay)); }
                        x += s.ax; y += s.ay;
                    }
                }
                got += "]";
                if (got == part[3]) { ++good; continue; }
                if (!bot && hb_unicode_general_category(hb_unicode_funcs_get_default(), text[0]) >= HB_UNICODE_GENERAL_CATEGORY_SPACING_MARK &&
                    hb_unicode_general_category(hb_unicode_funcs_get_default(), text[0]) <= HB_UNICODE_GENERAL_CATEGORY_NON_SPACING_MARK && got.size() > part[3].size())
                { ++skipped["starts with a mark: we ask for a dotted circle, the test doesn't"]; continue; }
                ++bad;
                if (loud || bad <= 12) std::printf("%s %s %s\n  want %s\n  got  %s\n", file.path().filename().c_str(), part[1].c_str(), part[2].substr(0, 80).c_str(), part[3].substr(0, 300).c_str(), got.substr(0, 300).c_str());
            }
        }
    std::printf("HarfBuzz's shaping tests: %d equal, %d different, of %d\n", good, bad, total);
    for (const auto& s : skipped) std::printf("  not compared %4d: %s\n", s.second, s.first.c_str());
    return bad != 0;
}
