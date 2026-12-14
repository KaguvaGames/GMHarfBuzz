// ##### extgen :: Auto-generated file do not edit!! #####

#import "GMHarfBuzzInternal_ios.h"
#import "native/GMHarfBuzzInternal_exports.h"
#import <objc/runtime.h>


extern "C" const char* extOptGetString(char* _ext, char* _opt);

// Adapter: matches const signature expected by the C++ API
static const char* ExtOptGetString(const char* ext, const char* opt)
{
    return extOptGetString(const_cast<char*>(ext), const_cast<char*>(opt));
}

static BOOL GMIsSubclassOf(Class cls, Class base)
{
    for (Class c = cls; c != Nil; c = class_getSuperclass(c)) {
        if (c == base) return YES;
    }
    return NO;
}

static void GMInjectSelectorsIntoSubclass(Class subclass, Class base)
{
    // Build set of methods already defined on subclass
    unsigned subCount = 0;
    Method *subList = class_copyMethodList(subclass, &subCount);

    CFMutableSetRef owned = CFSetCreateMutable(kCFAllocatorDefault, 0, NULL);
    for (unsigned i = 0; i < subCount; ++i) {
        CFSetAddValue(owned, method_getName(subList[i]));
    }

    // Walk base class methods
    unsigned baseCount = 0;
    Method *baseList = class_copyMethodList(base, &baseCount);

    for (unsigned i = 0; i < baseCount; ++i) {
        SEL sel = method_getName(baseList[i]);
        const char *name = sel_getName(sel);

        // Only inject extension selectors (methods prefixed with __EXT_NATIVE__)
        if (!name || strncmp(name, "__EXT_NATIVE__", 13) != 0) continue;

        // Add only if subclass doesn't already have it
        if (!CFSetContainsValue(owned, sel)) {
            IMP imp = method_getImplementation(baseList[i]);
            const char *types = method_getTypeEncoding(baseList[i]);
            if (class_addMethod(subclass, sel, imp, types)) {
                CFSetAddValue(owned, sel);
            }
        }
    }

    if (subList) free(subList);
    if (baseList) free(baseList);
    if (owned) CFRelease(owned);
}

@implementation GMHarfBuzzInternal

+ (void)load
{
    // Find all loaded classes
    int num = objc_getClassList(NULL, 0);
    if (num <= 0) return;

    Class *classes = (Class *)malloc(sizeof(Class) * (unsigned)num);
    num = objc_getClassList(classes, num);

    Class base = [GMHarfBuzzInternal class];

    for (int i = 0; i < num; ++i) {
        Class cls = classes[i];
        if (cls == base) continue;

        // We only care about direct or indirect subclasses
        if (GMIsSubclassOf(cls, base)) {
            GMInjectSelectorsIntoSubclass(cls, base);
        }
    }

    free(classes);

    gm::details::GMRTRunnerInterface ri{};
    ri.ExtOptGetString = &ExtOptGetString;
    GMExtensionInitialise(&ri, sizeof(ri));
}

