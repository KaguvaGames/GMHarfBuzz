// GMHarfBuzz_Tools: text in every writing system, drawn like GameMaker's own. Plain GML over the extension's functions.
//
// The short way:
//     font = harfbuzz_font_add("fonts/notosans.ttf");                     // Create event: an included file
//     harfbuzz_font_add_fallback(font, harfbuzz_font_add("fonts/notonaskharabic.ttf"), "Arab");
//
//     harfbuzz_draw_set_font(font, 32);                                   // Draw event
//     harfbuzz_draw_text(40, 40, "Hello, שלום, नमस्ते, สวัสดี, こんにちは");
//
// draw_set_color, draw_set_alpha, draw_set_halign and draw_set_valign work as with draw_text. Texts that are drawn again are kept, so only
// the first frame costs something. Copy this script together with the shader shd_harfbuzz.

// ---------------------------------------------------------------------------------------------------------------------
// Fonts
// ---------------------------------------------------------------------------------------------------------------------

/// @desc Loads a .ttf, .otf, .ttc or .otc from an included file or the save folder. 0 = it failed, harfbuzz_last_error() says why
/// @param {String} file  in lower case: iPhones and Linux need it
/// @param {Real} [face]  which font of a collection (.ttc)
/// @returns {Real} the font
function harfbuzz_font_add(_file, _face = 0)
{
    var _b = file_exists(_file) ? buffer_load(_file) : -1;
    if (!buffer_exists(_b))
    {
        show_debug_message($"GMHarfBuzz: there is no file {_file}");
        return 0;
    }
    var _font = harfbuzz_font_create(_b, 0, buffer_get_size(_b), _face);
    if (_font == 0) show_debug_message($"GMHarfBuzz: {_file}: {harfbuzz_last_error()}");
    buffer_delete(_b);
    return _font;
}

/// @desc Loads a .hbwords file, so that lines of Thai, Khmer, Burmese or Lao break between words. For all fonts
/// @param {String} file
/// @returns {Bool}
function harfbuzz_words_load(_file)
{
    var _b = file_exists(_file) ? buffer_load(_file) : -1;
    if (!buffer_exists(_b)) return false;
    var _good = harfbuzz_words_add(_b, 0, buffer_get_size(_b)) == HarfbuzzError.Ok;
    buffer_delete(_b);
    return _good;
}

/// @desc What can be changed in a variable font: an array of { tag, name, lowest, standard, highest }. Empty for other fonts
/// @param {Real} font
/// @returns {Array<Struct>}
function harfbuzz_font_get_axes(_font)
{
    var _out = [], _size = __harfbuzz_answer(__harfbuzz_font_axes(_font)), _b = __harfbuzz().answer;
    while (buffer_tell(_b) < _size)
    {
        // one after the other: a struct's values are worked out from the last to the first
        var _axis = { tag: "", name: "", lowest: 0, standard: 0, highest: 0 };
        _axis.tag = buffer_read(_b, buffer_string);
        _axis.name = buffer_read(_b, buffer_string);
        _axis.lowest = buffer_read(_b, buffer_f32);
        _axis.standard = buffer_read(_b, buffer_f32);
        _axis.highest = buffer_read(_b, buffer_f32);
        array_push(_out, _axis);
    }
    return _out;
}

// ---------------------------------------------------------------------------------------------------------------------
// Drawing, as with draw_text
// ---------------------------------------------------------------------------------------------------------------------

/// @desc The font for harfbuzz_draw_text and harfbuzz_string_width
/// @param {Real} font
/// @param {Real} size  pixels per em, as in CSS
function harfbuzz_draw_set_font(_font, _size)
{
    var _h = __harfbuzz();
    if (_h.font == _font && _h.size == _size) return;
    _h.font = _font;
    _h.size = _size;
    _h.texts = undefined;
}

/// @returns {Real}
function harfbuzz_draw_get_font() { return __harfbuzz().font; }

/// @returns {Real}
function harfbuzz_draw_get_size() { return __harfbuzz().size; }

