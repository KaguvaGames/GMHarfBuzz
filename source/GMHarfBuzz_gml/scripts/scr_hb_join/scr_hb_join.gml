// The page "Joining": letters come one by one, and the word takes a new shape with each of them. Every step is a text of its own that
// GMHarfBuzz shapes again: nothing here knows which letters join, or how.

function DemoJoin(_still) constructor
{
    title = "";
    film = obj_hb_app.reel != undefined;
    still = _still;
    stage = new HbStage();
    // language, its pieces in the order of writing, what it means, two colours of the studio, the colours of the pieces
    words = [
        ["ar", ["م", "ر", "ح", "ب", "ا"], "hello", #ffd9a8, #ffb98c, [ #e5364f, #ff7a2a, #f5b301, #1fa67a, #2b6fe0]],
        ["ur", ["م", "ح", "ب", "ت"], "love", #ffc4cf, #ff9fb4, [ #d61f5c, #8a35d0, #ff5a3c, #2b7be0]],
        ["ar", ["س", "ل", "ا", "م"], "peace", #bfe6ff, #8fc8f5, [ #1769d6, #12a4a0, #6b4be0, #f08a1c]],
        ["hi", ["न", "म", "स्", "ते"], "hello", #ffe29a, #ffc76a, [ #e2472f, #c42a86, #2f7de0, #159c6a]],
        ["bn", ["ব", "ন্", "ধু"], "friend", #c9f0cf, #98dcb4, [ #12875a, #e0562a, #3b5fe0]],
        ["th", ["ส", "วั", "ส", "ดี"], "hello", #dccbff, #b9a2f5, [ #6a3bd8, #e2408a, #f09a1a, #1b93c9]]
    ];
    first = 0;
    last = array_length(words) - 1;
    if (film && obj_hb_app.reel.name == "join") last = 2;
    if (film && obj_hb_app.reel.name == "marks") first = 3;
    nr = first;
    t = still ? 2.6 : 0;
    step_time = 0.42;
    cells = -1;
    made = -1;
    sizes = [];
    bits = [];
    hop = 0;
    joined = 0;
    slab = new HbModel().slices(os_browser == browser_not_a_browser ? 36 : 18).build();
    ball = new HbModel().ball(0, 0, 0, 1, 1, 1, -1, 10).build();
    var _m = new HbModel(), _s = 24, _n = 40, _rows = [];
    // the paper: flat in front, and up at the back
    for (var _i = 0; _i <= _n; _i++)
    {
        var _a = clamp((_i - 8) / 14, 0, 1) * 90, _z = 20 - min(_i, 8) * 3.2 - dsin(_a) * 6, _y = (1 - dcos(_a)) * 6 + max(0, _i - 22) * 1.2;
        array_push(_rows, [_y, _z, dcos(_a), dsin(_a)]);
    }
    for (var _i = 0; _i < _n; _i++)
    {
        var _p = _rows[_i], _q = _rows[_i + 1];
        _m.flat([[-_s, _p[0], _p[1]], [_s, _p[0], _p[1]], [-_s, _q[0], _q[1]], [_s, _q[0], _q[1]]], [0, (_p[2] + _q[2]) / 2, (_p[3] + _q[3]) / 2]);
    }
    paper = _m.build();

    static right_to_left = function(_w) { return _w[0] == "ar" || _w[0] == "ur"; };
    /// The word's steps in the left column of the texture, its single pieces in the right one
    static write = function()
    {
        if (surface_exists(cells) && made == nr) return;
        if (!surface_exists(cells)) cells = surface_create(2048, 3072);
        made = nr;
        var _w = words[nr], _f = demo_font_for(_w[0]), _size = _w[0] == "ur" ? 190 : 250, _text = "";
        sizes = [];
        surface_set_target(cells);
        draw_clear_alpha(c_black, 0);
        for (var _i = 0; _i < array_length(_w[1]); _i++)
        {
            _text += _w[1][_i];
            var _y = _i * HB_CELL_H + (_w[0] == "ur" ? 320 : 330);
            array_push(sizes, [hb_write(_f, _size, _text, 512, _y, _w[0]), hb_write(_f, _size, _w[1][_i], 1536, _y, _w[0])]);
        }
        surface_reset_target();
    };
    /// How long a word stays
    static length = function(_w) { return 0.25 + array_length(_w[1]) * step_time + 1.35; };
    static next = function(_way)
    {
        nr += _way;
        if (nr > last) nr = first;
        if (nr < first) nr = last;
        t = 0;
        joined = 0;
    };
    static burst = function(_x, _y, _color, _n)
    {
        repeat (_n) array_push(bits, { x: _x, y: _y, z: random_range(-0.2, 0.5), vx: random_range(-4, 4), vy: random_range(1.5, 7), vz: random_range(-1, 4.5), r: random_range(0.03, 0.085), color: _color, left: random_range(0.8, 1.4) });
    };
    static step = function()
    {
        var _dt = film ? 1 / 60 : min(delta_time / 1000000, 0.05);
        if (!film && !still)
        {
            if (keyboard_check_pressed(vk_right) || keyboard_check_pressed(vk_space)) next(1);
            if (keyboard_check_pressed(vk_left)) next(-1);
            if (mouse_check_button_pressed(mb_left) && device_mouse_y_to_gui(0) > 44) next(device_mouse_x_to_gui(0) < DEMO_W * 0.3 ? -1 : 1);
        }
        if (still) return;
        t += _dt;
        stage.time += _dt;
        for (var _i = array_length(bits) - 1; _i >= 0; _i--)
        {
            var _b = bits[_i];
            _b.left -= _dt;
            _b.vy -= 16 * _dt;
            _b.x += _b.vx * _dt;
            _b.y += _b.vy * _dt;
            _b.z += _b.vz * _dt;
            if (_b.y < _b.r) { _b.y = _b.r; _b.vy = abs(_b.vy) * 0.45; _b.vx *= 0.8; _b.vz *= 0.8; }
            if (_b.left <= 0) array_delete(bits, _i, 1);
        }
        if (t > length(words[nr]))
        {
            if (film && nr == last) { obj_hb_app.reel.finish(); return; }
            next(1);
        }
    };
    /// _draw: 0 shadows, 1 mirror, 2 picture
    static things = function()
    {
        var _w = words[nr], _n = array_length(_w[1]), _rtl = right_to_left(_w), _texture = surface_get_texture(cells), _scale = 7.2 / HB_CELL_W, _big = 2.5;
        var _whole = sizes[_n - 1][0] * _scale * _big, _leave = max(0, t - (length(_w) - 0.28)) / 0.28;
        // how many pieces have arrived
        var _here = clamp(floor((t - 0.25) / step_time) + 1, 0, _n), _since = t - 0.25 - (_here - 1) * step_time;
        if (!stage.casting && _here > joined && !still)
        {
            joined = _here;
            var _at = sizes[_here - 1][0] * _scale * _big - _whole / 2;
            burst(_rtl ? -_at : _at, 1.9, _w[5][_here - 1], _here == _n ? 40 : 14);
        }
        stage.set("u_low", 0.30, 0.22, 0.24, 0.9);
        stage.job(1);
        for (var _k = 0; _k < 2; _k++)
        {
            // the word so far; the next piece on its way
            var _i = _k == 0 ? _here - 1 : _here, _own = sizes[clamp(_i, 0, _n - 1)][_k] * _scale * _big, _x, _y = 1.55, _sx = 1, _sy = 1, _turn = 0, _z = 0;
            if (_i < 0 || _i >= _n) continue;
            if (_k == 0)
            {
                // its beginning stays where it is
                _x = _rtl ? _whole / 2 - _own / 2 : _own / 2 - _whole / 2;
                var _hit = max(0, 1 - _since / 0.55);
                _sx = 1 - 0.10 * _hit * dcos(_since * 900);
                _sy = 1 + 0.13 * _hit * dcos(_since * 900);
                if (_i == 0) _y += 0;
                _y += _leave * _leave * 7;
                _turn = _leave * 25;
                if (_i == _n - 1) _y += 0.25 * abs(dsin(max(0, _since - 0.15) * 330)) * exp(-max(0, _since - 0.15) * 2.4);
            }
            else
            {
                var _p = clamp(1 - ((0.25 + _i * step_time) - t) / step_time, 0, 1), _before = _i > 0 ? sizes[_i - 1][0] * _scale * _big : 0, _after = sizes[_i][0] * _scale * _big;
                var _to = _rtl ? _whole / 2 - _after + _own / 2 : -_whole / 2 + _after - _own / 2, _from = _to + (_rtl ? -1 : 1) * 7.5;
                _x = lerp(_from, _to, _p * _p);
                _y += 1.5 * dsin(_p * 180) + 1.2 * (1 - _p);
                _z = 1.6 * (1 - _p);
                _turn = (_rtl ? -1 : 1) * -38 * (1 - _p);
                if (_p <= 0.02) continue;
            }
            stage.color("u_tint", merge_color(_w[5][_i], _w[5][0], _k == 0 && _here == _n ? hb_ease((_since - 0.2) * 3) : 0), 0.03);
            stage.set("u_cell", _k * 0.5, _i * HB_CELL_H / 3072, 0.5, HB_CELL_H / 3072);
            // the baseline is 330 of 512 down from the top
            stage.place(_x, _y + 74 * _scale * _big * _sy, _z, 0, _turn * 0.6, _k == 0 ? 0 : _turn * 0.5, HB_CELL_W / 2 * _scale * _big * _sx, HB_CELL_H * _scale * _big * _sy, 0.62);
            stage.draw(slab, _texture);
        }
        stage.job(0);
        for (var _i = 0; _i < array_length(bits); _i++)
        {
            var _b = bits[_i], _r = _b.r * min(1, _b.left * 4);
            stage.color("u_tint", _b.color, 0.1);
            stage.place(_b.x, _b.y, _b.z, 0, 0, 0, _r, _r, _r);
            stage.draw(ball);
        }
    };
    static draw = function()
    {
        write();
        var _w = words[nr], _t = stage.time, _sun = { at: [0, 1.5, 0], to: [-0.45, 0.85, 0.62], size: 9, deep: 30, strong: 1.15, color: #fff0dc };
        stage.begin_shadows(_sun);
        things();
        stage.end_shadows();
        var _a = dsin(_t * 21 - 30) * 13, _far = 12.6;
        stage.begin_picture(_sun, [dsin(_a) * _far, 3.0 + 0.4 * dsin(_t * 30), dcos(_a) * _far], [0, 2.05, 0], 3.05, 0.5, 90);
        stage.set("u_high", 0.52, 0.55, 0.62);
        stage.mirror(true);
        things();
        stage.mirror(false);
        gpu_set_blendenable(true);
        stage.job(3);
        stage.color("u_tint", _w[3]);
        stage.color("u_more", _w[4]);
        stage.place(0, 0, 0, 0, 0, 0, 1, 1, 1);
        stage.draw(paper);
        gpu_set_blendenable(false);
        things();
        stage.end_picture(0.80, 0.35);
        if (film) return;
        draw_set_halign(fa_center);
        demo_text(DEMO_W / 2, DEMO_H - 58, $"{words[nr][2]}   (tap, or the arrow keys: the next word)", 20, #5a4038);
        draw_set_halign(fa_left);
    };
    static clean = function()
    {
        if (surface_exists(cells)) surface_free(cells);
        vertex_delete_buffer(slab);
        vertex_delete_buffer(ball);
        vertex_delete_buffer(paper);
        stage.free();
    };
}
