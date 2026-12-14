// What layouts cost in C++ alone, without the sanitizers: bash tests/speed.sh <fonts>
#include "hb_core.h"
#include <chrono>
#include <cstdio>
#include <fstream>
#include <iterator>
using namespace gmhb;

template<class F> void time(const char* what, int rounds, F f)
{
    double best = 1e9;
    for (int k = 0; k < 5; ++k)
    {
        const auto t0 = std::chrono::steady_clock::now();
        for (int i = 0; i < rounds; ++i) f(i);
        best = std::min(best, std::chrono::duration<double, std::micro>(std::chrono::steady_clock::now() - t0).count() / rounds);
    }
    std::printf("%-48s %9.2f us\n", what, best);
}

int main(int, char** argv)
{
    std::string error;
    const auto font = [&](const char* name)
    {
        std::ifstream in(std::string(argv[1]) + "/" + name, std::ios::binary);
        const std::string bytes((std::istreambuf_iterator<char>(in)), {});
        return open_font(bytes.data(), bytes.size(), 0, error);
    };
    const FontRef latin = font("NotoSans.ttf"), arabic = font("NotoNaskhArabic.ttf");
    if (!latin || !arabic) { std::puts(error.c_str()); return 1; }
    latin->fallbacks.push_back({arabic, {HB_SCRIPT_ARABIC}});
    const std::string fox = "The quick brown fox jumps over the lazy dog", arab = "يولد جميع الناس أحرارًا متساوين في الكرامة والحقوق";
    std::string longer;
    for (int i = 0; i < 45; ++i) longer += fox + " ";
    Layout l(latin, 20, {});
    float sum = 0;
    time("43 letters", 2000, [&](int i) { l.set_text(from_utf8(fox + std::to_string(i))); sum += l.width(); });
    time("an Arabic sentence", 2000, [&](int i) { l.set_text(from_utf8(arab + std::to_string(i))); sum += l.width(); });
    time("2,000 letters", 50, [&](int i) { l.set_text(from_utf8(longer + std::to_string(i))); sum += l.width(); });
    Options o; o.width = 900; l.set_options(o);
    time("2,000 letters in lines", 50, [&](int i) { l.set_text(from_utf8(longer + std::to_string(i))); sum += l.width(); });
    bool full = false;
    time("2,000 letters in lines and their triangles", 50, [&](int i) { l.set_text(from_utf8(longer + std::to_string(i))); sum += static_cast<float>(l.mesh(1, full)); });
    time("Score 123 and its triangles", 2000, [&](int i) { Layout s(latin, 20, from_utf8("Score " + std::to_string(i))); sum += static_cast<float>(s.mesh(1, full)); });
    const hb_buffer_t* none = nullptr; (void)none;
    const Text t = from_utf8(fox);
    const hb_language_t en = hb_language_from_string("en", -1);
    time("HarfBuzz alone, 43 letters", 2000, [&](int) { sum += shape(*latin, t.data(), t.size(), 0, t.size(), HB_DIRECTION_LTR, HB_SCRIPT_LATIN, en, {}).front().ax; });
    return sum == 0.5f;
}
