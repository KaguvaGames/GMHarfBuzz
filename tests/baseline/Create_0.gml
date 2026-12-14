window_set_size(1280, 1400);
surface_resize(application_surface, 1280, 1400);
display_set_gui_size(1280, 1400);
var _b = buffer_load("samples.json");
samples = json_parse(buffer_read(_b, buffer_text));
buffer_delete(_b);
fonts = {};
frame = 0;
// 24 points are 32 pixels at 96 dpi
for (var _i = 0; _i < array_length(samples); _i++)
{
    var _f = samples[_i].win;
    if (!struct_exists(fonts, _f)) fonts[$ _f] = font_add(_f, 24, false, false, 32, 0x1FFFF);
}
