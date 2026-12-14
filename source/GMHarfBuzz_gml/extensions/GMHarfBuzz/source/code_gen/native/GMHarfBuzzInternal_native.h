// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include <cstdint>
#include <string_view>
#include <vector>
#include <array>
#include <optional>
#include "core/GMExtWire.h"

namespace gm_consts
{
}


namespace gm_enums
{
    enum class HarfbuzzError : std::int32_t
    {
        Ok = 0,
        InvalidHandle = -1,
        InvalidArgument = -2,
        NotAFont = -3,
        NotReady = -4,
        BufferTooSmall = -5,
        OutOfMemory = -6,
        AtlasFull = -7,
        NotSupported = -8
    };

    enum class HarfbuzzDirection : std::int32_t
    {
        Auto = 0,
        LeftToRight = 1,
        RightToLeft = 2
    };

    enum class HarfbuzzAlign : std::int32_t
    {
        Start = 0,
        End = 1,
        Left = 2,
        Center = 3,
        Right = 4,
        Justify = 5
    };

    enum class HarfbuzzWrap : std::int32_t
    {
        Word = 0,
        Letter = 1,
        None = 2
    };

    enum class HarfbuzzBreak : std::int32_t
    {
        Letter = 0,
        Word = 1,
        Line = 2
    };

    enum class HarfbuzzOption : std::int32_t
    {
        Width = 0,
        Align = 1,
        Direction = 2,
        Wrap = 3,
        LineHeight = 4,
        LetterSpacing = 5,
        WordSpacing = 6,
        MaxLines = 7,
        TabWidth = 8
    };

    enum class HarfbuzzSpan : std::int32_t
    {
        Font = 0,
        Size = 1,
        Color = 2,
        Alpha = 3,
        Underline = 4,
        Strike = 5,
        Shift = 6,
        LetterSpacing = 7,
        OutlineWidth = 8,
        OutlineColor = 9,
        OutlineAlpha = 10,
        ShadowX = 11,
        ShadowY = 12,
        ShadowBlur = 13,
        ShadowColor = 14,
        ShadowAlpha = 15
    };

    enum class HarfbuzzMove : std::int32_t
    {
        Left = 0,
        Right = 1,
        WordLeft = 2,
        WordRight = 3,
        Up = 4,
        Down = 5,
        LineStart = 6,
        LineEnd = 7
    };

}


namespace gm_structs
{
    struct HarfbuzzFontInfo;
    struct HarfbuzzSize;
    struct HarfbuzzCaret;
    struct HarfbuzzHit;
    struct HarfbuzzAtlasInfo;

    struct HarfbuzzFontInfo
    {
        std::string family;
        std::string style;
        std::int32_t units;
        double ascender;
        double descender;
        double line_gap;
        std::int32_t glyphs;
        std::int32_t faces;
        bool variable;
        bool has_color;
    };

    struct HarfbuzzSize
    {
        double width;
        double height;
        std::int32_t lines;
        std::int32_t missing;
        bool truncated;
        bool right_to_left;
    };

    struct HarfbuzzCaret
    {
        double left;
        double top;
        double height;
        std::int32_t line;
        bool right_to_left;
    };

    struct HarfbuzzHit
    {
        std::int32_t index;
        std::int32_t character;
        bool after;
    };

    struct HarfbuzzAtlasInfo
    {
        std::int32_t pages;
        std::int32_t page_size;
        std::int32_t max_pages;
        std::int32_t glyphs;
        double used;
        double evictions;
        double bytes;
    };

}

