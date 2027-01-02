// The page "Planet": creatures on a small planet greet in sixteen languages, and some answer with emoji. Every bubble is a harfbuzz_draw_text.

#macro PLANET_SIZE 6

function DemoPlanet(_still) constructor
{
    title = "";
    film = obj_hb_app.reel != undefined;
    still = _still;
    stage = new HbStage();
    turn = still ? 8 : 24;      // degrees
    speed = -17;
    drag = -1;
    time = 0;
    words = -1;
    cells = [];
    // language, greeting
    hello = [
        ["es", "¡Hola!"], ["ar", "مرحبا!"], ["hi", "नमस्ते!"], ["ja", "こんにちは！"], ["", "😀👍🏽"], ["th", "สวัสดี!"], ["el", "Γειά σου!"], ["he", "שלום!"], ["ta", "வணக்கம்!"],
        ["vi", "Xin chào!"], ["", "🎉❤️"], ["bn", "নমস্কার!"], ["ru", "Привет!"], ["km", "សួស្តី!"], ["ur", "سلام!"], ["my", "မင်္ဂလာပါ!"], ["en", "Hello!"]
    ];
    hues = [ #ff6b4a, #2fb8e0, #f5b82e, #b06be8, #4cc870, #ff7fb0, #5a7df0, #f08a30, #38c8b0];
    bodies = [];
    for (var _i = 0; _i < 5; _i++) array_push(bodies, body(_i));
    arm = new HbModel().ball(0, 0.16, 0, 0.085, 0.20, 0.085, -1, 10, 235).build();
    card = new HbModel().flat([[-1, 1, 0], [1, 1, 0], [-1, -1, 0], [1, -1, 0]], [0, 0, 1], c_white, [-1, 1, 1, -1]).build();
    ground = new HbModel().ball(0, 0, 0, 1, 1, 1, c_white, 96).build();
    var _p = new HbModel();
    _p.flat([[-400, 260, -260], [400, 260, -260], [-400, -260, -260], [400, -260, -260]], [0, 0, 1]);
    sky = _p.build();
    tree_model = new HbModel().rod([0, -0.1, 0], [0, 0.5, 0], 0.09, 0.06, #7a4a2a).ball(0, 0.78, 0, 0.36, 0.40, 0.36, -1).ball(0.20, 0.58, 0.10, 0.22, 0.20, 0.22, -1, 12, 225).ball(-0.18, 0.62, -0.08, 0.24, 0.22, 0.24, -1, 12, 240).build();
    pine = new HbModel().rod([0, -0.1, 0], [0, 0.3, 0], 0.07, 0.07, #6a4028).rod([0, 0.22, 0], [0, 0.78, 0], 0.36, 0.04, -1, 12, 220).rod([0, 0.55, 0], [0, 1.05, 0], 0.28, 0.03, -1, 12, 238).rod([0, 0.85, 0], [0, 1.30, 0], 0.19, 0, -1, 12).build();
    house = new HbModel().flat([[-0.35, 0.5, 0.3], [0.35, 0.5, 0.3], [-0.35, -0.1, 0.3], [0.35, -0.1, 0.3]], [0, 0, 1], #fff0d8)
        .flat([[0.35, 0.5, 0.3], [0.35, 0.5, -0.3], [0.35, -0.1, 0.3], [0.35, -0.1, -0.3]], [1, 0, 0], #f0dcc0).flat([[-0.35, 0.5, -0.3], [-0.35, 0.5, 0.3], [-0.35, -0.1, -0.3], [-0.35, -0.1, 0.3]], [-1, 0, 0], #f0dcc0)
        .flat([[-0.43, 0.46, 0.40], [0.43, 0.46, 0.40], [-0.43, 0.92, 0], [0.43, 0.92, 0]], [0, 0.66, 0.75], #e0503c).flat([[-0.43, 0.92, 0], [0.43, 0.92, 0], [-0.43, 0.46, -0.40], [0.43, 0.46, -0.40]], [0, 0.66, -0.75], #c04030)
        .flat([[-0.10, 0.28, 0.305], [0.10, 0.28, 0.305], [-0.10, -0.1, 0.305], [0.10, -0.1, 0.305]], [0, 0, 1], #6a4630).flat([[0.17, 0.36, 0.305], [0.29, 0.36, 0.305], [0.17, 0.22, 0.305], [0.29, 0.22, 0.305]], [0, 0, 1], #ffd870).build();
    plants = [];
    var _seed = random_get_seed();
    random_set_seed(11);
    for (var _i = 0; _i < 150; _i++)
    {
        var _side = _i mod 3 == 0 ? random_range(21, 34) : -random_range(11, 50);
        // nobody stands behind a tree or a house
        var _at = random(360), _step = 360 / array_length(hello), _free = abs(_at / _step - round(_at / _step)) * _step;
        if (abs(_side) < 26 && _free < 8) continue;
        array_push(plants, { at: _at, side: _side, kind: _i mod 11 == 0 && _side < 0 ? 2 : _i mod 2, size: random_range(0.6, 1.1) * (_i mod 3 == 0 ? 0.72 : 1), color: choose(#4fae4a, #3a9a5a, #7cc04a, #e88a3c, #f29ab4) });
    }
    random_set_seed(_seed);
    people = [];
    for (var _i = 0; _i < array_length(hello); _i++) array_push(people, { at: _i * 360 / array_length(hello), body: bodies[_i mod 5], color: hues[_i * 4 mod 9], shown: 0, loud: 0 });

    /// _kind: what it has on its head
    static body = function(_kind)
    {
        var _m = new HbModel(), _dark = #241c30;
        _m.ball(0, 0.46, 0, 0.36, 0.42, 0.30, -1, 20).ball(0, 0.38, 0.10, 0.25, 0.28, 0.23, -1, 16);
        _m.ball(-0.15, 0.05, 0.05, 0.13, 0.08, 0.17, -1, 12, 190).ball(0.15, 0.05, 0.05, 0.13, 0.08, 0.17, -1, 12, 190);
        _m.ball(-0.13, 0.60, 0.235, 0.095, 0.115, 0.055, c_white, 14).ball(0.13, 0.60, 0.235, 0.095, 0.115, 0.055, c_white, 14);
        _m.ball(-0.12, 0.60, 0.285, 0.045, 0.060, 0.02, _dark, 10).ball(0.12, 0.60, 0.285, 0.045, 0.060, 0.02, _dark, 10);
        _m.ball(0, 0.415, 0.295, 0.085, 0.055, 0.03, #7a1f38, 12).ball(0, 0.395, 0.315, 0.05, 0.025, 0.02, #ff8098, 10);
        _m.ball(-0.235, 0.49, 0.225, 0.05, 0.035, 0.03, #ff9aa8, 8).ball(0.235, 0.49, 0.225, 0.05, 0.035, 0.03, #ff9aa8, 8);
        switch (_kind)
        {
            case 0: _m.rod([-0.2, 0.78, 0], [-0.30, 1.06, 0], 0.08, 0.01, #fff0c8).rod([0.2, 0.78, 0], [0.30, 1.06, 0], 0.08, 0.01, #fff0c8); break;
            case 1: _m.rod([0, 0.84, 0], [0.05, 1.10, 0], 0.025, 0.02, -1, 8, 190).ball(0.05, 1.14, 0, 0.075, 0.075, 0.075, #ffe070, 12); break;
            case 2: _m.ball(-0.24, 0.90, 0, 0.11, 0.17, 0.06, -1, 12).ball(0.24, 0.90, 0, 0.11, 0.17, 0.06, -1, 12).ball(-0.24, 0.90, 0.04, 0.06, 0.11, 0.035, #ffc0c8, 10).ball(0.24, 0.90, 0.04, 0.06, 0.11, 0.035, #ffc0c8, 10); break;
            case 3: _m.rod([0, 0.80, 0], [0, 0.84, 0], 0.34, 0.34, #3c3050, 18).rod([0, 0.84, 0], [0, 1.08, 0], 0.22, 0.20, #3c3050, 18).ball(0, 1.08, 0, 0.20, 0.02, 0.20, #4a3c62, 16).rod([0, 0.84, 0], [0, 0.90, 0], 0.225, 0.222, #ff5a6a, 18); break;
            default: for (var _i = -2; _i < 3; _i++) _m.rod([_i * 0.07, 0.80, 0], [_i * 0.16, 1.08 - abs(_i) * 0.05, 0], 0.06, 0.01, -1, 8, 210); break;
        }
        return _m.build();
    };
    /// The greetings on one surface, and how wide each is
    static write = function()
    {
        if (surface_exists(words)) return;
        words = surface_create(2048, 1280);
        cells = [];
        surface_set_target(words);
        draw_clear(c_white);
        draw_set_halign(fa_center);
        draw_set_valign(fa_middle);
        for (var _i = 0; _i < array_length(hello); _i++)
        {
            var _h = hello[_i], _font = _h[0] == "ur" || _h[0] == "ja" ? demo_font_for(_h[0]) : global.hb_fonts.bold, _size = _h[0] == "ur" ? 92 : (_h[0] == "" ? 128 : 104);
            if (_h[0] == "") _font = global.hb_fonts.all;
            if (array_contains(["hi", "th", "ta", "bn", "km", "my", "he"], _h[0])) _font = global.hb_fonts.all;
            harfbuzz_draw_set_language(_h[0]);
            harfbuzz_draw_set_font(_font, _size);
            draw_set_color(#2a2038);
            var _w = harfbuzz_string_width(_h[1]), _fit = min(1, 470 / _w);
            harfbuzz_draw_text_transformed((_i mod 4) * 512 + 256, (_i div 4) * 256 + 128 - (_h[0] == "ur" ? 12 : 0), _h[1], _fit, _fit, 0);
            array_push(cells, _w * _fit);
        }
        harfbuzz_draw_set_language("");
        draw_set_halign(fa_left);
        draw_set_valign(fa_top);
        surface_reset_target();
    };
    static step = function()
    {
        var _dt = film ? 1 / 60 : min(delta_time / 1000000, 0.05), _push = 0;
        if (still) _dt = 0;
        time += _dt;
        stage.time = time;
        if (!film && !still)
        {
            if (keyboard_check(vk_left)) _push = 60;
            if (keyboard_check(vk_right)) _push = -60;
            var _x = device_mouse_x_to_gui(0);
            if (mouse_check_button_pressed(mb_left) && device_mouse_y_to_gui(0) > 44) { drag = _x; speed = 0; }
            if (drag >= 0 && mouse_check_button(mb_left)) { speed = lerp(speed, clamp(-(_x - drag) * 0.075 / max(_dt, 0.001), -200, 200), 0.5); drag = _x; }
            else if (drag >= 0) drag = -1;
        }
        if (_push != 0) speed = lerp(speed, _push, min(1, _dt * 6));
        else if (drag < 0) speed = lerp(speed, film ? speed : -14, min(1, _dt * 1.2));
        turn += speed * _dt;
        for (var _i = 0; _i < array_length(people); _i++)
        {
            var _p = people[_i], _a = angle_difference(_p.at + turn, 0), _near = abs(_a) < 33;
            if (still) { _p.shown = _near; continue; }
            if (_near && _p.shown < 1 && _p.loud == 0) _p.loud = 1;
            _p.shown = clamp(_p.shown + (_near ? _dt * 1.9 : -_dt * 4), 0, 1);
            _p.loud = _near ? max(0.001, _p.loud - _dt * 0.55) : 0;
        }
        if (film && obj_hb_app.reel.nr >= 600) obj_hb_app.reel.finish();
    };
    /// Something that stands on the planet, _a degrees to the right of the top and _side degrees to the front
    static stand = function(_a, _side, _sx, _sy, _sz, _face = 0, _x = 0, _y = 0, _lean = 0)
    {
        var _m = matrix_build(_x, _y, 0, 0, 0, _lean, _sx, _sy, _sz);
        _m = matrix_multiply(_m, matrix_build(0, PLANET_SIZE, 0, 0, _face, 0, 1, 1, 1));
        _m = matrix_multiply(_m, matrix_build(0, 0, 0, _side, 0, 0, 1, 1, 1));
        matrix_set(matrix_world, matrix_multiply(_m, matrix_build(0, -PLANET_SIZE, 0, 0, 0, _a, 1, 1, 1)));
    };
    static things = function()
    {
        stage.set("u_low", 0.26, 0.17, 0.22, 0.55);
        stage.job(7);
        stage.set("u_tint", 1, 1, 1, 0);
        matrix_set(matrix_world, matrix_multiply(matrix_build(0, 0, 0, 0, 0, 0, PLANET_SIZE, PLANET_SIZE, PLANET_SIZE), matrix_build(0, -PLANET_SIZE, 0, 0, 0, turn, 1, 1, 1)));
        stage.draw(ground);
        stage.job(0);
        for (var _i = 0; _i < array_length(plants); _i++)
        {
            var _p = plants[_i], _a = angle_difference(_p.at + turn, 0);
            if (abs(_a) > 75) continue;
            stage.color("u_tint", _p.color, 0);
            stand(_a, _p.side, _p.size, _p.size * (1 + 0.02 * dsin(time * 160 + _i * 50)), _p.size, _p.kind == 2 ? 10 : _i * 40, 0, 0, 2.5 * dsin(time * 90 + _i * 70));
            stage.draw(_p.kind == 0 ? tree_model : (_p.kind == 1 ? pine : house));
        }
        for (var _i = 0; _i < array_length(people); _i++)
        {
            var _p = people[_i], _a = angle_difference(_p.at + turn, 0);
            if (abs(_a) > 75) continue;
            var _hop = _p.loud > 0.02 ? abs(dsin(_p.loud * 1100)) * _p.loud : 0, _flat = 1 + 0.10 * dsin(_p.loud * 2200) * _p.loud + 0.02 * dsin(time * 230 + _i * 80), _s = 1.05;
            stage.color("u_tint", _p.color, 0.02);
            stand(_a, 0, _s / sqrt(_flat), _s * _flat, _s / sqrt(_flat), -_a * 0.4, 0, _hop * 0.45);
            stage.draw(_p.body);
            for (var _k = -1; _k < 2; _k += 2)
            {
                // one hand waves
                var _wave = _k == (_i mod 2) * 2 - 1 && _p.shown > 0 ? -_k * (135 + 25 * dsin(time * 700)) * hb_ease(_p.shown) : 0;
                stand(_a, 0, 1, 1, 1, -_a * 0.4, _k * 0.36 * _s, 0.52 * _s * _flat + _hop * 0.45, 0);
                matrix_set(matrix_world, matrix_multiply(matrix_build(0, 0, 0, 0, 0, _k * 155 + _wave, 1.1, 1.1, 1.1), matrix_get(matrix_world)));
                stage.draw(arm);
            }
        }
    };
    static draw = function()
    {
        write();
        var _sun = { at: [0, -1, 0], to: [-0.55, 0.62, 0.72], size: 9, deep: 30, strong: 1.25, color: #ffe6c0 };
        stage.begin_shadows(_sun);
        things();
        stage.end_shadows();
        var _eye = [0.9 * dsin(time * 20), 1.9 + 0.2 * dsin(time * 31), 9.6 - 0.7 * hb_ease(time / 9)];
        stage.begin_picture(_sun, _eye, [0.3 * dsin(time * 20), 0.95, 0], 2.75, 0.5, 900);
        stage.set("u_high", 0.36, 0.42, 0.66);
        stage.job(4);
        gpu_set_zwriteenable(false);
        stage.place(0, 0, 0, 0, 0, 0, 1, 1, 1);
        stage.draw(sky);
        gpu_set_zwriteenable(true);
        things();
        // the bubbles, turned to the camera
        gpu_set_blendenable(true);
        gpu_set_zwriteenable(false);
        stage.job(5);
        var _texture = surface_get_texture(words);
        for (var _i = 0; _i < array_length(people); _i++)
        {
            var _p = people[_i];
            if (_p.shown <= 0) continue;
            var _a = angle_difference(_p.at + turn, 0), _s = max(0.01, still ? 1 : hb_spring(_p.shown * 1.1)) * (_p.shown < 0.3 ? _p.shown / 0.3 : 1), _hw = cells[_i] / 512 * 1.15 + 0.22, _hh = 0.47;
            var _x = dsin(_a) * (PLANET_SIZE + 1.35), _y = dcos(_a) * (PLANET_SIZE + 1.35) - PLANET_SIZE;
            stage.color("u_tint", _p.color, 1);
            stage.set("u_more", _hw, _hh, 0.40, -0.12);
            // the cell is 512 x 256: as much of it as the bubble shows
            var _cw = 2 * _hw / 2.3 * 512, _ch = 2 * _hh / 2.3 * 512;
            stage.set("u_cell", ((_i mod 4) * 512 + 256 - _cw / 2) / 2048, ((_i div 4) * 256 + 128 - _ch / 2) / 1280, _cw / 2048, _ch / 1280);
            stage.place(_x + 0.12 * _s, _y + (_hh + 0.28) * _s, 0.55, 0, 0, _a * 0.25 + 1.5 * dsin(time * 120 + _i * 60), (_hw + 0.35) * _s, (_hh + 0.35) * _s, 1);
            stage.draw(card, _texture);
        }
        gpu_set_blendenable(false);
        stage.end_picture(0.86, 0.30);
        if (film) return;
        draw_set_halign(fa_center);
        demo_text(DEMO_W / 2, DEMO_H - 46, "Drag, or the arrow keys: turn the planet", 20, #f0e8ff);
        draw_set_halign(fa_left);
    };
    static clean = function()
    {
        if (surface_exists(words)) surface_free(words);
        for (var _i = 0; _i < 5; _i++) vertex_delete_buffer(bodies[_i]);
        var _all = [arm, card, ground, sky, tree_model, pine, house];
        for (var _i = 0; _i < array_length(_all); _i++) vertex_delete_buffer(_all[_i]);
        stage.free();
    };
}
