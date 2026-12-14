// ##### extgen :: Auto-generated file do not edit!! #####

// #####################################################################
// # Macros
// #####################################################################

// #####################################################################
// # Enums
// #####################################################################

enum HarfbuzzError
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
}

enum HarfbuzzDirection
{
    Auto = 0,
    LeftToRight = 1,
    RightToLeft = 2
}

enum HarfbuzzAlign
{
    Start = 0,
    End = 1,
    Left = 2,
    Center = 3,
    Right = 4,
    Justify = 5
}

enum HarfbuzzWrap
{
    Word = 0,
    Letter = 1,
    None = 2
}

enum HarfbuzzBreak
{
    Letter = 0,
    Word = 1,
    Line = 2
}

enum HarfbuzzOption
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
}

enum HarfbuzzSpan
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
}

enum HarfbuzzMove
{
    Left = 0,
    Right = 1,
    WordLeft = 2,
    WordRight = 3,
    Up = 4,
    Down = 5,
    LineStart = 6,
    LineEnd = 7
}

// #####################################################################
// # Constructors
// #####################################################################

/**
 * @returns {Struct.HarfbuzzFontInfo}
 */
function HarfbuzzFontInfo() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 228890278;

    self.family = undefined;
    self.style = undefined;
    self.units = undefined;
    self.ascender = undefined;
    self.descender = undefined;
    self.line_gap = undefined;
    self.glyphs = undefined;
    self.faces = undefined;
    self.variable = undefined;
    self.has_color = undefined;

}

/**
 * @returns {Struct.HarfbuzzSize}
 */
function HarfbuzzSize() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3623794150;

    self.width = undefined;
    self.height = undefined;
    self.lines = undefined;
    self.missing = undefined;
    self.truncated = undefined;
    self.right_to_left = undefined;

}

/**
 * @returns {Struct.HarfbuzzCaret}
 */
function HarfbuzzCaret() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 31989382;

    self.left = undefined;
    self.top = undefined;
    self.height = undefined;
    self.line = undefined;
    self.right_to_left = undefined;

}

/**
 * @returns {Struct.HarfbuzzHit}
 */
function HarfbuzzHit() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3871361520;

    self.index = undefined;
    self.character = undefined;
    self.after = undefined;

}

/**
 * @returns {Struct.HarfbuzzAtlasInfo}
 */
function HarfbuzzAtlasInfo() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1595116894;

    self.pages = undefined;
    self.page_size = undefined;
    self.max_pages = undefined;
    self.glyphs = undefined;
    self.used = undefined;
    self.evictions = undefined;
    self.bytes = undefined;

}

// #####################################################################
// # Codecs
// #####################################################################

/**
 * @func __HarfbuzzFontInfo_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.HarfbuzzFontInfo} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __HarfbuzzFontInfo_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: family, type: String
        if (!is_string(self.family)) show_error($"{_where} :: self.family expected string", true);
        __harfbuzz_put_text(_buffer, self.family);

        // field: style, type: String
        if (!is_string(self.style)) show_error($"{_where} :: self.style expected string", true);
        __harfbuzz_put_text(_buffer, self.style);

        // field: units, type: Int32
        if (!is_numeric(self.units)) show_error($"{_where} :: self.units expected number", true);
        buffer_write(_buffer, buffer_s32, self.units);

        // field: ascender, type: Float64
        if (!is_numeric(self.ascender)) show_error($"{_where} :: self.ascender expected number", true);
        buffer_write(_buffer, buffer_f64, self.ascender);

        // field: descender, type: Float64
        if (!is_numeric(self.descender)) show_error($"{_where} :: self.descender expected number", true);
        buffer_write(_buffer, buffer_f64, self.descender);

        // field: line_gap, type: Float64
        if (!is_numeric(self.line_gap)) show_error($"{_where} :: self.line_gap expected number", true);
        buffer_write(_buffer, buffer_f64, self.line_gap);

        // field: glyphs, type: Int32
        if (!is_numeric(self.glyphs)) show_error($"{_where} :: self.glyphs expected number", true);
        buffer_write(_buffer, buffer_s32, self.glyphs);

        // field: faces, type: Int32
        if (!is_numeric(self.faces)) show_error($"{_where} :: self.faces expected number", true);
        buffer_write(_buffer, buffer_s32, self.faces);

        // field: variable, type: Bool
        if (!is_bool(self.variable)) show_error($"{_where} :: self.variable expected bool", true);
        buffer_write(_buffer, buffer_bool, self.variable);

        // field: has_color, type: Bool
        if (!is_bool(self.has_color)) show_error($"{_where} :: self.has_color expected bool", true);
        buffer_write(_buffer, buffer_bool, self.has_color);

    }
}

/**
 * @func __HarfbuzzFontInfo_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.HarfbuzzFontInfo}
 * @ignore
 */
