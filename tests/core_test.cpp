// Distance fields and texture pages, without HarfBuzz: tests/run.sh
#include "hb_atlas.h"
#include "hb_sdf.h"

#include <chrono>
#include <cmath>
#include <cstdio>
#include <set>
#include <tuple>

using namespace gmhb;
static int good = 0, bad = 0;
#define CHECK(x) do { if (x) ++good; else { ++bad; std::printf("FAILED %s:%d %s\n", __FILE__, __LINE__, #x); } } while (0)

static void box(Outline& o, float x0, float y0, float x1, float y1, bool hole = false)
{
    o.move({x0, y0});
    if (hole) { o.line({x0, y1}); o.line({x1, y1}); o.line({x1, y0}); }
    else { o.line({x1, y0}); o.line({x1, y1}); o.line({x0, y1}); }
    o.close();
}
static double at(const Field& f, int x, int y, int range) { return (f.texels[static_cast<std::size_t>((y - f.top) * f.width + x - f.left)] - 128) / 127.0 * range; }
static bool near(double a, double b) { return std::fabs(a - b) < 0.08; }

static void fields()
{
    Outline o;
    box(o, 0, 0, 20, 20);
    Field f = make_field(o, 8);
    CHECK(f.left == -8 && f.top == -8 && f.width == 36 && f.height == 36);
    CHECK(near(at(f, 2, 10, 8), 2.5));
    CHECK(near(at(f, -3, 10, 8), -2.5));
    CHECK(near(at(f, -3, -4, 8), -std::hypot(2.5, 3.5)));
    CHECK(at(f, 10, 10, 8) > 7.9);

    // Two boxes that overlap are one shape: no line where they cross
    Outline two;
    box(two, 0, 0, 20, 20); box(two, 15, 5, 40, 15);
    f = make_field(two, 8);
    CHECK(near(at(f, 15, 10, 8), std::hypot(4.5, 4.5)));
    CHECK(near(at(f, 19, 10, 8), 4.5));
    // the first box seen from inside, next to the crossing
    Outline inner;
    box(inner, 0, 0, 30, 30); box(inner, 10, 10, 20, 20);
    f = make_field(inner, 8);
    CHECK(at(f, 15, 15, 8) > 7.9); CHECK(at(f, 10, 15, 8) > 7.9);
    // and with the other direction it is a hole
    Outline ring;
    box(ring, 0, 0, 30, 30); box(ring, 10, 10, 20, 20, true);
    f = make_field(ring, 8);
    CHECK(near(at(f, 15, 15, 8), -4.5)); CHECK(near(at(f, 5, 15, 8), 4.5));

    // A circle of four cubics: every distance is known
    Outline c;
    const float r = 20, k = r * 0.5522848f;
    c.move({r, 0}); c.cubic({r, k}, {k, r}, {0, r}); c.cubic({-k, r}, {-r, k}, {-r, 0}); c.cubic({-r, -k}, {-k, -r}, {0, -r}); c.cubic({k, -r}, {r, -k}, {r, 0}); c.close();
    f = make_field(c, 8);
    double worst = 0;
    for (int y = f.top; y < f.top + f.height; ++y) for (int x = f.left; x < f.left + f.width; ++x)
    {
        const double d = std::min(8.0, std::max(-8.0, r - std::hypot(x + 0.5, y + 0.5)));
        worst = std::max(worst, std::fabs(at(f, x, y, 8) - d));
    }
    std::printf("circle: largest error %.3f texels\n", worst);
    CHECK(worst < 0.08);

    Outline none;
    CHECK(make_field(none, 8).texels.empty());
    none.move({1, 1}); none.line({5, 5}); none.close();
    CHECK(make_field(none, 8).texels.empty());

    const auto t = std::chrono::steady_clock::now();
    for (int i = 0; i < 200; ++i) make_field(c, 8);
    std::printf("field of 56 x 56: %.3f ms\n", std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - t).count() / 200);
}

static void pages()
{
    Atlas a;
    a.configure(256, 2);
    std::vector<std::uint8_t> texels(64 * 64 * 4, 200);
    std::vector<Place> all;
    std::uint32_t seed = 1;
    // No two pictures may share a texel, gap included
    std::set<std::tuple<int, int, int, int>> taken;
    bool overlap = false, outside = false;
    for (int i = 0; i < 400 && a.evictions() == 0; ++i)
    {
        seed = seed * 1664525u + 1013904223u;
        const int w = 8 + static_cast<int>(seed >> 8) % 40, h = 8 + static_cast<int>(seed >> 20) % 40;
        const bool color = i % 10 == 9;
        const Place p = a.add(texels.data(), w, h, color, 0);
        if (p.page < 0) break; // protect 0: nothing may go
        outside |= p.x + w > 256 || p.y + h > 256;
        for (int l = color ? 0 : p.layer; l < (color ? 4 : p.layer + 1); ++l)
            for (int y = p.y; y <= p.y + h; ++y) for (int x = p.x; x <= p.x + w; ++x)
                if (x < 256 && y < 256 && !taken.insert({p.page, l, x, y}).second && x < p.x + w && y < p.y + h) overlap = true;
        all.push_back(p);
    }
    CHECK(!overlap); CHECK(!outside); CHECK(a.pages() == 2);
    std::printf("pages: %d pictures, %.0f%% used\n", static_cast<int>(all.size()), a.used() * 100);
    CHECK(a.used() > 0.3);

    // Full: the page used least recently goes, the one that is in use stays
    Atlas b;
    b.configure(64, 2);
    const Place first = b.add(texels.data(), 60, 60, true, 0), second = b.add(texels.data(), 60, 60, true, 0);
    CHECK(first.page == 0 && second.page == 1);
    b.tick(); b.use(0);
    const std::uint32_t g0 = b.generation(0), g1 = b.generation(1);
    const Place third = b.add(texels.data(), 60, 60, true, b.now());
    CHECK(third.page == 1 && b.generation(0) == g0 && b.generation(1) != g1 && b.evictions() == 1);
    CHECK(b.add(texels.data(), 60, 60, true, b.now()).page == -1);
    // The graphics card still has the old pictures, also in the gaps: the emptied page goes there as a whole
    Part whole{};
    bool sent = false;
    while (b.next_change(whole)) sent |= whole.page == 1 && whole.width == 64 && whole.height == 64;
    CHECK(sent);
    CHECK(b.add(texels.data(), 64, 10, true, b.now() + 1).page == -1);

    // A distance field only touches its own channel
    Atlas c;
    c.configure(256, 1);
    Part part{};
    while (c.next_change(part)) {}
    const Place p = c.add(texels.data(), 4, 4, false, 0);
    CHECK(c.next_change(part) && part.x == p.x && part.y == p.y && part.width == 4 && part.height == 4);
    std::vector<std::uint8_t> out(64);
    c.read(part, out.data());
    CHECK(out[0] == 200 && out[1] == 0 && out[3] == 0);
    CHECK(!c.next_change(part));
    c.lost(0);
    CHECK(c.next_change(part) && part.width == 256 && part.height == 256);
    const std::uint32_t before = c.generation(0);
    c.configure(512, 1);
    CHECK(c.pages() == 0);
    c.add(texels.data(), 4, 4, false, 0);
    CHECK(c.generation(0) != before);
}

int main()
{
    fields();
    pages();
    std::printf("%d passed, %d failed\n", good, bad);
    return bad != 0;
}