/// @desc An outline around all letters drawn from now on. width 0 = none
/// @param {Real} width  pixels, up to a sixth of the font's size
/// @param {Constant.Color} [color]
/// @param {Real} [alpha]
function harfbuzz_draw_set_outline(_width, _color = c_black, _alpha = 1)
{
    var _h = __harfbuzz();
    if (_h.outline == _width && _h.outline_color == _color && _h.outline_alpha == _alpha) return;
    _h.outline = _width;
    _h.outline_color = _color;
    _h.outline_alpha = _alpha;
    _h.texts = undefined;
}

/// @desc A shadow under all letters drawn from now on. alpha 0 = none
/// @param {Real} x
/// @param {Real} y
/// @param {Real} [blur]  pixels, up to a sixth of the font's size
/// @param {Constant.Color} [color]
/// @param {Real} [alpha]
function harfbuzz_draw_set_shadow(_x, _y, _blur = 0, _color = c_black, _alpha = 0.6)
{
    var _h = __harfbuzz();
    if (_h.shadow_x == _x && _h.shadow_y == _y && _h.shadow_blur == _blur && _h.shadow_color == _color && _h.shadow_alpha == _alpha) return;
    _h.shadow_x = _x;
    _h.shadow_y = _y;
    _h.shadow_blur = _blur;
    _h.shadow_color = _color;
    _h.shadow_alpha = _alpha;
    _h.texts = undefined;
}

/// @desc The language of the texts ("ja", "zh-Hans", "ur"): some fonts have other shapes for each. "" = unknown
/// @param {String} language
/// @param {Enum.HarfbuzzDirection} [direction]  RightToLeft for an Arabic or Hebrew game, where a line may begin with a number or an English word
function harfbuzz_draw_set_language(_language, _direction = HarfbuzzDirection.Auto)
{
    var _h = __harfbuzz();
    if (_h.language == _language && _h.direction == _direction) return;
    _h.language = _language;
    _h.direction = _direction;
    _h.texts = undefined;
}

/// @param {Real} x
/// @param {Real} y
/// @param {String} text
function harfbuzz_draw_text(_x, _y, _text)
{
    __harfbuzz_draw(_x, _y, _text, -1, -1, 1, 1, 0);
}

/// @param {Real} x
/// @param {Real} y
/// @param {String} text
/// @param {Real} sep  pixels from line to line, -1 = what the font says
/// @param {Real} w  lines break at this width, -1 = only at "\n"
function harfbuzz_draw_text_ext(_x, _y, _text, _sep, _w)
{
    __harfbuzz_draw(_x, _y, _text, _sep, _w, 1, 1, 0);
}

/// @param {Real} x
/// @param {Real} y
/// @param {String} text
/// @param {Real} xscale
/// @param {Real} yscale
/// @param {Real} angle
function harfbuzz_draw_text_transformed(_x, _y, _text, _xscale, _yscale, _angle)
{
    __harfbuzz_draw(_x, _y, _text, -1, -1, _xscale, _yscale, _angle);
}

/// @param {Real} x
/// @param {Real} y
/// @param {String} text
/// @param {Real} sep
/// @param {Real} w
/// @param {Real} xscale
/// @param {Real} yscale
/// @param {Real} angle
function harfbuzz_draw_text_ext_transformed(_x, _y, _text, _sep, _w, _xscale, _yscale, _angle)
{
    __harfbuzz_draw(_x, _y, _text, _sep, _w, _xscale, _yscale, _angle);
}

/// @param {String} text
/// @returns {Real}
function harfbuzz_string_width(_text) { return __harfbuzz_text(_text, -1, -1).width; }

/// @param {String} text
/// @returns {Real}
function harfbuzz_string_height(_text) { return __harfbuzz_text(_text, -1, -1).height; }

/// @param {String} text
/// @param {Real} sep
/// @param {Real} w
/// @returns {Real}
function harfbuzz_string_width_ext(_text, _sep, _w) { return __harfbuzz_text(_text, _sep, _w).width; }

/// @param {String} text
/// @param {Real} sep
/// @param {Real} w
/// @returns {Real}
function harfbuzz_string_height_ext(_text, _sep, _w) { return __harfbuzz_text(_text, _sep, _w).height; }

