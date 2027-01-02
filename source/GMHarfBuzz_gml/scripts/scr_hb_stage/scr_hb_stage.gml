// What the pages "Joining", "Planet" and "Tree" share: solid letters from any text, small models, a camera with shadows, and film clips.

#macro HB_CELL_W 1024
#macro HB_CELL_H 512

/// A film clip: GMHARFBUZZ_SHOW=<name>[-<keep one picture in N>] writes 60 pictures a second to the folder harfbuzz_show in the save folder
/// (raw RGBA, 1920 x 1080; with -N PNG), and at the end a file "done"
function HbReel(_text) constructor
{
    var _p = string_split(_text, "-");
    name = _p[0];
    every = array_length(_p) > 1 ? real(_p[1]) : 0;
    nr = 0;
    small = -1;
    if (directory_exists("harfbuzz_show")) directory_destroy("harfbuzz_show");
    directory_create("harfbuzz_show");
    static time = function() { return nr / 60; };
    static keep = function(_surface)
    {
        var _name = "harfbuzz_show/" + string_replace_all(string_format(nr, 4, 0), " ", "0");
        nr++;
        if (every > 0 && (nr - 1) mod every > 0) return;
        if (!surface_exists(small)) small = surface_create(1920, 1080);
        surface_set_target(small);
        gpu_set_tex_filter(true);
        gpu_set_blendenable(false);
        draw_surface_stretched(_surface, 0, 0, 1920, 1080);
        gpu_set_blendenable(true);
        gpu_set_tex_filter(false);
        surface_reset_target();
        if (every > 0) { surface_save(small, _name + ".png"); return; }
        var _b = buffer_create(1920 * 1080 * 4, buffer_fixed, 1);
        buffer_get_surface(_b, small, 0);
        buffer_save(_b, _name + ".raw");
        buffer_delete(_b);
    };
    static finish = function()
    {
        var _b = buffer_create(4, buffer_fixed, 1);
        buffer_write(_b, buffer_u32, nr);
        buffer_save(_b, "harfbuzz_show/done");
        buffer_delete(_b);
        show_debug_message("clip done");
        game_end();
    };
}

function hb_ease(_t) { _t = clamp(_t, 0, 1); return _t * _t * (3 - 2 * _t); }
/// From 0 to 1, a little too far, and back
function hb_spring(_t) { return _t <= 0 ? 0 : 1 - exp(-_t * 6) * dcos(_t * 620); }

// -------------------------------------------------------------------------------------------------------------------------- models

function hb_format()
{
    static _f = undefined;
    if (_f == undefined)
    {
        vertex_format_begin();
        vertex_format_add_position_3d();
        vertex_format_add_normal();
        vertex_format_add_color();
        vertex_format_add_texcoord();
        vertex_format_add_custom(vertex_type_float4, vertex_usage_texcoord);
        _f = vertex_format_end();
    }
    return _f;
}