function __HarfbuzzFontInfo_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new HarfbuzzFontInfo();
    with (_inst)
    {
        // field: family, type: String
        buffer_read(_buffer, buffer_u32);
        self.family = buffer_read(_buffer, buffer_string);

        // field: style, type: String
        buffer_read(_buffer, buffer_u32);
        self.style = buffer_read(_buffer, buffer_string);

        // field: units, type: Int32
        self.units = buffer_read(_buffer, buffer_s32);

        // field: ascender, type: Float64
        self.ascender = buffer_read(_buffer, buffer_f64);

        // field: descender, type: Float64
        self.descender = buffer_read(_buffer, buffer_f64);

        // field: line_gap, type: Float64
        self.line_gap = buffer_read(_buffer, buffer_f64);

        // field: glyphs, type: Int32
        self.glyphs = buffer_read(_buffer, buffer_s32);

        // field: faces, type: Int32
        self.faces = buffer_read(_buffer, buffer_s32);

        // field: variable, type: Bool
        self.variable = bool(buffer_read(_buffer, buffer_bool));

        // field: has_color, type: Bool
        self.has_color = bool(buffer_read(_buffer, buffer_bool));

    }

    return _inst;
}

/**
 * @func __HarfbuzzSize_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.HarfbuzzSize} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __HarfbuzzSize_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: width, type: Float64
        if (!is_numeric(self.width)) show_error($"{_where} :: self.width expected number", true);
        buffer_write(_buffer, buffer_f64, self.width);

        // field: height, type: Float64
        if (!is_numeric(self.height)) show_error($"{_where} :: self.height expected number", true);
        buffer_write(_buffer, buffer_f64, self.height);

        // field: lines, type: Int32
        if (!is_numeric(self.lines)) show_error($"{_where} :: self.lines expected number", true);
        buffer_write(_buffer, buffer_s32, self.lines);

        // field: missing, type: Int32
        if (!is_numeric(self.missing)) show_error($"{_where} :: self.missing expected number", true);
        buffer_write(_buffer, buffer_s32, self.missing);

        // field: truncated, type: Bool
        if (!is_bool(self.truncated)) show_error($"{_where} :: self.truncated expected bool", true);
        buffer_write(_buffer, buffer_bool, self.truncated);

        // field: right_to_left, type: Bool
        if (!is_bool(self.right_to_left)) show_error($"{_where} :: self.right_to_left expected bool", true);
        buffer_write(_buffer, buffer_bool, self.right_to_left);

    }
}

/**
 * @func __HarfbuzzSize_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.HarfbuzzSize}
 * @ignore
 */
function __HarfbuzzSize_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new HarfbuzzSize();
    with (_inst)
    {
        // field: width, type: Float64
        self.width = buffer_read(_buffer, buffer_f64);

        // field: height, type: Float64
        self.height = buffer_read(_buffer, buffer_f64);

        // field: lines, type: Int32
        self.lines = buffer_read(_buffer, buffer_s32);

        // field: missing, type: Int32
        self.missing = buffer_read(_buffer, buffer_s32);

        // field: truncated, type: Bool
        self.truncated = bool(buffer_read(_buffer, buffer_bool));

        // field: right_to_left, type: Bool
        self.right_to_left = bool(buffer_read(_buffer, buffer_bool));

    }

    return _inst;
}