// ---------------------------------------------------------------------------------------------------------------------
// Layouts of your own: styles, carets, texts that write themselves
// ---------------------------------------------------------------------------------------------------------------------

/// @desc Draws a layout with its top left corner at x, y
/// @param {Real} layout
/// @param {Real} x
/// @param {Real} y
/// @param {Real} [xscale]
/// @param {Real} [yscale]
/// @param {Real} [angle]
/// @param {Constant.Color} [color]  for the parts without a colour of their own
/// @param {Real} [alpha]
/// @param {Real} [letters]  how many characters to show, for a text that writes itself. -1 = all
function harfbuzz_layout_draw(_layout, _x, _y, _xscale = 1, _yscale = 1, _angle = 0, _color = draw_get_color(), _alpha = draw_get_alpha(), _letters = -1)
{
    var _h = __harfbuzz(), _mesh = _h.meshes[? _layout];
    if (_mesh == undefined)
    {
        if (!harfbuzz_layout_exists(_layout)) return;
        _mesh = new __HarfbuzzMesh(_layout);
        _h.meshes[? _layout] = _mesh;
    }
    __harfbuzz_sweep(_h);
    _mesh.used = current_time;
    _mesh.stamp = -1; // it may have changed
    __harfbuzz_submit(_h, _mesh, _x, _y, 0, 0, _xscale, _yscale, _angle, _color, _alpha, _letters);
}

/// @desc The lines: an array of { first, last, right_to_left, left, top, width, height, baseline }. Characters from first up to last
/// @param {Real} layout
/// @returns {Array<Struct>}
function harfbuzz_layout_get_lines(_layout)
{
    var _n = __harfbuzz_answer(__harfbuzz_layout_lines(_layout)) div 32, _b = __harfbuzz().answer, _out = array_create(_n);
    for (var _i = 0; _i < _n; _i++)
    {
        var _p = _i * 32;
        _out[_i] = {
            first: buffer_peek(_b, _p, buffer_s32), last: buffer_peek(_b, _p + 4, buffer_s32), right_to_left: buffer_peek(_b, _p + 8, buffer_s32) != 0,
            left: buffer_peek(_b, _p + 12, buffer_f32), top: buffer_peek(_b, _p + 16, buffer_f32), width: buffer_peek(_b, _p + 20, buffer_f32),
            height: buffer_peek(_b, _p + 24, buffer_f32), baseline: buffer_peek(_b, _p + 28, buffer_f32)
        };
    }
    return _out;
}

/// @desc The glyphs: an array of { glyph, font, cluster, line, left, baseline, advance }. cluster: the first character it shows
/// @param {Real} layout
/// @returns {Array<Struct>}
function harfbuzz_layout_get_glyphs(_layout)
{
    var _n = __harfbuzz_answer(__harfbuzz_layout_glyphs(_layout)) div 28, _b = __harfbuzz().answer, _out = array_create(_n);
    for (var _i = 0; _i < _n; _i++)
    {
        var _p = _i * 28;
        _out[_i] = {
            glyph: buffer_peek(_b, _p, buffer_s32), font: buffer_peek(_b, _p + 4, buffer_s32), cluster: buffer_peek(_b, _p + 8, buffer_s32), line: buffer_peek(_b, _p + 12, buffer_s32),
            left: buffer_peek(_b, _p + 16, buffer_f32), baseline: buffer_peek(_b, _p + 20, buffer_f32), advance: buffer_peek(_b, _p + 24, buffer_f32)
        };
    }
    return _out;
}

/// @desc What to fill behind selected characters: an array of [left, top, right, bottom], several where directions mix
/// @param {Real} layout
/// @param {Real} first
/// @param {Real} last
/// @returns {Array<Array<Real>>}
function harfbuzz_layout_get_selection(_layout, _first, _last)
{
    var _n = __harfbuzz_answer(__harfbuzz_layout_selection(_layout, _first, _last)) div 16, _b = __harfbuzz().answer, _out = array_create(_n);
    for (var _i = 0; _i < _n; _i++)
    {
        var _p = _i * 16;
        _out[_i] = [buffer_peek(_b, _p, buffer_f32), buffer_peek(_b, _p + 4, buffer_f32), buffer_peek(_b, _p + 8, buffer_f32), buffer_peek(_b, _p + 12, buffer_f32)];
    }
    return _out;
}