namespace gm::wire::codec
{
    template<>
    inline void writeValue<gm_structs::HarfbuzzFontInfo>(gm::byteio::IByteWriter& _buf, const gm_structs::HarfbuzzFontInfo& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.family);
        gm::wire::codec::writeValue(_buf, obj.style);
        gm::wire::codec::writeValue(_buf, obj.units);
        gm::wire::codec::writeValue(_buf, obj.ascender);
        gm::wire::codec::writeValue(_buf, obj.descender);
        gm::wire::codec::writeValue(_buf, obj.line_gap);
        gm::wire::codec::writeValue(_buf, obj.glyphs);
        gm::wire::codec::writeValue(_buf, obj.faces);
        gm::wire::codec::writeValue(_buf, obj.variable);
        gm::wire::codec::writeValue(_buf, obj.has_color);
    }

    template<>
    inline gm_structs::HarfbuzzFontInfo readValue<gm_structs::HarfbuzzFontInfo>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::HarfbuzzFontInfo obj;
        obj.family = gm::wire::codec::readValue<std::string>(_buf);
        obj.style = gm::wire::codec::readValue<std::string>(_buf);
        obj.units = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.ascender = gm::wire::codec::readValue<double>(_buf);
        obj.descender = gm::wire::codec::readValue<double>(_buf);
        obj.line_gap = gm::wire::codec::readValue<double>(_buf);
        obj.glyphs = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.faces = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.variable = gm::wire::codec::readValue<bool>(_buf);
        obj.has_color = gm::wire::codec::readValue<bool>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::HarfbuzzSize>(gm::byteio::IByteWriter& _buf, const gm_structs::HarfbuzzSize& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.width);
        gm::wire::codec::writeValue(_buf, obj.height);
        gm::wire::codec::writeValue(_buf, obj.lines);
        gm::wire::codec::writeValue(_buf, obj.missing);
        gm::wire::codec::writeValue(_buf, obj.truncated);
        gm::wire::codec::writeValue(_buf, obj.right_to_left);
    }

    template<>
    inline gm_structs::HarfbuzzSize readValue<gm_structs::HarfbuzzSize>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::HarfbuzzSize obj;
        obj.width = gm::wire::codec::readValue<double>(_buf);
        obj.height = gm::wire::codec::readValue<double>(_buf);
        obj.lines = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.missing = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.truncated = gm::wire::codec::readValue<bool>(_buf);
        obj.right_to_left = gm::wire::codec::readValue<bool>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::HarfbuzzCaret>(gm::byteio::IByteWriter& _buf, const gm_structs::HarfbuzzCaret& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.left);
        gm::wire::codec::writeValue(_buf, obj.top);
        gm::wire::codec::writeValue(_buf, obj.height);
        gm::wire::codec::writeValue(_buf, obj.line);
        gm::wire::codec::writeValue(_buf, obj.right_to_left);
    }

    template<>
    inline gm_structs::HarfbuzzCaret readValue<gm_structs::HarfbuzzCaret>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::HarfbuzzCaret obj;
        obj.left = gm::wire::codec::readValue<double>(_buf);
        obj.top = gm::wire::codec::readValue<double>(_buf);
        obj.height = gm::wire::codec::readValue<double>(_buf);
        obj.line = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.right_to_left = gm::wire::codec::readValue<bool>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::HarfbuzzHit>(gm::byteio::IByteWriter& _buf, const gm_structs::HarfbuzzHit& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.index);
        gm::wire::codec::writeValue(_buf, obj.character);
        gm::wire::codec::writeValue(_buf, obj.after);
    }

    template<>
    inline gm_structs::HarfbuzzHit readValue<gm_structs::HarfbuzzHit>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::HarfbuzzHit obj;
        obj.index = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.character = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.after = gm::wire::codec::readValue<bool>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::HarfbuzzAtlasInfo>(gm::byteio::IByteWriter& _buf, const gm_structs::HarfbuzzAtlasInfo& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.pages);
        gm::wire::codec::writeValue(_buf, obj.page_size);
        gm::wire::codec::writeValue(_buf, obj.max_pages);
        gm::wire::codec::writeValue(_buf, obj.glyphs);
        gm::wire::codec::writeValue(_buf, obj.used);
        gm::wire::codec::writeValue(_buf, obj.evictions);
        gm::wire::codec::writeValue(_buf, obj.bytes);
    }

    template<>
    inline gm_structs::HarfbuzzAtlasInfo readValue<gm_structs::HarfbuzzAtlasInfo>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::HarfbuzzAtlasInfo obj;
        obj.pages = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.page_size = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.max_pages = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.glyphs = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.used = gm::wire::codec::readValue<double>(_buf);
        obj.evictions = gm::wire::codec::readValue<double>(_buf);
        obj.bytes = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

}