/**
 * @func __HarfbuzzCaret_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.HarfbuzzCaret} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __HarfbuzzCaret_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: left, type: Float64
        if (!is_numeric(self.left)) show_error($"{_where} :: self.left expected number", true);
        buffer_write(_buffer, buffer_f64, self.left);

        // field: top, type: Float64
        if (!is_numeric(self.top)) show_error($"{_where} :: self.top expected number", true);
        buffer_write(_buffer, buffer_f64, self.top);

        // field: height, type: Float64
        if (!is_numeric(self.height)) show_error($"{_where} :: self.height expected number", true);
        buffer_write(_buffer, buffer_f64, self.height);

        // field: line, type: Int32
        if (!is_numeric(self.line)) show_error($"{_where} :: self.line expected number", true);
        buffer_write(_buffer, buffer_s32, self.line);

        // field: right_to_left, type: Bool
        if (!is_bool(self.right_to_left)) show_error($"{_where} :: self.right_to_left expected bool", true);
        buffer_write(_buffer, buffer_bool, self.right_to_left);

    }
}

/**
 * @func __HarfbuzzCaret_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.HarfbuzzCaret}
 * @ignore
 */
function __HarfbuzzCaret_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new HarfbuzzCaret();
    with (_inst)
    {
        // field: left, type: Float64
        self.left = buffer_read(_buffer, buffer_f64);

        // field: top, type: Float64
        self.top = buffer_read(_buffer, buffer_f64);

        // field: height, type: Float64
        self.height = buffer_read(_buffer, buffer_f64);

        // field: line, type: Int32
        self.line = buffer_read(_buffer, buffer_s32);

        // field: right_to_left, type: Bool
        self.right_to_left = bool(buffer_read(_buffer, buffer_bool));

    }

    return _inst;
}

/**
 * @func __HarfbuzzHit_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.HarfbuzzHit} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __HarfbuzzHit_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: index, type: Int32
        if (!is_numeric(self.index)) show_error($"{_where} :: self.index expected number", true);
        buffer_write(_buffer, buffer_s32, self.index);

        // field: character, type: Int32
        if (!is_numeric(self.character)) show_error($"{_where} :: self.character expected number", true);
        buffer_write(_buffer, buffer_s32, self.character);

        // field: after, type: Bool
        if (!is_bool(self.after)) show_error($"{_where} :: self.after expected bool", true);
        buffer_write(_buffer, buffer_bool, self.after);

    }
}

/**
 * @func __HarfbuzzHit_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.HarfbuzzHit}
 * @ignore
 */
function __HarfbuzzHit_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new HarfbuzzHit();
    with (_inst)
    {
        // field: index, type: Int32
        self.index = buffer_read(_buffer, buffer_s32);

        // field: character, type: Int32
        self.character = buffer_read(_buffer, buffer_s32);

        // field: after, type: Bool
        self.after = bool(buffer_read(_buffer, buffer_bool));

    }

    return _inst;
}

/**
 * @func __HarfbuzzAtlasInfo_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.HarfbuzzAtlasInfo} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __HarfbuzzAtlasInfo_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: pages, type: Int32
        if (!is_numeric(self.pages)) show_error($"{_where} :: self.pages expected number", true);
        buffer_write(_buffer, buffer_s32, self.pages);

        // field: page_size, type: Int32
        if (!is_numeric(self.page_size)) show_error($"{_where} :: self.page_size expected number", true);
        buffer_write(_buffer, buffer_s32, self.page_size);

        // field: max_pages, type: Int32
        if (!is_numeric(self.max_pages)) show_error($"{_where} :: self.max_pages expected number", true);
        buffer_write(_buffer, buffer_s32, self.max_pages);

        // field: glyphs, type: Int32
        if (!is_numeric(self.glyphs)) show_error($"{_where} :: self.glyphs expected number", true);
        buffer_write(_buffer, buffer_s32, self.glyphs);

        // field: used, type: Float64
        if (!is_numeric(self.used)) show_error($"{_where} :: self.used expected number", true);
        buffer_write(_buffer, buffer_f64, self.used);

        // field: evictions, type: Float64
        if (!is_numeric(self.evictions)) show_error($"{_where} :: self.evictions expected number", true);
        buffer_write(_buffer, buffer_f64, self.evictions);

        // field: bytes, type: Float64
        if (!is_numeric(self.bytes)) show_error($"{_where} :: self.bytes expected number", true);
        buffer_write(_buffer, buffer_f64, self.bytes);

    }
}

/**
 * @func __HarfbuzzAtlasInfo_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.HarfbuzzAtlasInfo}
 * @ignore
 */