/// @desc Where letters, words or lines can end: an array of places, each the number of characters before it
/// @param {String} text
/// @param {Enum.HarfbuzzBreak} kind
/// @param {String} [language]
/// @returns {Array<Real>}
function harfbuzz_text_get_breaks(_text, _kind, _language = "")
{
    var _n = __harfbuzz_answer(__harfbuzz_text_breaks(_text, _kind, _language)) div 4, _b = __harfbuzz().answer, _out = array_create(_n);
    for (var _i = 0; _i < _n; _i++) _out[_i] = buffer_peek(_b, _i * 4, buffer_s32);
    return _out;
}

/// @desc What HarfBuzz makes of one run of text, in font units: an array of { glyph, cluster, x_offset, y_offset, x_advance, y_advance },
///       left to right. No fallback fonts, no line breaks
/// @param {Real} font
/// @param {String} text
/// @param {Enum.HarfbuzzDirection} [direction]
/// @param {String} [script]  ISO 15924, such as "Arab". "" = guessed
/// @param {String} [language]
/// @param {String} [features]
/// @returns {Array<Struct>}
function harfbuzz_shape(_font, _text, _direction = HarfbuzzDirection.Auto, _script = "", _language = "", _features = "")
{
    var _n = __harfbuzz_answer(__harfbuzz_shape(_font, _text, _direction, _script, _language, _features)) div 24, _b = __harfbuzz().answer, _out = array_create(_n);
    for (var _i = 0; _i < _n; _i++)
    {
        var _p = _i * 24;
        _out[_i] = {
            glyph: buffer_peek(_b, _p, buffer_s32), cluster: buffer_peek(_b, _p + 4, buffer_s32), x_offset: buffer_peek(_b, _p + 8, buffer_f32),
            y_offset: buffer_peek(_b, _p + 12, buffer_f32), x_advance: buffer_peek(_b, _p + 16, buffer_f32), y_advance: buffer_peek(_b, _p + 20, buffer_f32)
        };
    }
    return _out;
}

/// @desc Frees what these functions keep (texts, vertex buffers, texture pages). It comes back by itself when something is drawn
function harfbuzz_draw_free()
{
    var _h = __harfbuzz();
    __harfbuzz_sweep(_h, true);
    for (var _i = 0; _i < array_length(_h.pages); _i++) if (_h.pages[_i] != -1 && surface_exists(_h.pages[_i])) surface_free(_h.pages[_i]);
    _h.pages = [];
    if (_h.stage != -1 && surface_exists(_h.stage)) surface_free(_h.stage);
    _h.stage = -1;
}

// ---------------------------------------------------------------------------------------------------------------------
// The plumbing
// ---------------------------------------------------------------------------------------------------------------------

/// @ignore
function __harfbuzz()
{
    static _h = undefined;
    if (_h != undefined) return _h;
    vertex_format_begin();
    vertex_format_add_position_3d();
    vertex_format_add_texcoord();
    vertex_format_add_color();
    vertex_format_add_custom(vertex_type_float4, vertex_usage_texcoord);
    _h = {
        font: 0, size: 16, language: "", direction: HarfbuzzDirection.Auto, outline: 0, outline_color: c_black, outline_alpha: 1, shadow_x: 0, shadow_y: 0, shadow_blur: 0, shadow_color: c_black, shadow_alpha: 0,
        styles: ds_map_create(), // style -> map of text -> __HarfbuzzMesh
        texts: undefined, texts_align: -1, texts_sep: 0, texts_w: 0, // the map for the style in use
        meshes: ds_map_create(), // layouts of the game -> __HarfbuzzMesh
        pages: [], stage: -1, answer: buffer_create(4096, buffer_grow, 1), format: vertex_format_end(),
        stamp: 0,                // grows when pages change
        swept: current_time,
        u_scale: shader_get_uniform(shd_harfbuzz, "u_hb_scale"), u_tint: shader_get_uniform(shd_harfbuzz, "u_hb_tint"), u_letters: shader_get_uniform(shd_harfbuzz, "u_hb_letters")
    };
    return _h;
}

