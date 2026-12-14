#include "hb_sdf.h"

#include <algorithm>
#include <cmath>
#include <cstddef>

namespace gmhb
{
namespace
{
constexpr float TOLERANCE = 0.03f;
constexpr int MAX_PIECES = 64; // of one curve

struct Segment { Point a, b; };

float cross(Point o, Point a, Point b) { return (a.x - o.x) * (b.y - o.y) - (a.y - o.y) * (b.x - o.x); }

int pieces(float bend) { return std::clamp(static_cast<int>(std::ceil(std::sqrt(bend / TOLERANCE))), 1, MAX_PIECES); }

// How often the outline goes around a point
int winding(const std::vector<Segment>& all, Point p)
{
    int n = 0;
    for (const Segment& s : all)
    {
        if (s.a.y <= p.y) { if (s.b.y > p.y && cross(s.a, s.b, p) > 0) ++n; }
        else if (s.b.y <= p.y && cross(s.a, s.b, p) < 0) --n;
    }
    return n;
}

// Segments cut where they cross each other. `chain` gets a number for each piece: pieces of one chain have the same
// neighbours on both sides, so asking once for each chain is enough
std::vector<Segment> split(const std::vector<Segment>& all, const std::vector<std::size_t>& ends, std::vector<int>& chain)
{
    std::vector<std::vector<float>> cuts(all.size());
    std::vector<std::size_t> order(all.size());
    for (std::size_t i = 0; i < order.size(); ++i) order[i] = i;
    const auto low = [&](std::size_t i) { return std::min(all[i].a.y, all[i].b.y); };
    const auto high = [&](std::size_t i) { return std::max(all[i].a.y, all[i].b.y); };
    std::sort(order.begin(), order.end(), [&](std::size_t a, std::size_t b) { return low(a) < low(b) || (low(a) == low(b) && a < b); });
    for (std::size_t i = 0; i < order.size(); ++i)
    {
        const Segment& s = all[order[i]];
        const float bottom = high(order[i]), left = std::min(s.a.x, s.b.x), right = std::max(s.a.x, s.b.x);
        for (std::size_t j = i + 1; j < order.size() && low(order[j]) <= bottom; ++j)
        {
            const Segment& t = all[order[j]];
            if (std::max(t.a.x, t.b.x) < left || std::min(t.a.x, t.b.x) > right) continue;
            const float a = cross(t.a, t.b, s.a), b = cross(t.a, t.b, s.b), c = cross(s.a, s.b, t.a), d = cross(s.a, s.b, t.b);
            // Neighbours share a point, where one of these is 0. Others that only touch need no cut either
            if (!((a > 0 && b < 0) || (a < 0 && b > 0)) || !((c > 0 && d < 0) || (c < 0 && d > 0))) continue;
            cuts[order[i]].push_back(a / (a - b));
            cuts[order[j]].push_back(c / (c - d));
        }
    }
    std::vector<Segment> out;
    out.reserve(all.size());
    chain.clear();
    int number = 0;
    std::size_t from = 0;
    for (const std::size_t end : ends)
    {
        for (; from < end; ++from)
        {
            const Segment& s = all[from];
            std::sort(cuts[from].begin(), cuts[from].end());
            Point at = s.a;
            for (const float t : cuts[from])
            {
                const Point p{s.a.x + (s.b.x - s.a.x) * t, s.a.y + (s.b.y - s.a.y) * t};
                out.push_back({at, p});
                chain.push_back(number++);
                at = p;
            }
            out.push_back({at, s.b});
            chain.push_back(number);
        }
        ++number;
    }
    return out;
}

// Only the pieces with inside on one side and outside on the other
std::vector<Segment> border(const std::vector<Segment>& all, const std::vector<std::size_t>& ends)
{
    std::vector<int> chain;
    const std::vector<Segment> parts = split(all, ends, chain);
    std::vector<Segment> out;
    out.reserve(parts.size());
    for (std::size_t i = 0; i < parts.size();)
    {
        std::size_t end = i, longest = i;
        float length = -1;
        for (; end < parts.size() && chain[end] == chain[i]; ++end)
        {
            const float dx = parts[end].b.x - parts[end].a.x, dy = parts[end].b.y - parts[end].a.y, l = dx * dx + dy * dy;
            if (l > length) { length = l; longest = end; }
        }
        if (length > 0)
        {
            const Segment& s = parts[longest];
            const float step = 0.01f / std::sqrt(length), nx = -(s.b.y - s.a.y) * step, ny = (s.b.x - s.a.x) * step;
            const Point m{(s.a.x + s.b.x) * 0.5f, (s.a.y + s.b.y) * 0.5f};
            if ((winding(all, {m.x + nx, m.y + ny}) != 0) != (winding(all, {m.x - nx, m.y - ny}) != 0))
                out.insert(out.end(), parts.begin() + static_cast<std::ptrdiff_t>(i), parts.begin() + static_cast<std::ptrdiff_t>(end));
        }
        i = end;
    }
    return out;
}
}

void Outline::add(Point p)
{
    const std::size_t start = ends_.empty() ? 0 : ends_.back();
    if (points_.size() > start && points_.back().x == p.x && points_.back().y == p.y) return;
    points_.push_back(p);
}

void Outline::move(Point p) { close(); add(p); now_ = p; }

void Outline::line(Point p) { add(p); now_ = p; }

void Outline::quadratic(Point c, Point p)
{
    const Point a = now_;
    const int n = pieces(std::hypot(a.x - 2 * c.x + p.x, a.y - 2 * c.y + p.y) * 0.25f);
    for (int i = 1; i < n; ++i)
    {
        const float t = static_cast<float>(i) / static_cast<float>(n), u = 1 - t;
        add({u * u * a.x + 2 * u * t * c.x + t * t * p.x, u * u * a.y + 2 * u * t * c.y + t * t * p.y});
    }
    line(p);
}

void Outline::cubic(Point c1, Point c2, Point p)
{
    const Point a = now_;
    const float bend = std::max(std::hypot(a.x - 2 * c1.x + c2.x, a.y - 2 * c1.y + c2.y), std::hypot(c1.x - 2 * c2.x + p.x, c1.y - 2 * c2.y + p.y));
    const int n = pieces(bend * 0.75f);
    for (int i = 1; i < n; ++i)
    {
        const float t = static_cast<float>(i) / static_cast<float>(n), u = 1 - t;
        const float k0 = u * u * u, k1 = 3 * u * u * t, k2 = 3 * u * t * t, k3 = t * t * t;
        add({k0 * a.x + k1 * c1.x + k2 * c2.x + k3 * p.x, k0 * a.y + k1 * c1.y + k2 * c2.y + k3 * p.y});
    }
    line(p);
}

void Outline::close()
{
    const std::size_t start = ends_.empty() ? 0 : ends_.back();
    // The last point is often the first one again
    while (points_.size() > start + 1 && points_.back().x == points_[start].x && points_.back().y == points_[start].y) points_.pop_back();
    if (points_.size() < start + 3) points_.resize(start); // no area
    else ends_.push_back(points_.size());
}

void Outline::bounds(Point& low, Point& high) const
{
    low = high = points_[0];
    for (const Point p : points_)
    {
        low = {std::min(low.x, p.x), std::min(low.y, p.y)};
        high = {std::max(high.x, p.x), std::max(high.y, p.y)};
    }
}

Field make_field(const Outline& outline, int range)
{
    Field f;
    if (outline.ends().empty()) return f;
    Point low, high;
    outline.bounds(low, high);
    f.left = static_cast<int>(std::floor(low.x)) - range;
    f.top = static_cast<int>(std::floor(low.y)) - range;
    f.width = static_cast<int>(std::ceil(high.x)) + range - f.left;
    f.height = static_cast<int>(std::ceil(high.y)) + range - f.top;

    std::vector<Segment> all;
    all.reserve(outline.points().size());
    std::size_t start = 0;
    const Point origin{static_cast<float>(f.left), static_cast<float>(f.top)};
    for (const std::size_t end : outline.ends())
    {
        for (std::size_t i = start; i < end; ++i)
        {
            const Point a = outline.points()[i], b = outline.points()[i + 1 < end ? i + 1 : start];
            all.push_back({{a.x - origin.x, a.y - origin.y}, {b.x - origin.x, b.y - origin.y}});
        }
        start = end;
    }

    const std::size_t w = static_cast<std::size_t>(f.width), h = static_cast<std::size_t>(f.height);
    const float reach = static_cast<float>(range);
    std::vector<float> far(w * h, reach * reach);
    for (const Segment& s : border(all, outline.ends()))
    {
        const float dx = s.b.x - s.a.x, dy = s.b.y - s.a.y, length = dx * dx + dy * dy;
        if (length == 0) continue;
        const int x0 = std::max(0, static_cast<int>(std::min(s.a.x, s.b.x) - reach)), x1 = std::min(f.width - 1, static_cast<int>(std::max(s.a.x, s.b.x) + reach));
        const int y0 = std::max(0, static_cast<int>(std::min(s.a.y, s.b.y) - reach)), y1 = std::min(f.height - 1, static_cast<int>(std::max(s.a.y, s.b.y) + reach));
        for (int y = y0; y <= y1; ++y)
        {
            float* row = far.data() + static_cast<std::size_t>(y) * w;
            const float py = static_cast<float>(y) + 0.5f - s.a.y;
            for (int x = x0; x <= x1; ++x)
            {
                const float px = static_cast<float>(x) + 0.5f - s.a.x;
                const float t = std::clamp((px * dx + py * dy) / length, 0.0f, 1.0f);
                const float ex = px - t * dx, ey = py - t * dy, d = ex * ex + ey * ey;
                if (d < row[x]) row[x] = d;
            }
        }
    }

    // Inside or outside: crossings from left to right in each row
    f.texels.resize(w * h);
    std::vector<std::vector<std::pair<float, int>>> rows(h);
    for (const Segment& s : all)
    {
        if (s.a.y == s.b.y) continue;
        const int turn = s.b.y > s.a.y ? 1 : -1;
        const float top = std::min(s.a.y, s.b.y), bottom = std::max(s.a.y, s.b.y);
        for (int y = std::max(0, static_cast<int>(std::ceil(top - 0.5f))); y < f.height && static_cast<float>(y) + 0.5f < bottom; ++y)
            rows[static_cast<std::size_t>(y)].emplace_back(s.a.x + (static_cast<float>(y) + 0.5f - s.a.y) * (s.b.x - s.a.x) / (s.b.y - s.a.y), turn);
    }
    for (std::size_t y = 0; y < h; ++y)
    {
        auto& cross_at = rows[y];
        std::sort(cross_at.begin(), cross_at.end());
        std::size_t next = 0;
        int turns = 0;
        for (std::size_t x = 0; x < w; ++x)
        {
            while (next < cross_at.size() && cross_at[next].first <= static_cast<float>(x) + 0.5f) turns += cross_at[next++].second;
            const float d = std::sqrt(far[y * w + x]) / reach * 127.0f;
            f.texels[y * w + x] = static_cast<std::uint8_t>(128.0f + (turns != 0 ? d : -d) + 0.5f);
        }
    }
    return f;
}
}
