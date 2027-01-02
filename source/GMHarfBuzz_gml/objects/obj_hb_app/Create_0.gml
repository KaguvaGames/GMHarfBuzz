/// The demo's controller: shows one page at a time, and runs the autotest
names = ["F1 Languages", "F2 Styles", "F3 Carets", "F4 Tests", "F5 Benchmark", "F6 Neon", "F7 Joining", "F8 Planet", "F9 Tree"];
page = -1;
pages = array_length(names);
// Film clips: GMHARFBUZZ_SHOW = street, wall, join, marks, planet, tree or leaves (HbReel in scr_hb_stage)
reel = undefined;
clips = { street: 5, wall: 5, join: 6, marks: 6, planet: 7, tree: 8, leaves: 8 };
var _show = os_browser == browser_not_a_browser ? environment_get_variable("GMHARFBUZZ_SHOW") : "";
if (_show != "" && variable_struct_exists(clips, string_split(_show, "-")[0])) reel = new HbReel(_show);
scene = undefined;
bench = undefined;
display_set_gui_size(DEMO_W, DEMO_H);
if (os_browser == browser_not_a_browser && os_type != os_android && os_type != os_ios) window_set_size(DEMO_W, DEMO_H);
surface_resize(application_surface, DEMO_W, DEMO_H);

open_page = function(_page)
{
    if (scene != undefined) scene.clean();
    scene = undefined;
    page = _page;
    demo_fonts();
    if (_page == 0) scene = new DemoLanguages();
    else if (_page == 1) scene = new DemoStyles();
    else if (_page == 2) scene = new DemoCaret();
    else if (_page == 3) { if (!variable_global_exists("ht") || global.ht.done) ht_start(); }
    else if (_page == 5) scene = new DemoNeon(autotest);
    else if (_page == 6) scene = new DemoJoin(autotest);
    else if (_page == 7) scene = new DemoPlanet(autotest);
    else if (_page == 8) scene = new DemoTree(autotest);
    else if (bench == undefined || bench.done) bench = new HarfbuzzBench();
};

// Unattended run: GMHARFBUZZ_AUTOTEST=1, the argument -autotest, or ?autotest=1 in a browser: tests, pictures of the pages, the
// benchmark, then the log file, and the game ends
autotest = DEMO_AUTOTEST || (os_browser == browser_not_a_browser && environment_get_variable("GMHARFBUZZ_AUTOTEST") != "");
for (var _i = 0; _i <= parameter_count(); _i++) if (string_pos("autotest", parameter_string(_i)) > 0) autotest = true;
order = [3, 0, 1, 2, 4, 5, 6, 7, 8];
turn = -1;
shot = "";
hold = false;
frames = 0;
demo_good = true;
started = false;
if (autotest) exception_unhandled_handler(function(_e)
{
    show_debug_message($"HB: exception {_e.longMessage}");
    if (os_browser == browser_not_a_browser)
    {
        var _f = file_text_open_write("gmharfbuzz_autotest_log.txt");
        if (variable_global_exists("ht")) for (var _i = 0; _i < array_length(global.ht.lines); _i++) file_text_write_string(_f, global.ht.lines[_i] + "\n");
        file_text_write_string(_f, $"{_e.longMessage}\nRESULT=FAIL\n");
        file_text_close(_f);
    }
    return 1;
});