/// @ignore Brings the bytes that wait into __harfbuzz().answer. Returns how many
function __harfbuzz_answer(_size)
{
    var _b = __harfbuzz().answer;
    if (_size > 0)
    {
        if (buffer_get_size(_b) < _size) buffer_resize(_b, _size * 1.5);
        _size = __harfbuzz_result_read(_b, 0);
        if (os_browser != browser_not_a_browser) buffer_set_used_size(_b, max(0, _size)); // HTML5 reads no further than GML wrote
    }
    buffer_seek(_b, buffer_seek_start, 0);
    return max(0, _size);
}

/// @ignore A layout and its triangles
function __HarfbuzzMesh(_layout, _own = false) constructor
{
    layout = _layout;
    own = _own;       // harfbuzz_draw_text made it
    width = 0;
    height = 0;
    used = current_time;
    checked = -1000;
    stamp = -1;
    scale = 0;
    version = 0;
    vertices = -1;
    batches = [];     // page, first, count ...
    frozen = false;

    static measure = function()
    {
        var _s = harfbuzz_layout_get_size(layout);
        width = _s.width;
        height = _s.height;
    }
    static free = function()
    {
        if (vertices != -1) vertex_delete_buffer(vertices);
        vertices = -1;
        if (own) harfbuzz_layout_destroy(layout);
    }
}

/// @ignore The kept layout for a text in the current font, alignment and style
function __harfbuzz_text(_text, _sep, _w)
{
    var _h = __harfbuzz(), _align = draw_get_halign();
    if (!is_string(_text)) _text = string(_text);
    if (_h.texts == undefined || _h.texts_align != _align || _h.texts_sep != _sep || _h.texts_w != _w)
    {
        _h.texts_align = _align;
        _h.texts_sep = _sep;
        _h.texts_w = _w;
        var _key = $"{_h.font} {_h.size} {_align} {_sep} {_w} {_h.outline} {_h.outline_color} {_h.outline_alpha} {_h.shadow_x} {_h.shadow_y} {_h.shadow_blur} {_h.shadow_color} {_h.shadow_alpha} {_h.language} {_h.direction}";
        _h.texts = _h.styles[? _key];
        if (_h.texts == undefined)
        {
            _h.texts = ds_map_create();
            _h.styles[? _key] = _h.texts;
        }
    }
    var _mesh = _h.texts[? _text];
    if (_mesh == undefined)
    {
        var _layout = harfbuzz_layout_create(_h.font, _h.size, _text);
        harfbuzz_layout_set_option(_layout, HarfbuzzOption.Align, _align == fa_center ? HarfbuzzAlign.Center : (_align == fa_right ? HarfbuzzAlign.Right : HarfbuzzAlign.Left));
        if (_w >= 0) harfbuzz_layout_set_option(_layout, HarfbuzzOption.Width, max(1, _w));
        if (_sep >= 0) harfbuzz_layout_set_option(_layout, HarfbuzzOption.LineHeight, _sep);
        if (_h.language != "") harfbuzz_layout_set_language(_layout, _h.language);
        if (_h.direction != HarfbuzzDirection.Auto) harfbuzz_layout_set_option(_layout, HarfbuzzOption.Direction, _h.direction);
        if (_h.outline > 0)
        {
            harfbuzz_layout_span(_layout, 0, -1, HarfbuzzSpan.OutlineWidth, _h.outline);
            harfbuzz_layout_span(_layout, 0, -1, HarfbuzzSpan.OutlineColor, _h.outline_color);
            harfbuzz_layout_span(_layout, 0, -1, HarfbuzzSpan.OutlineAlpha, _h.outline_alpha);
        }
        if (_h.shadow_alpha > 0)
        {
            harfbuzz_layout_span(_layout, 0, -1, HarfbuzzSpan.ShadowX, _h.shadow_x);
            harfbuzz_layout_span(_layout, 0, -1, HarfbuzzSpan.ShadowY, _h.shadow_y);
            harfbuzz_layout_span(_layout, 0, -1, HarfbuzzSpan.ShadowBlur, _h.shadow_blur);
            harfbuzz_layout_span(_layout, 0, -1, HarfbuzzSpan.ShadowColor, _h.shadow_color);
            harfbuzz_layout_span(_layout, 0, -1, HarfbuzzSpan.ShadowAlpha, _h.shadow_alpha);
        }
        _mesh = new __HarfbuzzMesh(_layout, true);
        _mesh.measure();
        _h.texts[? _text] = _mesh;
    }
    else if (current_time - _mesh.used > 500) _mesh.measure(); // the font may have got a fallback since
    _mesh.used = current_time;
    return _mesh;
}

