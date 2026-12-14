// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include "core/GMExtUtils.h"

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMHarfBuzz_invocation_handler(char* __ret_buffer, double __ret_buffer_length);

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMHarfBuzz_queue_buffer(char* __arg_buffer, double __arg_buffer_length);

GMEXPORT char* __EXT_NATIVE__harfbuzz_get_version();
GMEXPORT double __EXT_NATIVE__harfbuzz_is_ready();
GMEXPORT double __EXT_NATIVE__harfbuzz_on_ready(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT char* __EXT_NATIVE__harfbuzz_last_error();
GMEXPORT double __EXT_NATIVE__harfbuzz_last_error_code();
GMEXPORT double __EXT_NATIVE__harfbuzz_shutdown();
GMEXPORT double __EXT_NATIVE____harfbuzz_result_read(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__harfbuzz_font_create(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__harfbuzz_font_create_variation(double font, char* axes);
GMEXPORT double __EXT_NATIVE__harfbuzz_font_create_styled(double font, double bold, double slant);
GMEXPORT double __EXT_NATIVE__harfbuzz_font_destroy(double font);
GMEXPORT double __EXT_NATIVE__harfbuzz_font_exists(double font);
GMEXPORT double __EXT_NATIVE__harfbuzz_font_get_info(double font, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE____harfbuzz_font_axes(double font);
GMEXPORT double __EXT_NATIVE__harfbuzz_font_add_fallback(double font, double fallback, char* scripts);
GMEXPORT double __EXT_NATIVE__harfbuzz_font_clear_fallbacks(double font);
GMEXPORT double __EXT_NATIVE__harfbuzz_font_set_features(double font, char* features);
GMEXPORT char* __EXT_NATIVE__harfbuzz_font_get_missing(double font, char* text);
GMEXPORT double __EXT_NATIVE____harfbuzz_text_breaks(char* text, double kind, char* language);
GMEXPORT double __EXT_NATIVE__harfbuzz_text_is_right_to_left(char* text);
GMEXPORT double __EXT_NATIVE__harfbuzz_words_add(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____harfbuzz_shape(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__harfbuzz_layout_create(double font, double size, char* text);
GMEXPORT double __EXT_NATIVE__harfbuzz_layout_destroy(double layout);
GMEXPORT double __EXT_NATIVE__harfbuzz_layout_exists(double layout);
GMEXPORT double __EXT_NATIVE__harfbuzz_layout_set_text(double layout, char* text);
GMEXPORT double __EXT_NATIVE__harfbuzz_layout_set_option(double layout, double option, double value);
GMEXPORT double __EXT_NATIVE__harfbuzz_layout_get_option(double layout, double option);
GMEXPORT double __EXT_NATIVE__harfbuzz_layout_set_language(double layout, char* language);
GMEXPORT double __EXT_NATIVE__harfbuzz_layout_span(double layout, double first, double last, double what, double value);
GMEXPORT double __EXT_NATIVE__harfbuzz_layout_span_features(double layout, double first, double last, char* features);
GMEXPORT double __EXT_NATIVE__harfbuzz_layout_clear_spans(double layout);
GMEXPORT double __EXT_NATIVE__harfbuzz_layout_get_size(double layout, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE____harfbuzz_layout_lines(double layout);
GMEXPORT double __EXT_NATIVE____harfbuzz_layout_glyphs(double layout);
GMEXPORT double __EXT_NATIVE__harfbuzz_layout_get_caret(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__harfbuzz_layout_hit(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__harfbuzz_layout_move_caret(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE____harfbuzz_layout_selection(double layout, double first, double last);
GMEXPORT double __EXT_NATIVE__harfbuzz_atlas_configure(double page_size, double max_pages);
GMEXPORT double __EXT_NATIVE__harfbuzz_atlas_clear();
GMEXPORT double __EXT_NATIVE__harfbuzz_atlas_get_info(char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__harfbuzz_preload(double font, double size, char* text);
GMEXPORT double __EXT_NATIVE____harfbuzz_mesh_prepare(double layout, double scale);
GMEXPORT double __EXT_NATIVE____harfbuzz_mesh_get(double layout);
GMEXPORT double __EXT_NATIVE____harfbuzz_atlas_next();
GMEXPORT double __EXT_NATIVE____harfbuzz_atlas_lost(double page);

