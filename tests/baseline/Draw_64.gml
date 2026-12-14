var _s = surface_create(1280, 1400), _widths = [];
surface_set_target(_s);
draw_clear(#202830);
for (var _i = 0; _i < array_length(samples); _i++)
{
    var _t = samples[_i];
    draw_set_font(-1);
    draw_text_color(10, _i * 72 + 8, _t.name, #ffcc66, #ffcc66, #ffcc66, #ffcc66, 1);
    draw_set_font(fonts[$ _t.win]);
    draw_text(10, _i * 72 + 30, _t.text);
    array_push(_widths, { name : _t.name, font : fonts[$ _t.win], width : string_width(_t.text) });
}
surface_reset_target();
if (++frame == 10)
{
    surface_save(_s, "draw_text.png");
    var _b = buffer_create(1024, buffer_grow, 1);
    buffer_write(_b, buffer_text, json_stringify(_widths));
    buffer_save(_b, "widths.json");
    buffer_delete(_b);
    game_end();
}
surface_free(_s);