/// @ignore
function __harfbuzz_draw(_x, _y, _text, _sep, _w, _xscale, _yscale, _angle)
{
    var _h = __harfbuzz();
    __harfbuzz_sweep(_h);
    var _mesh = __harfbuzz_text(_text, _sep, _w), _left = 0, _top = 0, _box = _w >= 0 ? max(1, _w) : _mesh.width;
    if (_mesh.layout == 0) return;
    switch (_h.texts_align)
    {
        case fa_center: _left = -_box / 2; break;
        case fa_right: _left = -_box; break;
    }
    switch (draw_get_valign())
    {
        case fa_middle: _top = -_mesh.height / 2; break;
        case fa_bottom: _top = -_mesh.height; break;
    }
    __harfbuzz_submit(_h, _mesh, _x, _y, _left, _top, _xscale, _yscale, _angle, draw_get_color(), draw_get_alpha(), -1);
}

/// @ignore How many pixels one unit of the room has at x, y, for sharp edges
function __harfbuzz_pixels(_m, _x, _y)
{
    var _target = surface_get_target(), _w, _hh;
    if (_target != -1 && surface_exists(_target))
    {
        _w = surface_get_width(_target);
        _hh = surface_get_height(_target);
        if (view_enabled && event_type == ev_draw && event_number == ev_draw_normal && _target == application_surface && view_visible[view_current])
        {
            _w = view_wport[view_current];
            _hh = view_hport[view_current];
        }
    }
    else
    {
        _w = window_get_width();
        _hh = window_get_height();
    }
    var _depth = abs(_x * _m[3] + _y * _m[7] + _m[15]);
    if (_depth < 0.000001 || _w <= 0) return 1;
    var _a = point_distance(0, 0, _m[0] * _w, _m[1] * _hh), _b = point_distance(0, 0, _m[4] * _w, _m[5] * _hh);
    return sqrt(_a * _b) / 2 / _depth;
}

/// @ignore
function __harfbuzz_submit(_h, _mesh, _x, _y, _left, _top, _xscale, _yscale, _angle, _color, _alpha, _letters)
{
    if (_alpha <= 0 || _xscale == 0 || _yscale == 0) return;
    var _world = matrix_get(matrix_world), _scale = sqrt(abs(_xscale * _yscale));
    _scale *= __harfbuzz_pixels(matrix_multiply(matrix_multiply(_world, matrix_get(matrix_view)), matrix_get(matrix_projection)), _x, _y);

    // Its triangles are asked for again when a page changed, when it is drawn larger or smaller, and twice a second
    if (_mesh.stamp != _h.stamp || _mesh.scale != _scale || current_time - _mesh.checked > 500)
    {
        var _version = __harfbuzz_mesh_prepare(_mesh.layout, _scale);
        if (_version == 0) return;
        _mesh.checked = current_time;
        _mesh.scale = _scale;
        if (_version != _mesh.version)
        {
            _mesh.version = _version;
            __harfbuzz_fetch(_h, _mesh);
            if (__harfbuzz_pages(_h)) _h.stamp++;
        }
        _mesh.stamp = _h.stamp;
    }
    else if (!_mesh.frozen && _mesh.vertices != -1)
    {
        // Drawn a second time without a change: worth a place in the graphics card
        vertex_freeze(_mesh.vertices);
        _mesh.frozen = true;
    }
    if (_mesh.vertices == -1) return;

    var _batches = _mesh.batches, _n = array_length(_batches), _lost = false;
    for (var _i = 0; _i < _n; _i += 3)
    {
        var _page = _batches[_i];
        if (_page >= 0 && (_page >= array_length(_h.pages) || !surface_exists(_h.pages[_page]))) { __harfbuzz_atlas_lost(_page); _lost = true; }
    }
    if (_lost) __harfbuzz_pages(_h);

    var _shader = shader_current(), _filter = gpu_get_tex_filter();
    matrix_set(matrix_world, matrix_multiply(matrix_multiply(matrix_build(_left, _top, 0, 0, 0, 0, 1, 1, 1), matrix_build(_x, _y, 0, 0, 0, _angle, _xscale, _yscale, 1)), _world));
    shader_set(shd_harfbuzz);
    shader_set_uniform_f(_h.u_scale, _scale);
    shader_set_uniform_f(_h.u_tint, color_get_red(_color) / 255, color_get_green(_color) / 255, color_get_blue(_color) / 255, _alpha);
    shader_set_uniform_f(_h.u_letters, _letters < 0 ? 16777216 : _letters);
    gpu_set_tex_filter(true);
    for (var _i = 0; _i < _n; _i += 3)
    {
        var _texture = _batches[_i] < 0 ? -1 : surface_get_texture(_h.pages[_batches[_i]]);
        if (_n == 3) vertex_submit(_mesh.vertices, pr_trianglelist, _texture);
        else vertex_submit_ext(_mesh.vertices, pr_trianglelist, _texture, _batches[_i + 1], _batches[_i + 2]);
    }
    gpu_set_tex_filter(_filter);
    if (_shader == -1) shader_reset(); else shader_set(_shader);
    matrix_set(matrix_world, _world);
}

