/// @desc Pages and the autotest
if (!harfbuzz_is_ready()) exit; // a browser loads the library
if (!started && !autotest) 
{
    if (reel != undefined) open_page(clips[$ reel.name]);
    else open_page(os_browser == browser_not_a_browser && environment_get_variable("GMHARFBUZZ_SHOW") != "" ? 5 : 0);
}
started = true;
if (!autotest)
{
    for (var _i = 0; _i < pages; _i++) if (keyboard_check_pressed(vk_f1 + _i)) open_page(_i);
    if (mouse_check_button_pressed(mb_left) && device_mouse_y_to_gui(0) < 44) open_page(clamp(device_mouse_x_to_gui(0) div (DEMO_W / pages), 0, pages - 1));
}
else
{
    frames++;
    if (turn < 0 && frames < 30) exit; // let the window appear
    var _over = turn < 0 || ((page < 3 || page > 4) && frames > 40) || (page == 3 && global.ht.done && frames > 5) || (page == 4 && bench.done);
    if (frames == 5 && page == 1) scene.time = 250;
    if (frames == 5 && page == 2)
    {
        // what a player would do
        scene.place(harfbuzz_layout_hit(scene.layout, 5, 5), false);
        repeat (9) scene.go(HarfbuzzMove.Right, false);
        scene.go(HarfbuzzMove.Down, false);
        scene.go(HarfbuzzMove.Up, false);
        demo_good = scene.index == 9;
        scene.replace("_");
        scene.anchor = scene.index - 1;
        scene.replace("");
        demo_good = demo_good && string_pos("_", scene.text) == 0;
        scene.index = 29;
        scene.anchor = 10;
    }
    if (frames > 5 && page == 2) scene.blink = 0;
    if (_over)
    {
        if (turn >= 0)
        {
            if (!hold) { hold = true; shot = ["languages", "styles", "carets", "tests", "benchmark", "neon", "joining", "planet", "tree"][page]; exit; } // one more frame for the picture
            hold = false;
        }
        turn++;
        frames = 0;
        if (turn < array_length(order)) open_page(order[turn]);
        else
        {
            var _t = global.ht, _text = $"{harfbuzz_get_version()} on os {os_type}, browser {os_browser}\n";
            if (!demo_good) { _t.failed++; array_push(_t.lines, "  FAILED demo pages"); } else _t.passed++;
            var _result = _t.failed == 0 ? "PASS" : "FAIL";
            for (var _i = 0; _i < array_length(_t.lines); _i++) _text += _t.lines[_i] + "\n";
            for (var _i = 0; _i < array_length(bench.lines); _i++) _text += "BENCH " + bench.lines[_i] + "\n";
            _text += $"{_t.passed} passed, {_t.failed} failed\nRESULT={_result}\n";
            show_debug_message($"HB: {_t.passed} passed, {_t.failed} failed RESULT={_result}");
            autotest = false;
            if (os_browser == browser_not_a_browser)
            {
                var _f = file_text_open_write("gmharfbuzz_autotest_log.txt");
                file_text_write_string(_f, _text);
                file_text_close(_f);
                game_end();
            }
            exit;
        }
    }
}
if (scene != undefined) scene.step();
if (page == 4 && !bench.done) bench.step();
