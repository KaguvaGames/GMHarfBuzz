// Where the pictures of glyphs are. Distance fields need one channel, so a page holds four layers of them; colour pictures need a page of all four
#pragma once
#include <cstdint>
#include <vector>

namespace gmhb
{
struct Place
{
    int page = -1;
    int layer = 0; // 0 to 3 = red, green, blue, alpha; -1 = a colour picture
    int x = 0, y = 0, width = 0, height = 0;
};

struct Part { int page, x, y, width, height; };

class Atlas
{
public:
    // Empties everything
    void configure(int size, int max_pages);
    void clear();

    // Copies a picture: one byte per texel for layer >= 0, else four (red, green, blue, alpha). When nothing is free, the page that
    // was not used for the longest time is emptied (see generation), but none that was used since `protect`. page -1 = no room
    Place add(const std::uint8_t* texels, int width, int height, bool color, std::uint64_t protect);

    std::uint64_t now() const { return clock_; }
    std::uint64_t tick() { return ++clock_; }
    void use(int page) { pages_[static_cast<std::size_t>(page)].used = clock_; }
    // Grows when a page is emptied: places from before are gone
    std::uint32_t generation(int page) const { return pages_[static_cast<std::size_t>(page)].generation; }

    // The next rectangle that the graphics card lacks
    bool next_change(Part& part);
    void read(const Part& part, std::uint8_t* out) const;
    void lost(int page);

    int size() const { return size_; }
    int max_pages() const { return max_pages_; }
    int pages() const { return static_cast<int>(pages_.size()); }
    double used() const;
    std::uint64_t evictions() const { return evictions_; }

private:
    struct Shelf { int y, height, x; };
    struct Layer { std::vector<Shelf> shelves; int bottom = 0; };
    struct Page
    {
        bool color = false;
        Layer layers[4];
        std::vector<std::uint8_t> texels;
        std::uint64_t used = 0;
        std::uint32_t generation = 0;
        double filled = 0; // texels in all layers
        int x0 = 0, y0 = 0, x1 = 0, y1 = 0; // what changed
    };
    bool place(Page& page, int layer, int width, int height, Place& out) const;
    bool find(int page, int width, int height, bool color, Place& out);
    void reset(Page& page, bool color);

    std::vector<Page> pages_;
    std::uint32_t generations_ = 0; // one count for all pages, so that a number never comes back
    int size_ = 1024, max_pages_ = 4;
    std::uint64_t clock_ = 1, evictions_ = 0;
};
}
