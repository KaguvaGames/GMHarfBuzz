// The page "Neon": words from the Universal Declaration of Human Rights in 16 languages, as the signs of a street in the rain.
// Every sign is one layout that writes itself letter by letter (harfbuzz_layout_draw's last argument), so you can see the letters join. The
// street and its light are the demo's own shaders (shd_hb_street, shd_hb_glow).
// GMHARFBUZZ_SHOW=1 saves the page as pictures, 30 for each second, in the folder "show" of the save folder ("quick": only a few).

#macro NEON_W 1024
#macro NEON_H 256

function DemoNeon(_still) constructor
{
    title = "";
    still = _still;
    show = os_browser == browser_not_a_browser ? environment_get_variable("GMHARFBUZZ_SHOW") : "";
    film = show != "";
    frames = 0;
    time = still ? 5.5 : 0;
    length = 19;
    surfaces = array_create(5, -1); // letters, mirror, picture, two for the glow
    signs = [];
    written = [];
    static _hues = [ #ff3d6e, #2fd8ff, #ffb02e, #9b6bff, #4dff9a, #ff6bd6, #ff7a3d, #58a6ff];
    var _all = demo_samples(), _leave = ["English", "Vietnamese, separate marks", "Mixed directions", "Korean, separate letters", "Emoji"];
    for (var _i = 0; _i < array_length(_all); _i++)
    {
        var _s = _all[_i];
        if (array_contains(_leave, _s[0])) continue;
        add(_s[0], _s[1], _s[2]);
    }
    add("English", "en", "All human beings are born free and equal in dignity and rights.");
    add("Spanish", "es", "Todos los seres humanos nacen libres e iguales en dignidad y derechos.");
    // the street: 12 signs on its sides, and at its end a wall with all of them
    count = array_length(signs);
    for (var _i = 0; _i < count; _i++)
    {
        var _s = signs[_i], _left = _i mod 2 == 0;
        _s.places = [[_left ? -3.3 : 3.3, 12 + _i * 7.2, 2.7 + (_i * 37 mod 5) * 0.40, _left ? 14 : -14, 3.0]];
        array_push(_s.places, [(_i mod 4 - 1.5) * 5.0, 158, 9.0 - (_i div 4) * 1.75, 0, 2.4]);
    }
    vertex_format_begin();
    vertex_format_add_position_3d();
    vertex_format_add_normal();
    vertex_format_add_texcoord();
    format = vertex_format_end();
    static quad = function(_b, _p, _nx, _ny, _nz, _uv = [0, 0, 1, 1])
    {
        static _order = [0, 1, 2, 2, 1, 3];
        for (var _i = 0; _i < 6; _i++)
        {
            var _k = _order[_i], _q = _p[_k];
            vertex_position_3d(_b, _q[0], _q[1], _q[2]);
            vertex_normal(_b, _nx, _ny, _nz);
            vertex_texcoord(_b, _uv[(_k & 1) * 2], _uv[(_k >> 1) * 2 + 1]);
        }
    };
    var _seed = random_get_seed();
    random_set_seed(7);
    walls = vertex_create_buffer();
    vertex_begin(walls, format);
    for (var _side = -1; _side < 2; _side += 2) for (var _y = -20; _y < 138;)
    {
        var _long = irandom_range(5, 9) * 1.7, _x = _side * random_range(6.2, 7.4), _h = random_range(12, 30), _z = _y + _long;
        quad(walls, [[_x, _y, _h], [_x, _z, _h], [_x, _y, 0], [_x, _z, 0]], -_side, 0, 0);
        quad(walls, [[_x, _y, _h], [_x + _side * 12, _y, _h], [_x, _y, 0], [_x + _side * 12, _y, 0]], 0, -1, 0);
        _y = _z + (random(1) < 0.3 ? 1.5 : 0);
    }
    quad(walls, [[-40, 159, 40], [40, 159, 40], [-40, 159, 0], [40, 159, 0]], 0, -1, 0);
    vertex_end(walls);
    vertex_freeze(walls);
    random_set_seed(_seed);
    road = vertex_create_buffer();
    vertex_begin(road, format);
    quad(road, [[-50, -30, 0], [50, -30, 0], [-50, 170, 0], [50, 170, 0]], 0, 0, 1);
    vertex_end(road);
    vertex_freeze(road);
    dome = vertex_create_buffer();
    vertex_begin(dome, format);
    quad(dome, [[-900, 400, 500], [900, 400, 500], [-900, 400, -500], [900, 400, -500]], 0, -1, 0);
    vertex_end(dome);
    vertex_freeze(dome);
    for (var _i = 0; _i < count; _i++)
    {
        var _s = signs[_i], _u = (_i mod 2) * 0.5, _v = (_i div 2) * NEON_H / 2048, _uv = [_u, _v, _u + 0.5, _v + NEON_H / 2048];
        _s.boards = [];
        for (var _k = 0; _k < 2; _k++)
        {
            var _p = _s.places[_k], _c = dcos(_p[3]) * _p[4], _d = dsin(_p[3]) * _p[4], _h = _p[4] * NEON_H / NEON_W, _b = vertex_create_buffer();
            vertex_begin(_b, format);
            quad(_b, [[_p[0] - _c, _p[1] + _d, _p[2] + _h], [_p[0] + _c, _p[1] - _d, _p[2] + _h], [_p[0] - _c, _p[1] + _d, _p[2] - _h], [_p[0] + _c, _p[1] - _d, _p[2] - _h]], 0, -1, 0, _uv);
            vertex_end(_b);
            vertex_freeze(_b);
            array_push(_s.boards, _b);
        }
    }

    static add = function(_name, _language, _text)
    {
        var _rtl = array_contains(["ar", "fa", "ur", "he"], _language), _size = _language == "ur" ? 46 : 62, _layout = 0, _box = undefined;
        // the largest size that fits on the sign
        repeat (12)
        {
            if (_layout != 0) harfbuzz_layout_destroy(_layout);
            _layout = harfbuzz_layout_create(demo_font_for(_language), _size, _text);
            harfbuzz_layout_set_language(_layout, _language);
            harfbuzz_layout_set_option(_layout, HarfbuzzOption.Width, NEON_W - 110);
            harfbuzz_layout_set_option(_layout, HarfbuzzOption.Align, HarfbuzzAlign.Center);
            _box = harfbuzz_layout_get_size(_layout);
            if (_box.height < NEON_H - 74) break;
            _size *= 0.93;
        }
        array_push(signs, { name: _name, text: _text, layout: _layout, height: _box.height, letters: string_length(_text), colour: _hues[array_length(signs) mod 8] });
        array_push(written, -1);
    };
    static step = function() { if (film) time += 1 / 60; else if (!still) time += min(delta_time / 1000000, 0.1); };
    /// How far along the street the camera is
    static walk = function(_t)
    {
        var _f = clamp(_t / 15, 0, 1);
        return lerp(-3, 146, _f * 0.75 + 0.25 * _f * _f * (3 - 2 * _f));
    };
    static canvas = function(_i, _w, _h)
    {
        if (surface_exists(surfaces[_i]) && surface_get_width(surfaces[_i]) != _w) surface_free(surfaces[_i]);
        if (surface_exists(surfaces[_i])) return false;
        surfaces[_i] = surface_create(_w, _h);
        return true;
    };
    /// The letters of all signs on one surface. Only a sign that writes itself is drawn again
    static write = function(_shown)
    {
        if (canvas(0, 2048, 2048)) for (var _i = 0; _i < count; _i++) written[_i] = -1;
        surface_set_target(surfaces[0]);
        for (var _i = 0; _i < count; _i++)
        {
            var _s = signs[_i], _n = floor(_shown[_i] * _s.letters), _x = (_i mod 2) * NEON_W, _y = (_i div 2) * NEON_H;
            if (_n == written[_i]) continue;
            written[_i] = _n;
            gpu_set_blendenable(false);
            draw_set_alpha(1);
            draw_set_color(c_black);
            draw_rectangle(_x, _y, _x + NEON_W - 1, _y + NEON_H - 1, false);
            gpu_set_blendenable(true);
            draw_roundrect_color_ext(_x + 6, _y + 6, _x + NEON_W - 7, _y + NEON_H - 7, 40, 40, c_blue, c_blue, false);
            gpu_set_blendmode(bm_add);
            draw_roundrect_color_ext(_x + 14, _y + 14, _x + NEON_W - 15, _y + NEON_H - 15, 34, 34, c_lime, c_lime, false);
            gpu_set_blendmode(bm_normal);
            draw_roundrect_color_ext(_x + 19, _y + 19, _x + NEON_W - 20, _y + NEON_H - 20, 28, 28, c_blue, c_blue, false);
            gpu_set_blendmode(bm_add);
            if (_n > 0) harfbuzz_layout_draw(_s.layout, _x + 55, _y + (NEON_H - _s.height) / 2 - 8, 1, 1, 0, c_red, 1, _n);
            demo_text(_x + 34, _y + NEON_H - 50, _s.name, 17, #780000);
            gpu_set_blendmode(bm_normal);
        }
        surface_reset_target();
    };
    static world = function(_eye, _up, _mirrored)
    {
        shader_set(shd_hb_street);
        var _kind = shader_get_uniform(shd_hb_street, "u_kind"), _neon = shader_get_uniform(shd_hb_street, "u_neon");
        shader_set_uniform_f(shader_get_uniform(shd_hb_street, "u_eye"), _eye[0], _eye[1], _eye[2]);
        shader_set_uniform_f_array(shader_get_uniform(shd_hb_street, "u_light"), lights);
        shader_set_uniform_f_array(shader_get_uniform(shd_hb_street, "u_colour"), colours);
        if (!_mirrored) texture_set_stage(shader_get_sampler_index(shd_hb_street, "u_mirror"), surface_get_texture(surfaces[1]));
        shader_set_uniform_f(_kind, 3, time, _up, 0);
        gpu_set_blendenable(false);
        vertex_submit(dome, pr_trianglelist, -1);
        shader_set_uniform_f(_kind, 0, time, _up, 0);
        vertex_submit(walls, pr_trianglelist, -1);
        if (!_mirrored) { shader_set_uniform_f(_kind, 1, time, _up, 0); vertex_submit(road, pr_trianglelist, -1); }
        gpu_set_blendenable(true);
        // from the far end to here
        for (var _i = count - 1; _i >= 0; _i--) for (var _k = 1; _k >= 0; _k--)
        {
            var _s = signs[_k == 1 ? _i : _i], _c = _s.colour;
            if (_s.places[_k][1] < _eye[1]) continue;
            shader_set_uniform_f(_kind, 2, time, _up, _s.power[_k]);
            shader_set_uniform_f(_neon, color_get_red(_c) / 255, color_get_green(_c) / 255, color_get_blue(_c) / 255);
            vertex_submit(_s.boards[_k], pr_trianglelist, surface_get_texture(surfaces[0]));
        }
        shader_reset();
    };
    static rain = function(_w, _h)
    {
        gpu_set_blendmode(bm_add);
        draw_primitive_begin(pr_linelist);
        for (var _i = 0; _i < 260; _i++)
        {
            var _z = 0.4 + frac(_i * 0.618) * 0.6, _x = frac(_i * 0.7548 + time * 0.02) * _w, _y = frac(_i * 0.5698 + time * (1.4 + _z)) * _h * 1.2 - _h * 0.1, _l = _h * 0.055 * _z;
            draw_vertex_color(_x, _y, #26324a, 0);
            draw_vertex_color(_x - _l * 0.06, _y + _l, #4a5c80, _z * 0.7);
        }
        draw_primitive_end();
        gpu_set_blendmode(bm_normal);
    };
    static draw = function()
    {
        var _w = film ? 1920 : DEMO_W, _h = film ? 1080 : DEMO_H, _t = time mod length, _y = walk(_t), _shown = [], _near = [];
        if (frames == 0 || _t < 0.05) for (var _i = 0; _i < count; _i++) written[_i] = -1;
        for (var _i = 0; _i < count; _i++)
        {
            // it writes itself when the camera comes near; on the wall one after the other
            var _s = signs[_i], _far = _s.places[0][1] - _y, _on = clamp((44 - _far) / 20, 0, 1), _last = clamp((_t - 12.4 - _i * 0.11) * 5, 0, 1);
            array_push(_shown, _on);
            var _flicker = _on < 1 && _on > 0 ? 0.75 + 0.25 * step_noise(_t * 24 + _i * 9) : 1;
            _s.power = [_on > 0 ? _flicker : 0.06, _last * (_last < 1 ? step_noise(_t * 30 + _i * 5) : 1)];
            for (var _k = 0; _k < 2; _k++) if (_s.power[_k] > 0.1 && _s.places[_k][1] > _y - 6) array_push(_near, [abs(_s.places[_k][1] - _y) + _i * 0.01, _s, _k]);
        }
        array_sort(_near, function(_a, _b) { return sign(_a[0] - _b[0]); });
        lights = array_create(32, 0);
        colours = array_create(24, 0);
        var _wall = _y > 120 ? 4 : 1; // the wall has 16 signs and there are eight lights: every second one
        for (var _i = 0; _i < min(8, array_length(_near)); _i++)
        {
            var _at = _wall == 1 ? _i : (_i * 2 + (_i div 2) mod 2) mod array_length(_near), _s = _near[_at][1], _k = _near[_at][2], _p = _s.places[_k], _c = _s.colour;
            lights[_i * 4] = _p[0]; lights[_i * 4 + 1] = _p[1] - 0.9; lights[_i * 4 + 2] = _p[2]; lights[_i * 4 + 3] = _s.power[_k] * (_k == 0 ? max(0.1, _shown[array_get_index(signs, _s)]) : 0.38);
            colours[_i * 3] = color_get_red(_c) / 255; colours[_i * 3 + 1] = color_get_green(_c) / 255; colours[_i * 3 + 2] = color_get_blue(_c) / 255;
        }
        var _old = [matrix_get(matrix_view), matrix_get(matrix_projection), matrix_get(matrix_world)];
        write(_shown);
        // Direct3D and OpenGL draw surfaces the other way round
        var _up = os_type == os_windows && os_browser == browser_not_a_browser ? 1 : -1, _lens = matrix_build_projection_perspective_fov(_up * 54, _up * _w / _h, 0.1, 1200);
        _lens[0] = -_lens[0]; // with y going away and z up, x would go to the left
        var _end = clamp((_t - 11) / 4, 0, 1), _eye = [dsin(_t * 34) * 0.9 * (1 - _end), _y, lerp(1.6, 4.6, _end * _end * (3 - 2 * _end))], _to = [dsin(_t * 34 + 40) * 0.5 * (1 - _end), _y + 10, _eye[2] + lerp(0.62, 1.3, _end)];
        gpu_push_state();
        gpu_set_cullmode(cull_noculling);
        gpu_set_tex_filter(true);
        for (var _i = 1; _i < 3; _i++)
        {
            canvas(_i, _i == 1 ? _w div 2 : _w, _i == 1 ? _h div 2 : _h);
            surface_set_target(surfaces[_i]);
            draw_clear(c_black);
            gpu_set_ztestenable(true);
            gpu_set_zwriteenable(true);
            matrix_set(matrix_world, matrix_build_identity());
            matrix_set(matrix_projection, _lens);
            var _view = matrix_build_lookat(_eye[0], _eye[1], _eye[2], _to[0], _to[1], _to[2], 0, 0, 1);
            matrix_set(matrix_view, _i == 1 ? matrix_multiply(matrix_build(0, 0, 0, 0, 0, 0, 1, 1, -1), _view) : _view);
            world([_eye[0], _eye[1], _i == 1 ? -_eye[2] : _eye[2]], _up, _i == 1);
            gpu_set_ztestenable(false);
            gpu_set_zwriteenable(false);
            surface_reset_target();
        }
        // the glow
        var _gw = _w div 4, _gh = _h div 4, _way = shader_get_uniform(shd_hb_glow, "u_way");
        canvas(3, _gw, _gh);
        canvas(4, _gw, _gh);
        gpu_set_blendenable(false);
        for (var _i = 0; _i < 3; _i++)
        {
            surface_set_target(surfaces[_i == 1 ? 4 : 3]);
            if (_i > 0) { shader_set(shd_hb_glow); shader_set_uniform_f(_way, _i == 1 ? 1.3 / _gw : 0, _i == 1 ? 0 : 1.3 / _gh, _i == 1 ? 0.22 : 0); }
            draw_surface_stretched(_i == 0 ? surfaces[2] : (_i == 1 ? surfaces[3] : surfaces[4]), 0, 0, _gw, _gh);
            if (_i > 0) shader_reset();
            surface_reset_target();
        }
        surface_set_target(surfaces[2]);
        gpu_set_blendenable(true);
        gpu_set_blendmode_ext_sepalpha(bm_one, bm_inv_src_color, bm_zero, bm_one);
        draw_surface_stretched(surfaces[3], 0, 0, _w, _h);
        rain(_w, _h);
        surface_reset_target();
        matrix_set(matrix_view, _old[0]);
        matrix_set(matrix_projection, _old[1]);
        matrix_set(matrix_world, _old[2]);
        gpu_set_blendenable(false);
        draw_surface_stretched(surfaces[2], 0, 0, DEMO_W, DEMO_H);
        gpu_pop_state();
        draw_set_alpha(1);
        frames++;
        if (!film) return;
        if (frames mod (show == "quick" ? 60 : 2) == 1) surface_save(surfaces[2], $"show/{string_replace_all(string_format(frames div 2, 4, 0), " ", "0")}.png");
        if (frames >= length * 60) game_end();
    };
    static step_noise = function(_x) { return frac(abs(dsin(floor(_x) * 78.233) * 43758.5)); };
    static clean = function()
    {
        for (var _i = 0; _i < count; _i++) { harfbuzz_layout_destroy(signs[_i].layout); vertex_delete_buffer(signs[_i].boards[0]); vertex_delete_buffer(signs[_i].boards[1]); }
        vertex_delete_buffer(walls); vertex_delete_buffer(road); vertex_delete_buffer(dome);
        vertex_format_delete(format);
        for (var _i = 0; _i < 5; _i++) if (surface_exists(surfaces[_i])) surface_free(surfaces[_i]);
    };
}
