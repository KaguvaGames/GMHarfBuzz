// ##### extgen :: Auto-generated file do not edit!! #####

#include "GMHarfBuzzInternal_native.h"
#include "GMHarfBuzzInternal_exports.h"

using namespace gm_structs;
using namespace gm::wire::codec;

static gm::runtime::DispatchQueue __dispatch_queue;

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMHarfBuzz_invocation_handler(char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferWriter __bw{ __ret_buffer, static_cast<size_t>(__ret_buffer_length) };
    return __dispatch_queue.fetch(__bw);
}

static std::queue<gm::wire::GMBuffer> __buffer_queue;

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMHarfBuzz_queue_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::wire::GMBuffer __buff{__arg_buffer, static_cast<uint64_t>(__arg_buffer_length)};
    __buffer_queue.push(__buff);

    return 1.0;
}

GMEXPORT char* __EXT_NATIVE__harfbuzz_get_version()
{
    static std::string __result;
    __result = harfbuzz_get_version();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__harfbuzz_is_ready()
{
    auto&& __result = harfbuzz_is_ready();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__harfbuzz_on_ready(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = harfbuzz_on_ready(callback);
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__harfbuzz_last_error()
{
    static std::string __result;
    __result = harfbuzz_last_error();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__harfbuzz_last_error_code()
{
    auto&& __result = harfbuzz_last_error_code();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__harfbuzz_shutdown()
{
    auto&& __result = harfbuzz_shutdown();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____harfbuzz_result_read(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    auto&& __result = __harfbuzz_result_read(buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__harfbuzz_font_create(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: size, type: Float64
    double size = gm::wire::codec::readValue<double>(__br);

    // field: face, type: Int32
    std::int32_t face = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = harfbuzz_font_create(buffer, offset, size, face);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__harfbuzz_font_create_variation(double font, char* axes)
{
    auto&& __result = harfbuzz_font_create_variation(static_cast<double>(font), axes);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__harfbuzz_font_create_styled(double font, double bold, double slant)
{
    auto&& __result = harfbuzz_font_create_styled(static_cast<double>(font), static_cast<double>(bold), static_cast<double>(slant));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__harfbuzz_font_destroy(double font)
{
    auto&& __result = harfbuzz_font_destroy(static_cast<double>(font));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__harfbuzz_font_exists(double font)
{
    auto&& __result = harfbuzz_font_exists(static_cast<double>(font));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__harfbuzz_font_get_info(double font, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = harfbuzz_font_get_info(static_cast<double>(font));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct HarfbuzzFontInfo
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE____harfbuzz_font_axes(double font)
{
    auto&& __result = __harfbuzz_font_axes(static_cast<double>(font));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__harfbuzz_font_add_fallback(double font, double fallback, char* scripts)
{
    auto&& __result = harfbuzz_font_add_fallback(static_cast<double>(font), static_cast<double>(fallback), scripts);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__harfbuzz_font_clear_fallbacks(double font)
{
    auto&& __result = harfbuzz_font_clear_fallbacks(static_cast<double>(font));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__harfbuzz_font_set_features(double font, char* features)
{
    auto&& __result = harfbuzz_font_set_features(static_cast<double>(font), features);
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__harfbuzz_font_get_missing(double font, char* text)
{
    static std::string __result;
    __result = harfbuzz_font_get_missing(static_cast<double>(font), text);
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE____harfbuzz_text_breaks(char* text, double kind, char* language)
{
    auto&& __result = __harfbuzz_text_breaks(text, static_cast<std::int32_t>(kind), language);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__harfbuzz_text_is_right_to_left(char* text)
{
    auto&& __result = harfbuzz_text_is_right_to_left(text);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__harfbuzz_words_add(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: size, type: Float64
    double size = gm::wire::codec::readValue<double>(__br);

    auto&& __result = harfbuzz_words_add(buffer, offset, size);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____harfbuzz_shape(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: font, type: Float64
    double font = gm::wire::codec::readValue<double>(__br);

    // field: text, type: String
    std::string_view text = gm::wire::codec::readValue<std::string_view>(__br);

    // field: direction, type: Int32
    std::int32_t direction = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: script, type: String
    std::string_view script = gm::wire::codec::readValue<std::string_view>(__br);

    // field: language, type: String
    std::string_view language = gm::wire::codec::readValue<std::string_view>(__br);

    // field: features, type: String
    std::string_view features = gm::wire::codec::readValue<std::string_view>(__br);

    auto&& __result = __harfbuzz_shape(font, text, direction, script, language, features);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__harfbuzz_layout_create(double font, double size, char* text)
{
    auto&& __result = harfbuzz_layout_create(static_cast<double>(font), static_cast<double>(size), text);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__harfbuzz_layout_destroy(double layout)
{
    auto&& __result = harfbuzz_layout_destroy(static_cast<double>(layout));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__harfbuzz_layout_exists(double layout)
{
    auto&& __result = harfbuzz_layout_exists(static_cast<double>(layout));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__harfbuzz_layout_set_text(double layout, char* text)
{
    auto&& __result = harfbuzz_layout_set_text(static_cast<double>(layout), text);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__harfbuzz_layout_set_option(double layout, double option, double value)
{
    auto&& __result = harfbuzz_layout_set_option(static_cast<double>(layout), static_cast<std::int32_t>(option), static_cast<double>(value));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__harfbuzz_layout_get_option(double layout, double option)
{
    auto&& __result = harfbuzz_layout_get_option(static_cast<double>(layout), static_cast<std::int32_t>(option));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__harfbuzz_layout_set_language(double layout, char* language)
{
    auto&& __result = harfbuzz_layout_set_language(static_cast<double>(layout), language);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__harfbuzz_layout_span(double layout, double first, double last, double what, double value)
{
    auto&& __result = harfbuzz_layout_span(static_cast<double>(layout), static_cast<std::int32_t>(first), static_cast<std::int32_t>(last), static_cast<std::int32_t>(what), static_cast<double>(value));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__harfbuzz_layout_span_features(double layout, double first, double last, char* features)
{
    auto&& __result = harfbuzz_layout_span_features(static_cast<double>(layout), static_cast<std::int32_t>(first), static_cast<std::int32_t>(last), features);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__harfbuzz_layout_clear_spans(double layout)
{
    auto&& __result = harfbuzz_layout_clear_spans(static_cast<double>(layout));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__harfbuzz_layout_get_size(double layout, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = harfbuzz_layout_get_size(static_cast<double>(layout));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct HarfbuzzSize
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE____harfbuzz_layout_lines(double layout)
{
    auto&& __result = __harfbuzz_layout_lines(static_cast<double>(layout));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____harfbuzz_layout_glyphs(double layout)
{
    auto&& __result = __harfbuzz_layout_glyphs(static_cast<double>(layout));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__harfbuzz_layout_get_caret(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: layout, type: Float64
    double layout = gm::wire::codec::readValue<double>(__br);

    // field: index, type: Int32
    std::int32_t index = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: after, type: Bool
    bool after = gm::wire::codec::readValue<bool>(__br);

    auto&& __result = harfbuzz_layout_get_caret(layout, index, after);
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct HarfbuzzCaret
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__harfbuzz_layout_hit(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: layout, type: Float64
    double layout = gm::wire::codec::readValue<double>(__br);

    // field: x, type: Float64
    double x = gm::wire::codec::readValue<double>(__br);

    // field: y, type: Float64
    double y = gm::wire::codec::readValue<double>(__br);

    auto&& __result = harfbuzz_layout_hit(layout, x, y);
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct HarfbuzzHit
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__harfbuzz_layout_move_caret(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: layout, type: Float64
    double layout = gm::wire::codec::readValue<double>(__br);

    // field: index, type: Int32
    std::int32_t index = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: after, type: Bool
    bool after = gm::wire::codec::readValue<bool>(__br);

    // field: move, type: Int32
    std::int32_t move = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: goal_x, type: Float64
    double goal_x = gm::wire::codec::readValue<double>(__br);

    auto&& __result = harfbuzz_layout_move_caret(layout, index, after, move, goal_x);
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct HarfbuzzHit
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE____harfbuzz_layout_selection(double layout, double first, double last)
{
    auto&& __result = __harfbuzz_layout_selection(static_cast<double>(layout), static_cast<std::int32_t>(first), static_cast<std::int32_t>(last));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__harfbuzz_atlas_configure(double page_size, double max_pages)
{
    auto&& __result = harfbuzz_atlas_configure(static_cast<std::int32_t>(page_size), static_cast<std::int32_t>(max_pages));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__harfbuzz_atlas_clear()
{
    auto&& __result = harfbuzz_atlas_clear();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__harfbuzz_atlas_get_info(char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = harfbuzz_atlas_get_info();
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct HarfbuzzAtlasInfo
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__harfbuzz_preload(double font, double size, char* text)
{
    auto&& __result = harfbuzz_preload(static_cast<double>(font), static_cast<double>(size), text);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____harfbuzz_mesh_prepare(double layout, double scale)
{
    auto&& __result = __harfbuzz_mesh_prepare(static_cast<double>(layout), static_cast<double>(scale));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____harfbuzz_mesh_get(double layout)
{
    auto&& __result = __harfbuzz_mesh_get(static_cast<double>(layout));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____harfbuzz_atlas_next()
{
    auto&& __result = __harfbuzz_atlas_next();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____harfbuzz_atlas_lost(double page)
{
    auto&& __result = __harfbuzz_atlas_lost(static_cast<std::int32_t>(page));
    return static_cast<double>(__result);
}