- (char*)__EXT_NATIVE__harfbuzz_get_version
{
    return __EXT_NATIVE__harfbuzz_get_version();
}
- (double)__EXT_NATIVE__harfbuzz_is_ready
{
    return __EXT_NATIVE__harfbuzz_is_ready();
}
- (double)__EXT_NATIVE__harfbuzz_on_ready:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__harfbuzz_on_ready(__arg_buffer, __arg_buffer_length);
}
- (char*)__EXT_NATIVE__harfbuzz_last_error
{
    return __EXT_NATIVE__harfbuzz_last_error();
}
- (double)__EXT_NATIVE__harfbuzz_last_error_code
{
    return __EXT_NATIVE__harfbuzz_last_error_code();
}
- (double)__EXT_NATIVE__harfbuzz_shutdown
{
    return __EXT_NATIVE__harfbuzz_shutdown();
}
- (double)__EXT_NATIVE____harfbuzz_result_read:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____harfbuzz_result_read(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__harfbuzz_font_create:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__harfbuzz_font_create(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__harfbuzz_font_create_variation:(double)font arg1:(char*)axes
{
    return __EXT_NATIVE__harfbuzz_font_create_variation(font, axes);
}
- (double)__EXT_NATIVE__harfbuzz_font_create_styled:(double)font arg1:(double)bold arg2:(double)slant
{
    return __EXT_NATIVE__harfbuzz_font_create_styled(font, bold, slant);
}
- (double)__EXT_NATIVE__harfbuzz_font_destroy:(double)font
{
    return __EXT_NATIVE__harfbuzz_font_destroy(font);
}
- (double)__EXT_NATIVE__harfbuzz_font_exists:(double)font
{
    return __EXT_NATIVE__harfbuzz_font_exists(font);
}
- (double)__EXT_NATIVE__harfbuzz_font_get_info:(double)font arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__harfbuzz_font_get_info(font, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE____harfbuzz_font_axes:(double)font
{
    return __EXT_NATIVE____harfbuzz_font_axes(font);
}
- (double)__EXT_NATIVE__harfbuzz_font_add_fallback:(double)font arg1:(double)fallback arg2:(char*)scripts
{
    return __EXT_NATIVE__harfbuzz_font_add_fallback(font, fallback, scripts);
}
- (double)__EXT_NATIVE__harfbuzz_font_clear_fallbacks:(double)font
{
    return __EXT_NATIVE__harfbuzz_font_clear_fallbacks(font);
}
- (double)__EXT_NATIVE__harfbuzz_font_set_features:(double)font arg1:(char*)features
{
    return __EXT_NATIVE__harfbuzz_font_set_features(font, features);
}
- (char*)__EXT_NATIVE__harfbuzz_font_get_missing:(double)font arg1:(char*)text
{
    return __EXT_NATIVE__harfbuzz_font_get_missing(font, text);
}
- (double)__EXT_NATIVE____harfbuzz_text_breaks:(char*)text arg1:(double)kind arg2:(char*)language
{
    return __EXT_NATIVE____harfbuzz_text_breaks(text, kind, language);
}
- (double)__EXT_NATIVE__harfbuzz_text_is_right_to_left:(char*)text
{
    return __EXT_NATIVE__harfbuzz_text_is_right_to_left(text);
}
- (double)__EXT_NATIVE__harfbuzz_words_add:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__harfbuzz_words_add(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____harfbuzz_shape:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____harfbuzz_shape(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__harfbuzz_layout_create:(double)font arg1:(double)size arg2:(char*)text
{
    return __EXT_NATIVE__harfbuzz_layout_create(font, size, text);
}
- (double)__EXT_NATIVE__harfbuzz_layout_destroy:(double)layout
{
    return __EXT_NATIVE__harfbuzz_layout_destroy(layout);
}
- (double)__EXT_NATIVE__harfbuzz_layout_exists:(double)layout
{
    return __EXT_NATIVE__harfbuzz_layout_exists(layout);
}
- (double)__EXT_NATIVE__harfbuzz_layout_set_text:(double)layout arg1:(char*)text
{
    return __EXT_NATIVE__harfbuzz_layout_set_text(layout, text);
}
- (double)__EXT_NATIVE__harfbuzz_layout_set_option:(double)layout arg1:(double)option arg2:(double)value
{
    return __EXT_NATIVE__harfbuzz_layout_set_option(layout, option, value);
}
- (double)__EXT_NATIVE__harfbuzz_layout_get_option:(double)layout arg1:(double)option
{
    return __EXT_NATIVE__harfbuzz_layout_get_option(layout, option);
}
- (double)__EXT_NATIVE__harfbuzz_layout_set_language:(double)layout arg1:(char*)language
{
    return __EXT_NATIVE__harfbuzz_layout_set_language(layout, language);
}
- (double)__EXT_NATIVE__harfbuzz_layout_span:(double)layout arg1:(double)first arg2:(double)last arg3:(double)what arg4:(double)value
{
    return __EXT_NATIVE__harfbuzz_layout_span(layout, first, last, what, value);
}
- (double)__EXT_NATIVE__harfbuzz_layout_span_features:(double)layout arg1:(double)first arg2:(double)last arg3:(char*)features
{
    return __EXT_NATIVE__harfbuzz_layout_span_features(layout, first, last, features);
}
- (double)__EXT_NATIVE__harfbuzz_layout_clear_spans:(double)layout
{
    return __EXT_NATIVE__harfbuzz_layout_clear_spans(layout);
}
- (double)__EXT_NATIVE__harfbuzz_layout_get_size:(double)layout arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__harfbuzz_layout_get_size(layout, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE____harfbuzz_layout_lines:(double)layout
{
    return __EXT_NATIVE____harfbuzz_layout_lines(layout);
}
- (double)__EXT_NATIVE____harfbuzz_layout_glyphs:(double)layout
{
    return __EXT_NATIVE____harfbuzz_layout_glyphs(layout);
}
- (double)__EXT_NATIVE__harfbuzz_layout_get_caret:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__harfbuzz_layout_get_caret(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__harfbuzz_layout_hit:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__harfbuzz_layout_hit(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__harfbuzz_layout_move_caret:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__harfbuzz_layout_move_caret(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE____harfbuzz_layout_selection:(double)layout arg1:(double)first arg2:(double)last
{
    return __EXT_NATIVE____harfbuzz_layout_selection(layout, first, last);
}
- (double)__EXT_NATIVE__harfbuzz_atlas_configure:(double)page_size arg1:(double)max_pages
{
    return __EXT_NATIVE__harfbuzz_atlas_configure(page_size, max_pages);
}
- (double)__EXT_NATIVE__harfbuzz_atlas_clear
{
    return __EXT_NATIVE__harfbuzz_atlas_clear();
}
- (double)__EXT_NATIVE__harfbuzz_atlas_get_info:(char*)__ret_buffer arg1:(double)__ret_buffer_length
{
    return __EXT_NATIVE__harfbuzz_atlas_get_info(__ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__harfbuzz_preload:(double)font arg1:(double)size arg2:(char*)text
{
    return __EXT_NATIVE__harfbuzz_preload(font, size, text);
}
- (double)__EXT_NATIVE____harfbuzz_mesh_prepare:(double)layout arg1:(double)scale
{
    return __EXT_NATIVE____harfbuzz_mesh_prepare(layout, scale);
}
- (double)__EXT_NATIVE____harfbuzz_mesh_get:(double)layout
{
    return __EXT_NATIVE____harfbuzz_mesh_get(layout);
}
- (double)__EXT_NATIVE____harfbuzz_atlas_next
{
    return __EXT_NATIVE____harfbuzz_atlas_next();
}
- (double)__EXT_NATIVE____harfbuzz_atlas_lost:(double)page
{
    return __EXT_NATIVE____harfbuzz_atlas_lost(page);
}
- (double)__EXT_NATIVE__GMHarfBuzz_invocation_handler:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMHarfBuzz_invocation_handler(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__GMHarfBuzz_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMHarfBuzz_queue_buffer(__arg_buffer, __arg_buffer_length);
}
@end

