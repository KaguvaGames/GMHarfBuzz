package ${YYAndroidPackageName};
import static com.gamemaker.ExtensionCore.ExtBridge.GMHarfBuzzBridge.*;
import java.lang.String;
import java.nio.ByteBuffer;

public class GMHarfBuzzInternal extends RunnerSocial {
    public double __EXT_NATIVE__GMHarfBuzz_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__GMHarfBuzz_invocation_handler(__ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__GMHarfBuzz_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__GMHarfBuzz_queue_buffer(__arg_buffer, __arg_buffer_length);
    }
    public String __EXT_NATIVE__harfbuzz_get_version()
    {
        return __EXT_JNI__harfbuzz_get_version();
    }
    public double __EXT_NATIVE__harfbuzz_is_ready()
    {
        return __EXT_JNI__harfbuzz_is_ready();
    }
    public double __EXT_NATIVE__harfbuzz_on_ready(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__harfbuzz_on_ready(__arg_buffer, __arg_buffer_length);
    }
    public String __EXT_NATIVE__harfbuzz_last_error()
    {
        return __EXT_JNI__harfbuzz_last_error();
    }
    public double __EXT_NATIVE__harfbuzz_last_error_code()
    {
        return __EXT_JNI__harfbuzz_last_error_code();
    }
    public double __EXT_NATIVE__harfbuzz_shutdown()
    {
        return __EXT_JNI__harfbuzz_shutdown();
    }
    public double __EXT_NATIVE____harfbuzz_result_read(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____harfbuzz_result_read(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__harfbuzz_font_create(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__harfbuzz_font_create(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__harfbuzz_font_create_variation(double font, String axes)
    {
        return __EXT_JNI__harfbuzz_font_create_variation(font, axes);
    }
    public double __EXT_NATIVE__harfbuzz_font_create_styled(double font, double bold, double slant)
    {
        return __EXT_JNI__harfbuzz_font_create_styled(font, bold, slant);
    }
    public double __EXT_NATIVE__harfbuzz_font_destroy(double font)
    {
        return __EXT_JNI__harfbuzz_font_destroy(font);
    }
    public double __EXT_NATIVE__harfbuzz_font_exists(double font)
    {
        return __EXT_JNI__harfbuzz_font_exists(font);
    }
    public double __EXT_NATIVE__harfbuzz_font_get_info(double font, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__harfbuzz_font_get_info(font, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE____harfbuzz_font_axes(double font)
    {
        return __EXT_JNI____harfbuzz_font_axes(font);
    }
    public double __EXT_NATIVE__harfbuzz_font_add_fallback(double font, double fallback, String scripts)
    {
        return __EXT_JNI__harfbuzz_font_add_fallback(font, fallback, scripts);
    }
    public double __EXT_NATIVE__harfbuzz_font_clear_fallbacks(double font)
    {
        return __EXT_JNI__harfbuzz_font_clear_fallbacks(font);
    }
    public double __EXT_NATIVE__harfbuzz_font_set_features(double font, String features)
    {
        return __EXT_JNI__harfbuzz_font_set_features(font, features);
    }
    public String __EXT_NATIVE__harfbuzz_font_get_missing(double font, String text)
    {
        return __EXT_JNI__harfbuzz_font_get_missing(font, text);
    }
    public double __EXT_NATIVE____harfbuzz_text_breaks(String text, double kind, String language)
    {
        return __EXT_JNI____harfbuzz_text_breaks(text, kind, language);
    }
    public double __EXT_NATIVE__harfbuzz_text_is_right_to_left(String text)
    {
        return __EXT_JNI__harfbuzz_text_is_right_to_left(text);
    }
    public double __EXT_NATIVE__harfbuzz_words_add(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__harfbuzz_words_add(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____harfbuzz_shape(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____harfbuzz_shape(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__harfbuzz_layout_create(double font, double size, String text)
    {
        return __EXT_JNI__harfbuzz_layout_create(font, size, text);
    }
    public double __EXT_NATIVE__harfbuzz_layout_destroy(double layout)
    {
        return __EXT_JNI__harfbuzz_layout_destroy(layout);
    }
    public double __EXT_NATIVE__harfbuzz_layout_exists(double layout)
    {
        return __EXT_JNI__harfbuzz_layout_exists(layout);
    }
    public double __EXT_NATIVE__harfbuzz_layout_set_text(double layout, String text)
    {
        return __EXT_JNI__harfbuzz_layout_set_text(layout, text);
    }
    public double __EXT_NATIVE__harfbuzz_layout_set_option(double layout, double option, double value)
    {
        return __EXT_JNI__harfbuzz_layout_set_option(layout, option, value);
    }
    public double __EXT_NATIVE__harfbuzz_layout_get_option(double layout, double option)
    {
        return __EXT_JNI__harfbuzz_layout_get_option(layout, option);
    }
    public double __EXT_NATIVE__harfbuzz_layout_set_language(double layout, String language)
    {
        return __EXT_JNI__harfbuzz_layout_set_language(layout, language);
    }
    public double __EXT_NATIVE__harfbuzz_layout_span(double layout, double first, double last, double what, double value)
    {
        return __EXT_JNI__harfbuzz_layout_span(layout, first, last, what, value);
    }
    public double __EXT_NATIVE__harfbuzz_layout_span_features(double layout, double first, double last, String features)
    {
        return __EXT_JNI__harfbuzz_layout_span_features(layout, first, last, features);
    }
    public double __EXT_NATIVE__harfbuzz_layout_clear_spans(double layout)
    {
        return __EXT_JNI__harfbuzz_layout_clear_spans(layout);
    }
    public double __EXT_NATIVE__harfbuzz_layout_get_size(double layout, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__harfbuzz_layout_get_size(layout, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE____harfbuzz_layout_lines(double layout)
    {
        return __EXT_JNI____harfbuzz_layout_lines(layout);
    }
    public double __EXT_NATIVE____harfbuzz_layout_glyphs(double layout)
    {
        return __EXT_JNI____harfbuzz_layout_glyphs(layout);
    }
    public double __EXT_NATIVE__harfbuzz_layout_get_caret(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__harfbuzz_layout_get_caret(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__harfbuzz_layout_hit(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__harfbuzz_layout_hit(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__harfbuzz_layout_move_caret(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__harfbuzz_layout_move_caret(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE____harfbuzz_layout_selection(double layout, double first, double last)
    {
        return __EXT_JNI____harfbuzz_layout_selection(layout, first, last);
    }
    public double __EXT_NATIVE__harfbuzz_atlas_configure(double page_size, double max_pages)
    {
        return __EXT_JNI__harfbuzz_atlas_configure(page_size, max_pages);
    }
    public double __EXT_NATIVE__harfbuzz_atlas_clear()
    {
        return __EXT_JNI__harfbuzz_atlas_clear();
    }
    public double __EXT_NATIVE__harfbuzz_atlas_get_info(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__harfbuzz_atlas_get_info(__ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__harfbuzz_preload(double font, double size, String text)
    {
        return __EXT_JNI__harfbuzz_preload(font, size, text);
    }
    public double __EXT_NATIVE____harfbuzz_mesh_prepare(double layout, double scale)
    {
        return __EXT_JNI____harfbuzz_mesh_prepare(layout, scale);
    }
    public double __EXT_NATIVE____harfbuzz_mesh_get(double layout)
    {
        return __EXT_JNI____harfbuzz_mesh_get(layout);
    }
    public double __EXT_NATIVE____harfbuzz_atlas_next()
    {
        return __EXT_JNI____harfbuzz_atlas_next();
    }
    public double __EXT_NATIVE____harfbuzz_atlas_lost(double page)
    {
        return __EXT_JNI____harfbuzz_atlas_lost(page);
    }
}