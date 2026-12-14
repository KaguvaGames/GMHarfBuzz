// Distance fields of glyphs: each texel says how far it is from the outline, so one picture stays sharp at many sizes
#pragma once
#include <cstdint>
#include <vector>

namespace gmhb
{
struct Point { float x, y; };

// Closed contours of straight lines, y down, in texels. Curves become lines that are nowhere further away than TOLERANCE
class Outline
{
public:
    void move(Point p);
    void line(Point p);
    void quadratic(Point c, Point p);
    void cubic(Point c1, Point c2, Point p);
    void close();

    bool empty() const { return points_.empty(); }
    // Lowest and highest coordinates, only of outlines that are not empty
    void bounds(Point& low, Point& high) const;

    const std::vector<Point>& points() const { return points_; }
    const std::vector<std::size_t>& ends() const { return ends_; }

private:
    void add(Point p);
    std::vector<Point> points_;
    std::vector<std::size_t> ends_; // where each contour ends in points_
    Point now_{0, 0};
};

struct Field
{
    int left = 0, top = 0;      // texel (0, 0) of the picture in the outline's coordinates
    int width = 0, height = 0;
    std::vector<std::uint8_t> texels; // 128 = on the outline, 255 = range inside, 1 = range outside
};

// Parts that overlap (usual in variable fonts) count as one shape. range: how many texels the distances reach
Field make_field(const Outline& outline, int range);
}