function __HarfbuzzAtlasInfo_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new HarfbuzzAtlasInfo();
    with (_inst)
    {
        // field: pages, type: Int32
        self.pages = buffer_read(_buffer, buffer_s32);

        // field: page_size, type: Int32
        self.page_size = buffer_read(_buffer, buffer_s32);

        // field: max_pages, type: Int32
        self.max_pages = buffer_read(_buffer, buffer_s32);

        // field: glyphs, type: Int32
        self.glyphs = buffer_read(_buffer, buffer_s32);

        // field: used, type: Float64
        self.used = buffer_read(_buffer, buffer_f64);

        // field: evictions, type: Float64
        self.evictions = buffer_read(_buffer, buffer_f64);

        // field: bytes, type: Float64
        self.bytes = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

// #####################################################################
// # Functions
// #####################################################################

// Skipping function harfbuzz_get_version (no wrapper is required)


// Skipping function harfbuzz_is_ready (no wrapper is required)


/**
 * @param {Function} _callback
 * @returns {Real}
 */
function harfbuzz_on_ready(_callback)
{
    var __available__ = __GMHarfBuzz_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMHarfBuzz_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __harfbuzz_on_ready(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function harfbuzz_last_error (no wrapper is required)


// Skipping function harfbuzz_last_error_code (no wrapper is required)


// Skipping function harfbuzz_shutdown (no wrapper is required)


/**
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function __harfbuzz_result_read(_buffer, _offset)
{
    var __available__ = __GMHarfBuzz_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    __GMHarfBuzz_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));
    var __return_value__ = ____harfbuzz_result_read(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _size
 * @param {Real} _face
 * @returns {Real}
 */
function harfbuzz_font_create(_buffer, _offset, _size, _face)
{
    var __available__ = __GMHarfBuzz_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _size, type: Float64
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _size);

    // param: _face, type: Int32
    if (!is_numeric(_face)) show_error($"{_GMFUNCTION_} :: _face expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _face);

    __GMHarfBuzz_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));
    var __return_value__ = __harfbuzz_font_create(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function harfbuzz_font_create_variation (no wrapper is required)


// Skipping function harfbuzz_font_create_styled (no wrapper is required)


// Skipping function harfbuzz_font_destroy (no wrapper is required)


// Skipping function harfbuzz_font_exists (no wrapper is required)


/**
 * @param {Real} _font
 * @returns {Struct.HarfbuzzFontInfo}
 */
function harfbuzz_font_get_info(_font)
{
    var __available__ = __GMHarfBuzz_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __harfbuzz_font_get_info(_font, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __HarfbuzzFontInfo_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

// Skipping function __harfbuzz_font_axes (no wrapper is required)


// Skipping function harfbuzz_font_add_fallback (no wrapper is required)


// Skipping function harfbuzz_font_clear_fallbacks (no wrapper is required)


// Skipping function harfbuzz_font_set_features (no wrapper is required)


// Skipping function harfbuzz_font_get_missing (no wrapper is required)


// Skipping function __harfbuzz_text_breaks (no wrapper is required)


// Skipping function harfbuzz_text_is_right_to_left (no wrapper is required)


/**
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _size
 * @returns {Real}
 */
function harfbuzz_words_add(_buffer, _offset, _size)
{
    var __available__ = __GMHarfBuzz_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _size, type: Float64
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _size);

    __GMHarfBuzz_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));
    var __return_value__ = __harfbuzz_words_add(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _font
 * @param {String} _text
 * @param {Real} _direction
 * @param {String} _script
 * @param {String} _language
 * @param {String} _features
 * @returns {Real}
 */
function __harfbuzz_shape(_font, _text, _direction, _script, _language, _features)
{
    var __available__ = __GMHarfBuzz_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _font, type: Float64
    if (!is_numeric(_font)) show_error($"{_GMFUNCTION_} :: _font expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _font);

    // param: _text, type: String
    if (!is_string(_text)) show_error($"{_GMFUNCTION_} :: _text expected string", true);
    __harfbuzz_put_text(__args_buffer__, _text);

    // param: _direction, type: Int32
    if (!is_numeric(_direction)) show_error($"{_GMFUNCTION_} :: _direction expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _direction);

    // param: _script, type: String
    if (!is_string(_script)) show_error($"{_GMFUNCTION_} :: _script expected string", true);
    __harfbuzz_put_text(__args_buffer__, _script);

    // param: _language, type: String
    if (!is_string(_language)) show_error($"{_GMFUNCTION_} :: _language expected string", true);
    __harfbuzz_put_text(__args_buffer__, _language);

    // param: _features, type: String
    if (!is_string(_features)) show_error($"{_GMFUNCTION_} :: _features expected string", true);
    __harfbuzz_put_text(__args_buffer__, _features);

    var __return_value__ = ____harfbuzz_shape(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function harfbuzz_layout_create (no wrapper is required)


// Skipping function harfbuzz_layout_destroy (no wrapper is required)


// Skipping function harfbuzz_layout_exists (no wrapper is required)


// Skipping function harfbuzz_layout_set_text (no wrapper is required)


// Skipping function harfbuzz_layout_set_option (no wrapper is required)


// Skipping function harfbuzz_layout_get_option (no wrapper is required)


// Skipping function harfbuzz_layout_set_language (no wrapper is required)


// Skipping function harfbuzz_layout_span (no wrapper is required)


// Skipping function harfbuzz_layout_span_features (no wrapper is required)


// Skipping function harfbuzz_layout_clear_spans (no wrapper is required)


/**
 * @param {Real} _layout
 * @returns {Struct.HarfbuzzSize}
 */
function harfbuzz_layout_get_size(_layout)
{
    var __available__ = __GMHarfBuzz_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __harfbuzz_layout_get_size(_layout, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __HarfbuzzSize_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

// Skipping function __harfbuzz_layout_lines (no wrapper is required)


// Skipping function __harfbuzz_layout_glyphs (no wrapper is required)


/**
 * @param {Real} _layout
 * @param {Real} _index
 * @param {Bool} _after
 * @returns {Struct.HarfbuzzCaret}
 */
function harfbuzz_layout_get_caret(_layout, _index, _after)
{
    var __available__ = __GMHarfBuzz_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _layout, type: Float64
    if (!is_numeric(_layout)) show_error($"{_GMFUNCTION_} :: _layout expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _layout);

    // param: _index, type: Int32
    if (!is_numeric(_index)) show_error($"{_GMFUNCTION_} :: _index expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _index);

    // param: _after, type: Bool
    if (!is_bool(_after)) show_error($"{_GMFUNCTION_} :: _after expected bool", true);
    buffer_write(__args_buffer__, buffer_bool, _after);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __harfbuzz_layout_get_caret(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __HarfbuzzCaret_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

/**
 * @param {Real} _layout
 * @param {Real} _x
 * @param {Real} _y
 * @returns {Struct.HarfbuzzHit}
 */
function harfbuzz_layout_hit(_layout, _x, _y)
{
    var __available__ = __GMHarfBuzz_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _layout, type: Float64
    if (!is_numeric(_layout)) show_error($"{_GMFUNCTION_} :: _layout expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _layout);

    // param: _x, type: Float64
    if (!is_numeric(_x)) show_error($"{_GMFUNCTION_} :: _x expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _x);

    // param: _y, type: Float64
    if (!is_numeric(_y)) show_error($"{_GMFUNCTION_} :: _y expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _y);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __harfbuzz_layout_hit(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __HarfbuzzHit_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

/**
 * @param {Real} _layout
 * @param {Real} _index
 * @param {Bool} _after
 * @param {Real} _move
 * @param {Real} _goal_x
 * @returns {Struct.HarfbuzzHit}
 */
function harfbuzz_layout_move_caret(_layout, _index, _after, _move, _goal_x)
{
    var __available__ = __GMHarfBuzz_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _layout, type: Float64
    if (!is_numeric(_layout)) show_error($"{_GMFUNCTION_} :: _layout expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _layout);

    // param: _index, type: Int32
    if (!is_numeric(_index)) show_error($"{_GMFUNCTION_} :: _index expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _index);

    // param: _after, type: Bool
    if (!is_bool(_after)) show_error($"{_GMFUNCTION_} :: _after expected bool", true);
    buffer_write(__args_buffer__, buffer_bool, _after);

    // param: _move, type: Int32
    if (!is_numeric(_move)) show_error($"{_GMFUNCTION_} :: _move expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _move);

    // param: _goal_x, type: Float64
    if (!is_numeric(_goal_x)) show_error($"{_GMFUNCTION_} :: _goal_x expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _goal_x);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __harfbuzz_layout_move_caret(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __HarfbuzzHit_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

// Skipping function __harfbuzz_layout_selection (no wrapper is required)


// Skipping function harfbuzz_atlas_configure (no wrapper is required)


// Skipping function harfbuzz_atlas_clear (no wrapper is required)


/**
 * @returns {Struct.HarfbuzzAtlasInfo}
 */
function harfbuzz_atlas_get_info()
{
    var __available__ = __GMHarfBuzz_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __harfbuzz_atlas_get_info(buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __HarfbuzzAtlasInfo_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

// Skipping function harfbuzz_preload (no wrapper is required)


// Skipping function __harfbuzz_mesh_prepare (no wrapper is required)


// Skipping function __harfbuzz_mesh_get (no wrapper is required)


// Skipping function __harfbuzz_atlas_next (no wrapper is required)


// Skipping function __harfbuzz_atlas_lost (no wrapper is required)


/// @ignore
function __GMHarfBuzz_get_decoders()
{
    static __decoders__ = [
        __HarfbuzzFontInfo_decode,
        __HarfbuzzSize_decode,
        __HarfbuzzCaret_decode,
        __HarfbuzzHit_decode,
        __HarfbuzzAtlasInfo_decode
    ];
    return __decoders__;
}
/// @ignore
function __GMHarfBuzz_get_dispatcher()
{
    static __dispatcher__ = new __GMNativeFunctionDispatcher(function(_buffer, _size) {
        // tools/patch_callbacks_web.py
        var _n = __GMHarfBuzz_invocation_handler(_buffer, _size);
        if (_n > 0 && os_browser != browser_not_a_browser)
        {
            var _b = __ext_core_get_async_buffer(); // writes "undefined" over the first byte
            buffer_set_used_size(_b, _n);
            buffer_poke(_b, 0, buffer_u8, EXT_CORE_GM_TYPE_ARRAY);
        }
        return _n;
    }, __GMHarfBuzz_get_decoders());
    return __dispatcher__;
}
/// @ignore
function __GMHarfBuzz_is_available()
{
    static __available__ = extension_exists("GMHarfBuzz");
    return __available__;
}
// #####################################################################
// # Exports
// #####################################################################

#export HarfbuzzError, HarfbuzzDirection, HarfbuzzAlign, HarfbuzzWrap, HarfbuzzBreak, HarfbuzzOption, HarfbuzzSpan, HarfbuzzMove, HarfbuzzFontInfo, HarfbuzzSize, HarfbuzzCaret, HarfbuzzHit, HarfbuzzAtlasInfo, harfbuzz_on_ready, __harfbuzz_result_read, harfbuzz_font_create, harfbuzz_font_get_info, harfbuzz_words_add, __harfbuzz_shape, harfbuzz_layout_get_size, harfbuzz_layout_get_caret, harfbuzz_layout_hit, harfbuzz_layout_move_caret, harfbuzz_atlas_get_info
