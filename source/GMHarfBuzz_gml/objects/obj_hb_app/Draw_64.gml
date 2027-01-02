draw_clear(DEMO_BACK);
if (!harfbuzz_is_ready() || page < 0) exit;
if (page == 3) ht_step();
if (scene != undefined) scene.draw();
if (scene != undefined && page >= 5 && scene.film) exit;
for (var _i = 0; _i < pages; _i++)
{
    var _w = DEMO_W / pages, _x = _i * _w;
    draw_set_color(_i == page ? DEMO_BLUE : DEMO_INK);
    draw_rectangle(_x + 2, 4, _x + _w - 3, 39, false);
    demo_text(_x + 12, 10, names[_i], 16, c_white);
}
var _title = "";
if (scene != undefined) _title = scene.title;
if (page == 4) _title = bench.title;
if (page == 3)
{
    var _t = global.ht, _n = array_length(_t.lines);
    demo_text(32, 48, $"{_t.passed} passed, {_t.failed} failed{_t.done ? "" : ", testing " + _t.part}", 24, _t.failed == 0 ? DEMO_BLUE : DEMO_RED, global.hb_fonts.bold);
    for (var _i = max(0, _n - 27); _i < _n; _i++) demo_text(32, 92 + (_i - max(0, _n - 27)) * 23, _t.lines[_i], 15);
}
else demo_text(32, 48, _title, 24, DEMO_BLUE, global.hb_fonts.bold);
if (page == 4) bench.draw();