/// Small models made of round shapes
function HbModel() constructor
{
    to = vertex_create_buffer();
    vertex_begin(to, hb_format());
    static point = function(_x, _y, _z, _nx, _ny, _nz, _color, _alpha, _u = 0, _v = 0, _a = 0, _b = 0, _c = 0, _d = 0)
    {
        vertex_position_3d(to, _x, _y, _z);
        vertex_normal(to, _nx, _ny, _nz);
        vertex_color(to, _color, _alpha);
        vertex_texcoord(to, _u, _v);
        vertex_float4(to, _a, _b, _c, _d);
    };
    /// An egg. _color -1: the colour of the one who wears it, a little darker with _shade
    static ball = function(_x, _y, _z, _rx, _ry, _rz, _color, _n = 14, _shade = 255)
    {
        static _order = [0, 1, 2, 2, 1, 3];
        var _alpha = _color < 0 ? 0 : 1, _m = _n div 2, _tint = _color < 0 ? make_color_rgb(_shade, _shade, _shade) : _color;
        for (var _j = 0; _j < _m; _j++) for (var _i = 0; _i < _n; _i++) for (var _k = 0; _k < 6; _k++)
        {
            var _o = _order[_k], _a = (_i + (_o & 1)) * 360 / _n, _b = (_j + (_o >> 1)) * 180 / _m, _nx = dsin(_b) * dcos(_a), _ny = dcos(_b), _nz = dsin(_b) * dsin(_a);
            var _l = sqrt(_nx * _nx / (_rx * _rx) + _ny * _ny / (_ry * _ry) + _nz * _nz / (_rz * _rz));
            point(_x + _nx * _rx, _y + _ny * _ry, _z + _nz * _rz, _nx / _rx / _l, _ny / _ry / _l, _nz / _rz / _l, _tint, _alpha);
        }
        return self;
    };
    /// A branch or a cone from one place to another
    static rod = function(_p, _q, _r1, _r2, _color, _n = 9, _shade = 255)
    {
        static _order = [0, 1, 2, 2, 1, 3];
        var _dx = _q[0] - _p[0], _dy = _q[1] - _p[1], _dz = _q[2] - _p[2], _l = max(0.0001, sqrt(_dx * _dx + _dy * _dy + _dz * _dz));
        _dx /= _l; _dy /= _l; _dz /= _l;
        var _ux = 0, _uy = 0, _uz = 0, _alpha = _color < 0 ? 0 : 1, _tint = _color < 0 ? make_color_rgb(_shade, _shade, _shade) : _color;
        if (abs(_dy) < 0.9) { _ux = -_dz; _uz = _dx; } else { _uy = _dz; _uz = -_dy; }
        var _ul = sqrt(_ux * _ux + _uy * _uy + _uz * _uz);
        _ux /= _ul; _uy /= _ul; _uz /= _ul;
        var _vx = _dy * _uz - _dz * _uy, _vy = _dz * _ux - _dx * _uz, _vz = _dx * _uy - _dy * _ux, _lean = (_r1 - _r2) / _l;
        for (var _i = 0; _i < _n; _i++) for (var _k = 0; _k < 6; _k++)
        {
            var _o = _order[_k], _a = (_i + (_o & 1)) * 360 / _n, _c = dcos(_a), _s = dsin(_a), _r = _o > 1 ? _r2 : _r1, _e = _o > 1 ? _q : _p;
            var _nx = _ux * _c + _vx * _s, _ny = _uy * _c + _vy * _s, _nz = _uz * _c + _vz * _s;
            point(_e[0] + _nx * _r, _e[1] + _ny * _r, _e[2] + _nz * _r, _nx + _dx * _lean, _ny + _dy * _lean, _nz + _dz * _lean, _tint, _alpha);
        }
        return self;
    };
    /// Four places in two rows
    static flat = function(_p, _n, _color = c_white, _uv = [0, 0, 1, 1])
    {
        static _order = [0, 1, 2, 2, 1, 3];
        for (var _k = 0; _k < 6; _k++)
        {
            var _o = _order[_k], _q = _p[_o];
            point(_q[0], _q[1], _q[2], _n[0], _n[1], _n[2], _color, 1, _uv[(_o & 1) * 2], _uv[(_o >> 1) * 2 + 1]);
        }
        return self;
    };
    /// Thin slices, one behind the other, 2 wide, 1 high and 1 deep: the shader cuts a letter out of them
    static slices = function(_n)
    {
        for (var _i = 0; _i < _n; _i++)
        {
            // the nearer ones first: what is behind them needs no light
            var _t = ((_n - 1 - _i) / (_n - 1)) * 2 - 1;
            static _order = [0, 1, 2, 2, 1, 3];
            for (var _k = 0; _k < 6; _k++)
            {
                var _o = _order[_k], _u = _o & 1, _v = _o >> 1;
                point(_u * 2 - 1, 0.5 - _v, _t * 0.5, 0, 0, 1, c_white, 1, _u, _v, _t, 0, 0, -1);
            }
        }
        return self;
    };
    static build = function()
    {
        vertex_end(to);
        vertex_freeze(to);
        return to;
    };
}

// -------------------------------------------------------------------------------------------------------------------------- letters

