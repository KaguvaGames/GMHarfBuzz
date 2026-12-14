package com.gamemaker.ExtensionCore.ExtBridge;
import java.lang.String;
import java.nio.ByteBuffer;
import ${YYAndroidPackageName}.GMExtUtils;

public final class GMHarfBuzzBridge {
    static {
        // this is the extension lib name
        System.loadLibrary("GMHarfBuzz");
        nativeRegister();
    }
    // this registers the native functions on the C++ layer
    private static native void nativeRegister();

    public static String __EXT_JAVA__GetExtensionOption(String extName, String optName)
    {
        return GMExtUtils.GetExtensionOption(extName, optName);
    }

    public static native double __EXT_JNI__GMHarfBuzz_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__GMHarfBuzz_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native String __EXT_JNI__harfbuzz_get_version();
    public static native double __EXT_JNI__harfbuzz_is_ready();
    public static native double __EXT_JNI__harfbuzz_on_ready(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native String __EXT_JNI__harfbuzz_last_error();
    public static native double __EXT_JNI__harfbuzz_last_error_code();
    public static native double __EXT_JNI__harfbuzz_shutdown();
    public static native double __EXT_JNI____harfbuzz_result_read(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__harfbuzz_font_create(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__harfbuzz_font_create_variation(double font, String axes);
    public static native double __EXT_JNI__harfbuzz_font_create_styled(double font, double bold, double slant);
    public static native double __EXT_JNI__harfbuzz_font_destroy(double font);
    public static native double __EXT_JNI__harfbuzz_font_exists(double font);
    public static native double __EXT_JNI__harfbuzz_font_get_info(double font, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI____harfbuzz_font_axes(double font);
    public static native double __EXT_JNI__harfbuzz_font_add_fallback(double font, double fallback, String scripts);
    public static native double __EXT_JNI__harfbuzz_font_clear_fallbacks(double font);
    public static native double __EXT_JNI__harfbuzz_font_set_features(double font, String features);
    public static native String __EXT_JNI__harfbuzz_font_get_missing(double font, String text);
    public static native double __EXT_JNI____harfbuzz_text_breaks(String text, double kind, String language);
    public static native double __EXT_JNI__harfbuzz_text_is_right_to_left(String text);
    public static native double __EXT_JNI__harfbuzz_words_add(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____harfbuzz_shape(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__harfbuzz_layout_create(double font, double size, String text);
    public static native double __EXT_JNI__harfbuzz_layout_destroy(double layout);
    public static native double __EXT_JNI__harfbuzz_layout_exists(double layout);
    public static native double __EXT_JNI__harfbuzz_layout_set_text(double layout, String text);
    public static native double __EXT_JNI__harfbuzz_layout_set_option(double layout, double option, double value);
    public static native double __EXT_JNI__harfbuzz_layout_get_option(double layout, double option);
    public static native double __EXT_JNI__harfbuzz_layout_set_language(double layout, String language);
    public static native double __EXT_JNI__harfbuzz_layout_span(double layout, double first, double last, double what, double value);
    public static native double __EXT_JNI__harfbuzz_layout_span_features(double layout, double first, double last, String features);
    public static native double __EXT_JNI__harfbuzz_layout_clear_spans(double layout);
    public static native double __EXT_JNI__harfbuzz_layout_get_size(double layout, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI____harfbuzz_layout_lines(double layout);
    public static native double __EXT_JNI____harfbuzz_layout_glyphs(double layout);
    public static native double __EXT_JNI__harfbuzz_layout_get_caret(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__harfbuzz_layout_hit(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__harfbuzz_layout_move_caret(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI____harfbuzz_layout_selection(double layout, double first, double last);
    public static native double __EXT_JNI__harfbuzz_atlas_configure(double page_size, double max_pages);
    public static native double __EXT_JNI__harfbuzz_atlas_clear();
    public static native double __EXT_JNI__harfbuzz_atlas_get_info(ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__harfbuzz_preload(double font, double size, String text);
    public static native double __EXT_JNI____harfbuzz_mesh_prepare(double layout, double scale);
    public static native double __EXT_JNI____harfbuzz_mesh_get(double layout);
    public static native double __EXT_JNI____harfbuzz_atlas_next();
    public static native double __EXT_JNI____harfbuzz_atlas_lost(double page);
}