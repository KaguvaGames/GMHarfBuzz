// The page "Tree": a tree whose leaves are letters of fifteen writing systems, solid and lit by the evening sun.

#macro TREE_ROWS 8
#macro TREE_COLUMNS 16

function DemoTree(_still) constructor
{
    title = "";
    film = obj_hb_app.reel != undefined;
    still = _still;
    stage = new HbStage();
    time = still ? 9 : 0;
    wind = 1;
    turn = 0;
    spin = 0;
    drag = -1;
    page = -1;
    ink = [];
    letters = [
        ["ar", "ابجدهوزحطيكلمنسعفصقرشتثخذضظغ"], ["hi", "अआकखगमनसहरलज"], ["bn", "অআকখগমনস"], ["ta", "அஆகமழநத"], ["th", "กขคงมสหนย"], ["km", "កខគមនស"],
        ["my", "ကခဂမနသ"], ["he", "אבגשלמצק"], ["ja", "あいのゆきアカネ"], ["zh-Hans", "人中文日月本"], ["ko", "한글"], ["en", "AKRaegñéßøW"], ["el", "ΩΣΨαβλπ"], ["ru", "ЖЯДФбю"]
    ];
    picks = [];
    for (var _i = 0; _i < array_length(letters); _i++) for (var _k = 1; _k <= string_length(letters[_i][1]); _k++)
        if (array_length(picks) < TREE_ROWS * TREE_COLUMNS) array_push(picks, [letters[_i][0], string_char_at(letters[_i][1], _k)]);
    var _seed = random_get_seed();
    random_set_seed(5);
    wood = new HbModel();
    tips = [];
    branch([0, -0.4, 0], [0.06, 1, 0.02], 2.35, 0.46, 0);
    wood = wood.build();
    // the leaves, in clouds about the ends of the branches
    leaves = new HbModel();
    var _hues = [ #f2a51e, #ee7a1c, #e04a20, #c92a30, #f6c62c, #d9601a, #b8c032, #f08c3a];
    count = os_browser != browser_not_a_browser || os_type == os_android || os_type == os_ios ? 1300 : 2300;
    for (var _i = 0; _i < count; _i++)
    {
        var _p = tips[_i mod array_length(tips)], _r = power(random(1), 0.4) * 1.12, _a = random(360), _b = darccos(random_range(-1, 1));
        var _c = merge_color(_hues[irandom(7)], _hues[(_i mod array_length(tips)) * 3 mod 8], 0.45);
        leaf(leaves, _p[0] + _r * dsin(_b) * dcos(_a), _p[1] + _r * 0.95 * dcos(_b), _p[2] + _r * dsin(_b) * dsin(_a), irandom(array_length(picks) - 1), random_range(0.34, 0.56), _c, random_range(-65, 65), random_range(-28, 28), random_range(-28, 28), random_range(0.02, 1));
    }
    // on the ground
    for (var _i = 0; _i < count div 6; _i++)
    {
        var _a = random(360), _r = 0.7 + power(random(1), 0.8) * 5.5, _x = _r * dcos(_a), _z = _r * dsin(_a);
        leaf(leaves, _x, hill(_x, _z) + 0.045, _z, irandom(array_length(picks) - 1), random_range(0.3, 0.48), merge_color(_hues[irandom(7)], #7a3a20, 0.25), random(360), -90 + random_range(-12, 12), 0, -2);
    }
    leaves = leaves.build();
    air = [];
    for (var _i = 0; _i < 90; _i++) array_push(air, { letter: irandom(array_length(picks) - 1), x: random_range(-7, 9), y: random_range(0.5, 6), z: random_range(-3, 5), a: random(360), b: random(360), va: random_range(-140, 140), vb: random_range(-120, 120), size: random_range(0.34, 0.5), color: _hues[irandom(7)], fall: random_range(0.35, 0.8) });
    var _g = new HbModel(), _n = 44, _w = 60;
    for (var _j = 0; _j < _n; _j++) for (var _i = 0; _i < _n; _i++)
    {
        var _q = [];
        for (var _k = 0; _k < 4; _k++)
        {
            var _u = ((_i + (_k & 1)) / _n * 2 - 1), _v = ((_j + (_k >> 1)) / _n * 2 - 1);
            _u *= abs(_u) * _w;
            _v *= abs(_v) * _w;
            array_push(_q, [_u, hill(_u, _v), _v]);
        }
        var _dx = hill(_q[0][0] + 0.1, _q[0][2]) - hill(_q[0][0] - 0.1, _q[0][2]), _dz = hill(_q[0][0], _q[0][2] + 0.1) - hill(_q[0][0], _q[0][2] - 0.1);
        _g.flat(_q, [-_dx * 5, 1, -_dz * 5]);
    }
    earth = _g.build();
    var _s = new HbModel(), _far = 300;
    _s.ball(0, 0, 0, _far, _far, _far, c_white, 24);
    dome = _s.build();
    random_set_seed(_seed);

    static hill = function(_x, _z)
    {
        var _r = sqrt(_x * _x + _z * _z);
        return -0.012 * _r * _r / (1 + _r * 0.05) + 0.10 * dsin(_x * 70) * dcos(_z * 55) * min(1, _r * 0.3);
    };
    static branch = function(_from, _way, _long, _thick, _deep)
    {
        // a branch bends a little on its way
        var _p = _from, _r = _thick, _parts = 3, _w = _way;
        for (var _i = 0; _i < _parts; _i++)
        {
            _w = stage.unit([_w[0] + random_range(-0.14, 0.14), _w[1] + 0.04, _w[2] + random_range(-0.14, 0.14)]);
            var _q = [_p[0] + _w[0] * _long / _parts, _p[1] + _w[1] * _long / _parts, _p[2] + _w[2] * _long / _parts], _next = _thick * lerp(1, 0.68, (_i + 1) / _parts);
            if (_deep == 0 && _i == 0) _r = _thick * 1.45;
            wood.rod(_p, _q, _r, _next, #4a2c1e, _deep < 2 ? 12 : 7);
            wood.ball(_q[0], _q[1], _q[2], _next, _next, _next, #4a2c1e, 8);
            _p = _q;
            _r = _next;
        }
        if (_deep >= 3) { array_push(tips, _p); return; }
        if (_deep == 2) array_push(tips, _p);
        var _n = _deep == 0 ? 5 : 3, _turn = random(360);
        for (var _i = 0; _i < _n; _i++)
        {
            var _a = _turn + _i * 360 / _n + random_range(-18, 18), _out = _deep == 0 ? 0.80 : 0.82;
            branch(_p, stage.unit([_w[0] + _out * dcos(_a), _w[1] * (_deep == 0 ? 0.8 : 0.7) + 0.1, _w[2] + _out * dsin(_a)]), _long * (_deep == 0 ? 0.66 : 0.70), _r * 0.72, _deep + 1);
        }
    };
    /// One letter, a few slices thick. _phase: how it moves in the wind, or -2 for one that lies still
    static leaf = function(_to, _x, _y, _z, _letter, _size, _color, _ay, _ax, _az, _phase)
    {
        static _order = [0, 1, 2, 2, 1, 3];
        var _m = matrix_build(0, 0, 0, _ax, _ay, _az, _size, _size, _size), _n = matrix_transform_vertex(_m, 0, 0, 1);
        var _u = (_letter mod TREE_COLUMNS) / TREE_COLUMNS, _v = (_letter div TREE_COLUMNS) / TREE_ROWS, _uw = 1 / TREE_COLUMNS, _vh = 1 / TREE_ROWS;
        for (var _i = 0; _i < 7; _i++)
        {
            var _deep = (_i - 3) * 0.0115, _tint = merge_color(_color, c_black, _i == 0 || _i == 6 ? 0 : 0.2);
            for (var _k = 0; _k < 6; _k++)
            {
                var _o = _order[_k], _a = _o mod 2, _b = _o div 2, _p = matrix_transform_vertex(_m, _a - 0.5, -0.06 - _b, _deep);
                _to.point(_x + _p[0], _y + _p[1], _z + _p[2], _n[0] / _size, _n[1] / _size, _n[2] / _size, _tint, 1, _u + _a * _uw, _v + _b * _vh, _x, _y, _z, _phase);
            }
        }
    };
    static write = function()
    {
        if (surface_exists(page)) return;
        page = surface_create(2048, 1024);
        surface_set_target(page);
        draw_clear_alpha(c_black, 0);
        for (var _i = 0; _i < array_length(picks); _i++) hb_write(demo_font_for(picks[_i][0]), 84, picks[_i][1], (_i mod TREE_COLUMNS) * 128 + 64, (_i div TREE_COLUMNS) * 128 + 88, picks[_i][0]);
        surface_reset_target();
    };
    static step = function()
    {
        var _dt = film ? 1 / 60 : min(delta_time / 1000000, 0.05);
        if (still) _dt = 0;
        time += _dt;
        stage.time = time;
        var _gust = 1;
        if (film) _gust = 1 + 1.7 * hb_ease((time - 5) / 1.5);
        else if (!still)
        {
            var _x = device_mouse_x_to_gui(0);
            if (keyboard_check(vk_left)) spin = -50;
            if (keyboard_check(vk_right)) spin = 50;
            if (keyboard_check(vk_space)) _gust = 3.2;
            if (mouse_check_button_pressed(mb_left) && device_mouse_y_to_gui(0) > 44) drag = _x;
            if (drag >= 0 && mouse_check_button(mb_left)) { spin = -(_x - drag) * 0.3 / max(_dt, 0.001); drag = _x; _gust = 3.2; }
            else drag = -1;
        }
        turn += spin * _dt;
        spin *= exp(-_dt * 3);
        wind = lerp(wind, _gust, min(1, _dt * 2));
        stage.wind = wind;
        for (var _i = 0; _i < array_length(air); _i++)
        {
            var _a = air[_i];
            _a.x += (0.5 + 1.15 * wind) * _dt * (0.7 + 0.3 * dsin(time * 80 + _i * 30));
            _a.y -= _a.fall * _dt * (1.2 - 0.25 * wind) - 0.4 * dsin(time * 100 + _i * 77) * _dt;
            _a.z += 0.35 * dsin(time * 60 + _i * 40) * _dt;
            _a.a += _a.va * _dt * (0.5 + 0.5 * wind);
            _a.b += _a.vb * _dt * (0.5 + 0.5 * wind);
            if (_a.x > 10 || _a.y < hill(_a.x, _a.z)) { _a.x = random_range(-3.5, 3); _a.y = random_range(3, 7); _a.z = random_range(-2.5, 3); }
        }
        if (film && obj_hb_app.reel.nr >= (obj_hb_app.reel.name == "tree" ? 660 : 480)) obj_hb_app.reel.finish();
    };
    static things = function()
    {
        stage.set("u_low", 0.62, 0.36, 0.24, 0.35);
        stage.set("u_tint", 1, 1, 1, 0);
        stage.place(0, 0, 0, 0, 0, 0, 1, 1, 1);
        stage.job(0);
        stage.draw(wood);
        stage.job(6);
        stage.set("u_cell", 0, 0, 1, 1);
        stage.draw(leaves, surface_get_texture(page));
    };
    static flying = function()
    {
        stage.job(1);
        for (var _i = 0; _i < array_length(air); _i++)
        {
            var _a = air[_i];
            stage.color("u_tint", _a.color, 0.05);
            stage.set("u_cell", (_a.letter mod TREE_COLUMNS) / TREE_COLUMNS, (_a.letter div TREE_COLUMNS) / TREE_ROWS, 1 / TREE_COLUMNS, 1 / TREE_ROWS);
            stage.place(_a.x, _a.y, _a.z, _a.b, _a.a, 0, _a.size / 2, _a.size, 0.032);
            stage.draw(slab, surface_get_texture(page));
        }
    };
    slab = new HbModel().slices(11).build();
    static draw = function()
    {
        write();
        var _sun = { at: [0, 3, 0], to: [-0.62, 0.30, -0.72], size: 8, deep: 34, strong: 2.7, color: #ffb870 };
        stage.begin_shadows(_sun);
        things();
        flying();
        stage.end_shadows();
        var _near = film && obj_hb_app.reel.name == "leaves", _t = time, _eye, _look;
        if (_near)
        {
            // inside the crown, along the branches
            var _a = 62 + _t * 5;
            _eye = [dcos(_a) * 4.4, 4.0 + _t * 0.10, dsin(_a) * 4.4];
            _look = [0.2, 4.7, 0];
        }
        else
        {
            // from among the leaves back to the whole tree
            var _out = film ? hb_ease(_t / 7) : 1, _a = 98 - _out * 40 + _t * 1.2 + turn, _r = lerp(3.3, 9.9, _out);
            _eye = [dcos(_a) * _r, lerp(4.5, 1.35, _out), dsin(_a) * _r];
            _look = [lerp(0.2, 0, _out), lerp(4.9, 3.25, _out), 0];
        }
        stage.begin_picture(_sun, _eye, _look, 2.0, 0.15, 900);
        stage.set("u_high", 0.46, 0.38, 0.52);
        stage.job(8);
        gpu_set_zwriteenable(false);
        stage.place(0, 0, 0, 0, 0, 0, 1, 1, 1);
        stage.draw(dome);
        gpu_set_zwriteenable(true);
        stage.set("u_far", 0, 0, 0, 0.0004);
        stage.set("u_low", 0.20, 0.11, 0.10, 0.1);
        stage.set("u_tint", 1, 1, 1, 0);
        stage.job(9);
        stage.draw(earth);
        things();
        flying();
        stage.end_picture(0.78, 0.55);
        if (film) return;
        draw_set_halign(fa_center);
        demo_text(DEMO_W / 2, DEMO_H - 46, "Drag, or the arrow keys: go round. Space: wind", 20, #fff0d8);
        draw_set_halign(fa_left);
    };
    static clean = function()
    {
        if (surface_exists(page)) surface_free(page);
        vertex_delete_buffer(wood); vertex_delete_buffer(leaves); vertex_delete_buffer(earth); vertex_delete_buffer(dome); vertex_delete_buffer(slab);
        stage.free();
    };
}