/// Draws a text for solid letters into a cell, its middle on _x and its baseline on _y. Red: how near the edge is (0.5 = on it), green: the letters.
/// Returns its width
function hb_write(_font, _size, _text, _x, _y, _language = "")
{
    var _layout = harfbuzz_layout_create(_font, _size, _text);
    if (_language != "") harfbuzz_layout_set_language(_layout, _language);
    var _w = harfbuzz_layout_get_size(_layout).width, _base = harfbuzz_layout_get_lines(_layout)[0].baseline;
    harfbuzz_layout_destroy(_layout);
    gpu_push_state();
    gpu_set_blendmode(bm_add);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_color(c_lime);
    draw_set_alpha(1);
    harfbuzz_draw_set_language(_language);
    harfbuzz_draw_set_font(_font, _size);
    harfbuzz_draw_set_shadow(0, 0, _size * 0.06, c_red, 1);
    harfbuzz_draw_text(_x - _w / 2, _y - _base, _text);
    harfbuzz_draw_set_shadow(0, 0, 0, c_black, 0);
    harfbuzz_draw_set_language("");
    draw_set_color(c_white);
    gpu_pop_state();
    return _w;
}

// -------------------------------------------------------------------------------------------------------------------------- camera

function HbStage() constructor
{
    shader = shd_hb_toys;
    at = {};
    map = -1;
    none = -1;
    picture = -1;
    glow = [-1, -1];
    flip = os_type == os_windows && os_browser == browser_not_a_browser ? 1 : -1;
    film = obj_hb_app.reel != undefined;
    shadow_size = film ? 4096 : 2048;
    job_now = 0;
    time = 0;
    casting = false;
    u_map = shader_get_sampler_index(shader, "u_map");
    static set = function(_name, _a, _b = 0, _c = 0, _d = 0)
    {
        if (!variable_struct_exists(at, _name)) at[$ _name] = shader_get_uniform(shader, _name);
        shader_set_uniform_f(at[$ _name], _a, _b, _c, _d);
    };
    static set3 = function(_name, _v)
    {
        if (!variable_struct_exists(at, _name)) at[$ _name] = shader_get_uniform(shader, _name);
        shader_set_uniform_f(at[$ _name], _v[0], _v[1], _v[2]);
    };
    static color = function(_name, _c, _a = 0) { set(_name, color_get_red(_c) / 255, color_get_green(_c) / 255, color_get_blue(_c) / 255, _a); };
    static unit = function(_v)
    {
        var _l = sqrt(_v[0] * _v[0] + _v[1] * _v[1] + _v[2] * _v[2]);
        return [_v[0] / _l, _v[1] / _l, _v[2] / _l];
    };
    static cross = function(_a, _b) { return [_a[1] * _b[2] - _a[2] * _b[1], _a[2] * _b[0] - _a[0] * _b[2], _a[0] * _b[1] - _a[1] * _b[0]]; };
    static canvas = function(_old, _w, _h)
    {
        if (surface_exists(_old) && surface_get_width(_old) != _w) surface_free(_old);
        return surface_exists(_old) ? _old : surface_create(_w, _h);
    };
    static job = function(_nr)
    {
        job_now = _nr;
        set("u_job", _nr, time, casting, 1 / shadow_size);
    };
    /// _sun: { at: what it looks at, to: where it is, size, deep }; _draw(stage): draws everything that has a shadow
    static begin_shadows = function(_sun)
    {
        map = canvas(map, shadow_size, shadow_size);
        gpu_push_state();
        gpu_set_cullmode(cull_noculling);
        gpu_set_ztestenable(true);
        gpu_set_zwriteenable(true);
        gpu_set_blendenable(false);
        gpu_set_tex_filter(true);
        surface_set_target(map);
        draw_clear(c_white);
        shader_set(shader);
        none = canvas(none, 4, 4);
        texture_set_stage(u_map, surface_get_texture(none)); // still the map from the last picture: browsers draw nothing into what is read
        casting = true;
        sun(_sun);
        var _f = unit([-_sun.to[0], -_sun.to[1], -_sun.to[2]]), _r = unit(cross(_f, [0, 1, 0])), _u = cross(_r, _f);
        set("u_eye", _sun.at[0], _sun.at[1], _sun.at[2], 1);
        set3("u_right", _r);
        set3("u_up", _u);
        set3("u_ahead", _f);
        set("u_lens", 1 / _sun.size, flip / _sun.size, 1 / _sun.deep, 0);
        set("u_mirror", 1, time, wind);
    };
    wind = 0;
    static end_shadows = function()
    {
        shader_reset();
        surface_reset_target();
        casting = false;
    };
    static sun = function(_s)
    {
        var _f = unit([-_s.to[0], -_s.to[1], -_s.to[2]]), _r = unit(cross(_f, [0, 1, 0])), _u = cross(_r, _f);
        set3("u_sun_at", _s.at);
        set3("u_sun_right", _r);
        set3("u_sun_up", _u);
        set3("u_sun_ahead", _f);
        set3("u_sun_lens", [1 / _s.size, 1 / _s.size, 1 / _s.deep]);
        var _to = unit(_s.to);
        set("u_sun", _to[0], _to[1], _to[2], _s.strong);
        color("u_sun_color", _s.color);
    };
    static begin_picture = function(_sun, _eye, _look, _long, _near, _far, _roll = 0)
    {
        var _w = film ? 3840 : (os_browser != browser_not_a_browser || os_type == os_android || os_type == os_ios ? 1280 : 1920), _h = _w * 9 / 16;
        picture = canvas(picture, _w, _h);
        surface_set_target(picture);
        draw_clear(c_black);
        shader_set(shader);
        texture_set_stage(u_map, surface_get_texture(map));
        gpu_set_tex_filter_ext(u_map, false);
        sun(_sun);
        var _f = unit([_look[0] - _eye[0], _look[1] - _eye[1], _look[2] - _eye[2]]), _r = unit(cross(_f, [_roll, 1, 0])), _u = cross(_r, _f);
        set("u_eye", _eye[0], _eye[1], _eye[2], 0);
        set3("u_right", _r);
        set3("u_up", _u);
        set3("u_ahead", _f);
        set("u_lens", _long * 9 / 16, _long * flip, _near, _far);
        set("u_mirror", 1, time, wind);
        set("u_far", 0, 0, 0, 0);
    };
    static mirror = function(_on) { set("u_mirror", _on ? -1 : 1, time, wind); };
    /// Ends the picture, adds the glow of what is bright, and shows it
    static end_picture = function(_bright, _amount)
    {
        shader_reset();
        surface_reset_target();
        matrix_set(matrix_world, matrix_build_identity());
        gpu_set_ztestenable(false);
        gpu_set_zwriteenable(false);
        var _gw = 480, _gh = 270, _way = shader_get_uniform(shd_hb_glow, "u_way");
        for (var _i = 0; _i < 2; _i++) glow[_i] = canvas(glow[_i], _gw, _gh);
        for (var _i = 0; _i < 3; _i++)
        {
            surface_set_target(glow[_i == 1 ? 1 : 0]);
            if (_i > 0) { shader_set(shd_hb_glow); shader_set_uniform_f(_way, _i == 1 ? 1.5 / _gw : 0, _i == 1 ? 0 : 1.5 / _gh, _i == 1 ? _bright : 0); }
            draw_surface_stretched(_i == 0 ? picture : (_i == 1 ? glow[0] : glow[1]), 0, 0, _gw, _gh);
            if (_i > 0) shader_reset();
            surface_reset_target();
        }
        surface_set_target(picture);
        gpu_set_blendenable(true);
        gpu_set_blendmode_ext_sepalpha(bm_one, bm_inv_src_color, bm_zero, bm_one);
        draw_surface_stretched_ext(glow[0], 0, 0, surface_get_width(picture), surface_get_height(picture), make_color_hsv(0, 0, _amount * 255), 1);
        surface_reset_target();
        gpu_set_blendenable(false);
        draw_surface_stretched(picture, 0, 0, DEMO_W, DEMO_H);
        gpu_pop_state();
        draw_set_alpha(1);
        if (film) obj_hb_app.reel.keep(picture);
    };
    static place = function(_x, _y, _z, _ax, _ay, _az, _sx, _sy, _sz) 
    {
        // matrix_build turns first and stretches then: a flat thing has to be stretched before it turns
        matrix_set(matrix_world, matrix_multiply(matrix_build(0, 0, 0, 0, 0, 0, _sx, _sy, _sz), matrix_build(_x, _y, _z, _ax, _ay, _az, 1, 1, 1)));
    };
    static draw = function(_model, _texture = -1) { vertex_submit(_model, pr_trianglelist, _texture); };
    static free = function()
    {
        if (surface_exists(map)) surface_free(map);
        if (surface_exists(none)) surface_free(none);
        if (surface_exists(picture)) surface_free(picture);
        for (var _i = 0; _i < 2; _i++) if (surface_exists(glow[_i])) surface_free(glow[_i]);
    };
}
