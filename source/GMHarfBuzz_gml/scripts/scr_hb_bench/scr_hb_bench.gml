// What texts cost. Each line is measured over many rounds within one frame, so the screen's 60 frames a second don't matter.

function HarfbuzzBench() constructor
{
    title = "Microseconds for one text (less is better)";
    lines = [];
    results = [];
    done = false;
    index = -2;
    surface = -1;
    layouts = [];
    font = -1;
    text = "The quick brown fox jumps over the lazy dog";
    arabic = "يولد جميع الناس أحرارًا متساوين في الكرامة والحقوق";
    long_text = "";
    count = 0;

    static tests = [
        ["draw_text, 43 letters, GameMaker's own (English only)", function(_i) { draw_text(10, _i mod 600, text); }, 1000],
        ["harfbuzz_draw_text, the same text every frame", function(_i) { harfbuzz_draw_text(10, _i mod 600, text); }, 1000],
        ["harfbuzz_layout_draw, a layout of your own", function(_i) { harfbuzz_layout_draw(layouts[0], 10, _i mod 600); }, 1000],
        ["draw_text, a number that changes every frame", function(_i) { draw_text(10, _i mod 600, $"Score {count++}"); }, 500],
        ["harfbuzz_draw_text, a number that changes every frame", function(_i) { harfbuzz_draw_text(10, _i mod 600, $"Score {count++}"); }, 500],
        ["harfbuzz_draw_text, an Arabic sentence", function(_i) { harfbuzz_draw_text(10, _i mod 600, arabic); }, 1000],
        ["draw_text_ext, 2,000 letters in 18 lines", function(_i) { draw_text_ext(10, 0, long_text, -1, 900); }, 60],
        ["harfbuzz_draw_text_ext, 2,000 letters in lines", function(_i) { harfbuzz_draw_text_ext(10, 0, long_text, -1, 900); }, 200],
        ["harfbuzz_layout_set_text and size: 43 English letters", function(_i) { harfbuzz_layout_set_text(layouts[1], text + string(count++)); harfbuzz_layout_get_size(layouts[1]); }, 500],
        ["harfbuzz_layout_set_text and size: an Arabic sentence", function(_i) { harfbuzz_layout_set_text(layouts[1], arabic + string(count++)); harfbuzz_layout_get_size(layouts[1]); }, 500],
        ["harfbuzz_layout_set_text and size: 2,000 letters", function(_i) { harfbuzz_layout_set_text(layouts[1], long_text + string(count++)); harfbuzz_layout_get_size(layouts[1]); }, 60],
        ["a new letter's picture (Chinese, 48 pixels)", function(_i) { harfbuzz_preload(global.hb_fonts.notosanssc, 48, string_char_at("人生而自由在尊严和权利上律平等", 1 + _i)); }, 15]];

    static step = function()
    {
        if (done) return;
        index++;
        if (index < 0) return;
        if (index == 0)
        {
            font = global.hb_fonts.notosans;
            repeat (45) long_text += text + " ";
            layouts = [harfbuzz_layout_create(global.hb_fonts.notosans, 20, text), harfbuzz_layout_create(global.hb_fonts.all, 20, text)];
        }
        if (index < array_length(tests) * 2) return;
        done = true;
        harfbuzz_layout_destroy(layouts[0]);
        harfbuzz_layout_destroy(layouts[1]);
    }
    /// Called in a Draw event: one test each second frame
    static draw = function()
    {
        if (!done && index >= 0 && index mod 2 == 1)
        {
            var _t = tests[index div 2], _f = method(self, _t[1]), _rounds = _t[2];
            if (!surface_exists(surface)) surface = surface_create(1024, 700);
            draw_set_color(c_white);
            draw_set_font(-1);
            harfbuzz_draw_set_font(global.hb_fonts.all, 20);
            surface_set_target(surface);
            draw_clear(c_black);
            if (index div 2 == array_length(tests) - 1) harfbuzz_atlas_clear();
            else repeat (3) _f(0); // the first one makes what is kept
            var _best = infinity;
            repeat (index div 2 == array_length(tests) - 1 ? 1 : 3)
            {
                var _from = get_timer();
                for (var _i = 0; _i < _rounds; _i++) _f(_i);
                _best = min(_best, (get_timer() - _from) / _rounds);
            }
            surface_reset_target();
            array_push(lines, $"{_t[0]}: {string_format(_best, 1, 1)} us");
            array_push(results, [_t[0], string_format(_best, 1, 1)]);
            show_debug_message($"HB: {lines[array_length(lines) - 1]}");
        }
        for (var _i = 0; _i < array_length(results); _i++)
        {
            demo_text(32, 100 + _i * 38, results[_i][0], 20);
            draw_set_halign(fa_right);
            demo_text(900, 100 + _i * 38, results[_i][1], 20, DEMO_RED, global.hb_fonts.bold);
            draw_set_halign(fa_left);
        }
    }
    static clean = function() { if (surface_exists(surface)) surface_free(surface); }
}
