// ##### extgen :: Auto-generated file do not edit!! #####

#import <Foundation/Foundation.h>

@interface GMHarfBuzzInternal : NSObject
- (char*)__EXT_NATIVE__harfbuzz_get_version;
- (double)__EXT_NATIVE__harfbuzz_is_ready;
- (double)__EXT_NATIVE__harfbuzz_on_ready:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (char*)__EXT_NATIVE__harfbuzz_last_error;
- (double)__EXT_NATIVE__harfbuzz_last_error_code;
- (double)__EXT_NATIVE__harfbuzz_shutdown;
- (double)__EXT_NATIVE____harfbuzz_result_read:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__harfbuzz_font_create:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__harfbuzz_font_create_variation:(double)font arg1:(char*)axes;
- (double)__EXT_NATIVE__harfbuzz_font_create_styled:(double)font arg1:(double)bold arg2:(double)slant;
- (double)__EXT_NATIVE__harfbuzz_font_destroy:(double)font;
- (double)__EXT_NATIVE__harfbuzz_font_exists:(double)font;
- (double)__EXT_NATIVE__harfbuzz_font_get_info:(double)font arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length;
- (double)__EXT_NATIVE____harfbuzz_font_axes:(double)font;
- (double)__EXT_NATIVE__harfbuzz_font_add_fallback:(double)font arg1:(double)fallback arg2:(char*)scripts;
- (double)__EXT_NATIVE__harfbuzz_font_clear_fallbacks:(double)font;
- (double)__EXT_NATIVE__harfbuzz_font_set_features:(double)font arg1:(char*)features;
- (char*)__EXT_NATIVE__harfbuzz_font_get_missing:(double)font arg1:(char*)text;
- (double)__EXT_NATIVE____harfbuzz_text_breaks:(char*)text arg1:(double)kind arg2:(char*)language;
- (double)__EXT_NATIVE__harfbuzz_text_is_right_to_left:(char*)text;
- (double)__EXT_NATIVE__harfbuzz_words_add:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____harfbuzz_shape:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__harfbuzz_layout_create:(double)font arg1:(double)size arg2:(char*)text;
- (double)__EXT_NATIVE__harfbuzz_layout_destroy:(double)layout;
- (double)__EXT_NATIVE__harfbuzz_layout_exists:(double)layout;
- (double)__EXT_NATIVE__harfbuzz_layout_set_text:(double)layout arg1:(char*)text;
- (double)__EXT_NATIVE__harfbuzz_layout_set_option:(double)layout arg1:(double)option arg2:(double)value;
- (double)__EXT_NATIVE__harfbuzz_layout_get_option:(double)layout arg1:(double)option;
- (double)__EXT_NATIVE__harfbuzz_layout_set_language:(double)layout arg1:(char*)language;
- (double)__EXT_NATIVE__harfbuzz_layout_span:(double)layout arg1:(double)first arg2:(double)last arg3:(double)what arg4:(double)value;
- (double)__EXT_NATIVE__harfbuzz_layout_span_features:(double)layout arg1:(double)first arg2:(double)last arg3:(char*)features;
- (double)__EXT_NATIVE__harfbuzz_layout_clear_spans:(double)layout;
- (double)__EXT_NATIVE__harfbuzz_layout_get_size:(double)layout arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length;
- (double)__EXT_NATIVE____harfbuzz_layout_lines:(double)layout;
- (double)__EXT_NATIVE____harfbuzz_layout_glyphs:(double)layout;
- (double)__EXT_NATIVE__harfbuzz_layout_get_caret:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__harfbuzz_layout_hit:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__harfbuzz_layout_move_caret:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE____harfbuzz_layout_selection:(double)layout arg1:(double)first arg2:(double)last;
- (double)__EXT_NATIVE__harfbuzz_atlas_configure:(double)page_size arg1:(double)max_pages;
- (double)__EXT_NATIVE__harfbuzz_atlas_clear;
- (double)__EXT_NATIVE__harfbuzz_atlas_get_info:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__harfbuzz_preload:(double)font arg1:(double)size arg2:(char*)text;
- (double)__EXT_NATIVE____harfbuzz_mesh_prepare:(double)layout arg1:(double)scale;
- (double)__EXT_NATIVE____harfbuzz_mesh_get:(double)layout;
- (double)__EXT_NATIVE____harfbuzz_atlas_next;
- (double)__EXT_NATIVE____harfbuzz_atlas_lost:(double)page;
- (double)__EXT_NATIVE__GMHarfBuzz_invocation_handler:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__GMHarfBuzz_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
@end