namespace gm::wire::details
{
    template<>
    struct gm_struct_traits<gm_structs::HarfbuzzFontInfo>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 0;
    };

    template<>
    struct gm_struct_traits<gm_structs::HarfbuzzSize>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 1;
    };

    template<>
    struct gm_struct_traits<gm_structs::HarfbuzzCaret>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 2;
    };

    template<>
    struct gm_struct_traits<gm_structs::HarfbuzzHit>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 3;
    };

    template<>
    struct gm_struct_traits<gm_structs::HarfbuzzAtlasInfo>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 4;
    };

}

std::string harfbuzz_get_version();
bool harfbuzz_is_ready();
std::int32_t harfbuzz_on_ready(const gm::wire::GMFunction& callback);
std::string harfbuzz_last_error();
std::int32_t harfbuzz_last_error_code();
std::int32_t harfbuzz_shutdown();
std::int32_t __harfbuzz_result_read(gm::wire::GMBuffer buffer, double offset);
double harfbuzz_font_create(gm::wire::GMBuffer buffer, double offset, double size, std::int32_t face);
double harfbuzz_font_create_variation(double font, std::string_view axes);
double harfbuzz_font_create_styled(double font, double bold, double slant);
std::int32_t harfbuzz_font_destroy(double font);
bool harfbuzz_font_exists(double font);
gm_structs::HarfbuzzFontInfo harfbuzz_font_get_info(double font);
double __harfbuzz_font_axes(double font);
std::int32_t harfbuzz_font_add_fallback(double font, double fallback, std::string_view scripts);
std::int32_t harfbuzz_font_clear_fallbacks(double font);
std::int32_t harfbuzz_font_set_features(double font, std::string_view features);
std::string harfbuzz_font_get_missing(double font, std::string_view text);
double __harfbuzz_text_breaks(std::string_view text, std::int32_t kind, std::string_view language);
bool harfbuzz_text_is_right_to_left(std::string_view text);
std::int32_t harfbuzz_words_add(gm::wire::GMBuffer buffer, double offset, double size);
double __harfbuzz_shape(double font, std::string_view text, std::int32_t direction, std::string_view script, std::string_view language, std::string_view features);
double harfbuzz_layout_create(double font, double size, std::string_view text);
std::int32_t harfbuzz_layout_destroy(double layout);
bool harfbuzz_layout_exists(double layout);
std::int32_t harfbuzz_layout_set_text(double layout, std::string_view text);
std::int32_t harfbuzz_layout_set_option(double layout, std::int32_t option, double value);
double harfbuzz_layout_get_option(double layout, std::int32_t option);
std::int32_t harfbuzz_layout_set_language(double layout, std::string_view language);
std::int32_t harfbuzz_layout_span(double layout, std::int32_t first, std::int32_t last, std::int32_t what, double value);
std::int32_t harfbuzz_layout_span_features(double layout, std::int32_t first, std::int32_t last, std::string_view features);
std::int32_t harfbuzz_layout_clear_spans(double layout);
gm_structs::HarfbuzzSize harfbuzz_layout_get_size(double layout);
double __harfbuzz_layout_lines(double layout);
double __harfbuzz_layout_glyphs(double layout);
gm_structs::HarfbuzzCaret harfbuzz_layout_get_caret(double layout, std::int32_t index, bool after);
gm_structs::HarfbuzzHit harfbuzz_layout_hit(double layout, double x, double y);
gm_structs::HarfbuzzHit harfbuzz_layout_move_caret(double layout, std::int32_t index, bool after, std::int32_t move, double goal_x);
double __harfbuzz_layout_selection(double layout, std::int32_t first, std::int32_t last);
std::int32_t harfbuzz_atlas_configure(std::int32_t page_size, std::int32_t max_pages);
std::int32_t harfbuzz_atlas_clear();
gm_structs::HarfbuzzAtlasInfo harfbuzz_atlas_get_info();
std::int32_t harfbuzz_preload(double font, double size, std::string_view text);
double __harfbuzz_mesh_prepare(double layout, double scale);
double __harfbuzz_mesh_get(double layout);
double __harfbuzz_atlas_next();
std::int32_t __harfbuzz_atlas_lost(std::int32_t page);