/// @ignore The triangles of a mesh, from the extension into a vertex buffer
function __harfbuzz_fetch(_h, _mesh)
{
    if (_mesh.vertices != -1) vertex_delete_buffer(_mesh.vertices);
    _mesh.vertices = -1;
    _mesh.frozen = false;
    _mesh.batches = [];
    var _size = __harfbuzz_answer(__harfbuzz_mesh_get(_mesh.layout)), _b = _h.answer;
    if (_size < 4) return;
    var _n = buffer_peek(_b, 0, buffer_s32) * 3, _head = 4 + _n * 4, _count = (_size - _head) div 40;
    if (_count == 0) return;
    for (var _i = 0; _i < _n; _i++) _mesh.batches[_i] = buffer_peek(_b, 4 + _i * 4, buffer_s32);
    _mesh.vertices = vertex_create_buffer_from_buffer_ext(_b, _h.format, _head, _count);
}

/// @ignore Copies a surface as it is. On HTML5 surface_copy and the built-in shader leave out the texels with an alpha of 0, and here
/// all four channels hold distances
function __harfbuzz_put(_to, _x, _y, _from)
{
    if (os_browser == browser_not_a_browser) { surface_copy(_to, _x, _y, _from); return; }
    var _shader = shader_current(), _world = matrix_get(matrix_world);
    gpu_push_state();
    gpu_set_blendenable(false);
    gpu_set_alphatestenable(false);
    gpu_set_colorwriteenable(true, true, true, true);
    gpu_set_ztestenable(false);
    gpu_set_zwriteenable(false);
    gpu_set_cullmode(cull_noculling);
    gpu_set_tex_filter(false);
    matrix_set(matrix_world, matrix_build_identity());
    surface_set_target(_to);
    shader_set(shd_harfbuzz_copy);
    draw_surface_ext(_from, _x, _y, 1, 1, 0, c_white, 1);
    shader_reset();
    surface_reset_target();
    matrix_set(matrix_world, _world);
    gpu_pop_state();
    if (_shader != -1) shader_set(_shader);
}

/// @ignore Brings new letters onto the texture pages. Returns whether there were any
function __harfbuzz_pages(_h)
{
    var _any = false, _size = 0, _web = os_browser != browser_not_a_browser;
    repeat (256)
    {
        var _bytes = __harfbuzz_atlas_next();
        if (_bytes <= 0) break;
        // The pixels, then where they go (HTML5 sets a surface only from offset 0). A browser reads them when it gets to draw,
        // so there each picture has a buffer that nothing else writes to
        var _b = _h.answer;
        if (_web) { _b = buffer_create(_bytes, buffer_fixed, 1); __harfbuzz_result_read(_b, 0); }
        else __harfbuzz_answer(_bytes);
        var _o = _bytes - 20, _page = buffer_peek(_b, _o, buffer_s32), _x = buffer_peek(_b, _o + 4, buffer_s32), _y = buffer_peek(_b, _o + 8, buffer_s32), _w = buffer_peek(_b, _o + 12, buffer_s32), _hh = buffer_peek(_b, _o + 16, buffer_s32);
        if (_size == 0) _size = harfbuzz_atlas_get_info().page_size;
        _any = true;
        while (array_length(_h.pages) <= _page) array_push(_h.pages, -1);
        var _surface = _h.pages[_page], _depth = surface_get_depth_disable();
        surface_depth_disable(true);
        if (_surface != -1 && surface_exists(_surface) && surface_get_width(_surface) != _size) surface_free(_surface);
        if (_surface == -1 || !surface_exists(_surface))
        {
            _h.pages[_page] = surface_create(_size, _size);
            surface_depth_disable(_depth);
            if (_w != _size || _hh != _size)
            {
                // A new surface holds anything: it needs the whole page
                __harfbuzz_atlas_lost(_page);
                if (_web) buffer_delete(_b);
                continue;
            }
        }
        if (_w == _size && _hh == _size) buffer_set_surface(_b, _h.pages[_page], 0);
        else
        {
            if (_h.stage != -1 && surface_exists(_h.stage) && (surface_get_width(_h.stage) != _w || surface_get_height(_h.stage) != _hh)) surface_free(_h.stage);
            if (_h.stage == -1 || !surface_exists(_h.stage)) _h.stage = surface_create(_w, _hh);
            buffer_set_surface(_b, _h.stage, 0);
            __harfbuzz_put(_h.pages[_page], _x, _y, _h.stage);
        }
        surface_depth_disable(_depth);
        if (_web) buffer_delete(_b);
    }
    return _any;
}

/// @ignore Once a second: frees texts that were not drawn for three seconds
function __harfbuzz_sweep(_h, _all = false)
{
    if (!_all && current_time - _h.swept < 1000) return;
    _h.swept = current_time;
    var _before = _all ? current_time + 1 : current_time - 3000;
    var _styles = ds_map_keys_to_array(_h.styles);
    for (var _i = 0; _i < array_length(_styles); _i++)
    {
        var _texts = _h.styles[? _styles[_i]], _names = ds_map_keys_to_array(_texts), _left = array_length(_names);
        for (var _k = array_length(_names) - 1; _k >= 0; _k--)
        {
            var _mesh = _texts[? _names[_k]];
            if (_mesh.used >= _before) continue;
            _mesh.free();
            ds_map_delete(_texts, _names[_k]);
            _left--;
        }
        if (_left > 0) continue;
        ds_map_destroy(_texts);
        ds_map_delete(_h.styles, _styles[_i]);
        _h.texts = undefined;
    }
    var _layouts = ds_map_keys_to_array(_h.meshes);
    for (var _i = 0; _i < array_length(_layouts); _i++)
    {
        var _mesh = _h.meshes[? _layouts[_i]];
        if (!_all && harfbuzz_layout_exists(_layouts[_i])) continue;
        _mesh.free();
        ds_map_delete(_h.meshes, _layouts[_i]);
    }
}

/// @ignore A string in a packed call: its length in bytes, then the string. Put into GMHarfBuzz_API.gml by tools/patch_callbacks_web.py
function __harfbuzz_put_text(_buffer, _text)
{
    if (os_browser == browser_not_a_browser)
    {
        buffer_write(_buffer, buffer_u32, string_byte_length(_text));
        buffer_write(_buffer, buffer_string, _text);
        return;
    }
    // HTML5 writes 6 bytes for an emoji, and string_byte_length counts 4
    var _start = buffer_tell(_buffer);
    buffer_write(_buffer, buffer_u32, 0);
    buffer_write(_buffer, buffer_string, _text);
    buffer_poke(_buffer, _start, buffer_u32, buffer_tell(_buffer) - _start - 5);
}
