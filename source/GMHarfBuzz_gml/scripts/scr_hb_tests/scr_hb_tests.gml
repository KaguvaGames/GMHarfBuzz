// The autotest: calls every function of GMHarfBuzz. What it reads also goes into one checksum (HASH), which must be the same on every platform.
// Glyphs and places are compared with those that HarfBuzz's own program hb-shape gives for the same fonts (tools/make_reference.py).

function ht_start()
{
    random_set_seed(1);
    global.ht = { passed: 0, failed: 0, lines: [], part: "", index: -1, done: false, hash: "", waiting: undefined, since: 0, before: 0, bad: 0, time: 0, got: undefined, pixels: -1, w: 0, h: 0 };
    global.ht.parts = [
        ["general", ht_general], ["fonts", ht_fonts], ["glyphs against hb-shape", ht_reference], ["features and variations", ht_features], ["breaks", ht_breaks], ["words", ht_words],
        ["layouts", ht_layouts], ["options", ht_options], ["styles", ht_styles], ["right to left", ht_rtl], ["carets", ht_carets], ["selections", ht_selections],
        ["errors", ht_errors], ["drawing", ht_drawing], ["drawing in colour", ht_colors], ["drawing moved and turned", ht_transform], ["outlines and shadows", ht_effects],
        ["emoji", ht_emoji], ["lost pages", ht_lost], ["full pages", ht_pages], ["many texts", ht_many], ["fonts of fonts", ht_lifetimes], ["shaders", ht_shaders], ["shutdown", ht_shutdown]];
}

/// Call every frame in a Draw event until global.ht.done. A part may give back a function: it is called every frame until it returns true
function ht_step()
{
    var _t = global.ht;
    if (_t.done) return;
    if (_t.waiting != undefined)
    {
        var _f = _t.waiting, _over = false;
        try { _over = _f(); } catch (_e) { ht_ok(false, $"stopped: {_e.longMessage}"); _over = true; }
        if (!_over && current_time - _t.since > 60000) { ht_ok(false, "nothing came for a minute"); _over = true; }
        if (!_over) return;
        _t.waiting = undefined;
        ht_part_end();
        return;
    }
    _t.index++;
    if (_t.index >= array_length(_t.parts))
    {
        _t.part = "";
        _t.done = true;
        if (_t.pixels != -1) buffer_delete(_t.pixels);
        ht_log($"HASH {_t.hash}");
        return;
    }
    _t.part = _t.parts[_t.index][0];
    _t.before = _t.passed + _t.failed;
    _t.bad = _t.failed;
    _t.time = get_timer();
    _t.since = current_time;
    var _f = _t.parts[_t.index][1];
    try { _t.waiting = _f(); } catch (_e) { ht_ok(false, $"stopped: {_e.longMessage}"); _t.waiting = undefined; }
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_color(c_white);
    draw_set_alpha(1);
    if (_t.waiting == undefined) ht_part_end();
}

function ht_part_end()
{
    var _t = global.ht;
    ht_log($"{_t.part}: {_t.passed + _t.failed - _t.before} checks, {_t.failed - _t.bad} failed, {(get_timer() - _t.time) div 1000} ms, {string_copy(_t.hash, 1, 8)}");
}

function ht_log(_line) { array_push(global.ht.lines, _line); show_debug_message("HB: " + _line); }

function ht_ok(_good, _what)
{
    if (_good) { global.ht.passed++; return true; }
    global.ht.failed++;
    ht_log($"  FAILED {global.ht.part}: {_what}   [{harfbuzz_last_error_code()} {harfbuzz_last_error()}]");
    return false;
}

/// A value as text that is the same everywhere: numbers to a hundredth
function ht_text(_v)
{
    if (is_bool(_v)) return _v ? "1.00" : "0.00";
    if (is_numeric(_v)) { var _s = string_format(round(_v * 100) / 100, 1, 2); return _s == "-0.00" ? "0.00" : _s; }
    if (is_array(_v)) { var _s = "["; for (var _i = 0; _i < array_length(_v); _i++) _s += (_i > 0 ? "," : "") + ht_text(_v[_i]); return _s + "]"; }
    return string(_v);
}

/// Into the checksum only
function ht_hash(_v) { global.ht.hash = md5_string_utf8(global.ht.hash + ht_text(_v)); }

function ht_is(_value, _expected, _what)
{
    var _a = ht_text(_value), _b = ht_text(_expected);
    global.ht.hash = md5_string_utf8(global.ht.hash + _a);
    return ht_ok(_a == _b, $"{_what}: got |{string_copy(_a, 1, 300)}|, expected |{string_copy(_b, 1, 300)}|");
}

function ht_near(_value, _expected, _by, _what) { return ht_ok(abs(_value - _expected) <= _by, $"{_what}: got {_value}, expected {_expected}, at most {_by} away"); }

/// The call before this must have failed with this HarfbuzzError
function ht_code(_expected, _what) { return ht_ok(harfbuzz_last_error_code() == _expected && (_expected == HarfbuzzError.Ok) == (harfbuzz_last_error() == ""), $"{_what}: expected the code {_expected}"); }

/// A layout with options by number: ht_layout(text, [HarfbuzzOption.Width, 200])
function ht_layout(_text, _options = [], _size = 32, _font = undefined)
{
    var _l = harfbuzz_layout_create(_font ?? demo_fonts().all, _size, _text);
    for (var _i = 0; _i + 1 < array_length(_options); _i += 2) harfbuzz_layout_set_option(_l, _options[_i], _options[_i + 1]);
    return _l;
}

// ---------------------------------------------------------------------------------------------------------------------
function ht_general()
{
    ht_is(harfbuzz_get_version(), "GMHarfBuzz 1.0.0 (HarfBuzz 15.2.0)", "version");
    ht_ok(harfbuzz_is_ready(), "ready");
    ht_is(harfbuzz_text_is_right_to_left("(123) שלום hello"), true, "Hebrew first");
    ht_is(harfbuzz_text_is_right_to_left("hello שלום"), false, "English first");
    ht_is(harfbuzz_text_is_right_to_left("123"), false, "no letters");
    global.ht.got = { n: 0 };
    ht_is(harfbuzz_on_ready(function() { global.ht.got.n++; }), 0, "harfbuzz_on_ready");
    return function() { if (global.ht.got.n == 0) return false; ht_is(global.ht.got.n, 1, "the callback came once"); return true; };
}

function ht_fonts()
{
    var _f = demo_fonts(), _names = struct_get_names(_f);
    array_sort(_names, true);
    for (var _i = 0; _i < array_length(_names); _i++) ht_ok(struct_get(_f, _names[_i]) > 0, $"font {_names[_i]}");
    var _n = harfbuzz_font_get_info(_f.notosans);
    ht_is([_n.family, _n.units, _n.ascender, _n.descender, _n.line_gap, _n.faces, _n.variable, _n.has_color], ["Noto Sans", 1000, 1.069, 0.293, 0, 1, true, false], "Noto Sans");
    ht_ok(_n.glyphs > 1000, $"{_n.glyphs} glyphs");
    ht_is(harfbuzz_font_get_info(_f.notocoloremoji).has_color, true, "colours (COLR)");
    ht_is(harfbuzz_font_get_info(_f.notocoloremoji_pictures).has_color, true, "colours (pictures)");
    ht_is(harfbuzz_font_get_info(_f.notosanshebrew).variable, false, "an ordinary font");
    var _axes = harfbuzz_font_get_axes(_f.notosans);
    if (ht_ok(array_length(_axes) == 1, "one axis")) ht_is([_axes[0].tag, _axes[0].name, _axes[0].lowest, _axes[0].standard, _axes[0].highest], ["wght", "Weight", 100, 400, 900], "the weight axis");
    ht_is(array_length(harfbuzz_font_get_axes(_f.notosanshebrew)), 0, "no axes");
    var _alone = harfbuzz_font_add("gmharfbuzz/notosans.ttf");
    ht_is(harfbuzz_font_get_missing(_alone, "aא bא丂 ć"), "א丂", "missing letters");
    harfbuzz_font_destroy(_alone);
    ht_is(harfbuzz_font_get_missing(_f.all, "Hello שלום नमस्ते"), "", "nothing is missing");
    // not fonts
    var _b = buffer_create(64, buffer_fixed, 1);
    buffer_write(_b, buffer_string, "this is not a font");
    ht_is(harfbuzz_font_create(_b, 0, -1, 0), 0, "not a font");
    ht_code(HarfbuzzError.NotAFont, "not a font");
    ht_is(harfbuzz_font_create(_b, 60, 20, 0), 0, "outside the buffer");
    ht_code(HarfbuzzError.InvalidArgument, "outside the buffer");
    buffer_delete(_b);
    ht_is(harfbuzz_font_add("gmharfbuzz/no_such_font.ttf"), 0, "no such file");
    // a font inside a larger buffer, and a damaged one
    var _file = buffer_load("gmharfbuzz/notosanshebrew.ttf"), _size = buffer_get_size(_file), _two = buffer_create(_size + 100, buffer_fixed, 1);
    buffer_copy(_file, 0, _size, _two, 77);
    var _inside = harfbuzz_font_create(_two, 77, _size, 0);
    ht_ok(_inside > 0, "a font inside a larger buffer");
    ht_is(harfbuzz_font_get_info(_inside).family, "Noto Sans Hebrew", "its name");
    ht_is(harfbuzz_font_create(_two, 77, _size, 1), 0, "the second font of a file with one");
    ht_code(HarfbuzzError.NotAFont, "the second font of a file with one");
    ht_is(harfbuzz_font_create(_two, 77, 2000, 0), 0, "half a font");
    for (var _i = 0; _i < 400; _i++) buffer_poke(_two, 77 + irandom(_size - 1), buffer_u8, irandom(255));
    var _broken = harfbuzz_font_create(_two, 77, _size, 0); // may open: it must only never crash
    if (_broken > 0)
    {
        var _l = ht_layout("שלום", [], 32, _broken);
        __harfbuzz_mesh_prepare(_l, 1);
        harfbuzz_layout_destroy(_l);
        harfbuzz_font_destroy(_broken);
    }
    ht_ok(true, "a damaged font");
    ht_is(harfbuzz_font_destroy(_inside), 0, "destroy");
    ht_is(harfbuzz_font_exists(_inside), false, "destroyed");
    ht_is(harfbuzz_font_destroy(_inside), HarfbuzzError.InvalidHandle, "destroyed twice");
    buffer_delete(_file);
    buffer_delete(_two);
}

/// Every sample, glyph by glyph
function ht_reference()
{
    var _b = buffer_load("gmharfbuzz/reference.json"), _all = json_parse(buffer_read(_b, buffer_string));
    buffer_delete(_b);
    ht_ok(array_length(_all) >= 25, "reference.json");
    var _count = 0;
    for (var _i = 0; _i < array_length(_all); _i++)
    {
        var _r = _all[_i], _font = struct_get(demo_fonts(), _r.font), _own = 0;
        if (_r.axes != "") { _own = harfbuzz_font_create_variation(_font, _r.axes); _font = _own; }
        var _g = harfbuzz_shape(_font, _r.text, _r.rtl ? HarfbuzzDirection.RightToLeft : HarfbuzzDirection.LeftToRight, _r.script_tag, _r.language, _r.features);
        var _got = [];
        for (var _k = 0; _k < array_length(_g); _k++) array_push(_got, _g[_k].glyph, _g[_k].cluster, _g[_k].x_offset, _g[_k].y_offset, _g[_k].x_advance, _g[_k].y_advance);
        ht_is(_got, _r.glyphs, $"{_r.title} ({_r.font})");
        _count += array_length(_g);
        if (_own > 0) harfbuzz_font_destroy(_own);
    }
    ht_log($"  {_count} glyphs of {array_length(_all)} texts");
}

function ht_features()
{
    var _f = demo_fonts().notosans;
    var _own = harfbuzz_font_create_variation(_f, "wght=400");
    ht_is(array_length(harfbuzz_shape(_own, "ffi")), 1, "a ligature");
    ht_is(harfbuzz_font_set_features(_own, "liga=0"), 0, "harfbuzz_font_set_features");
    ht_is(array_length(harfbuzz_shape(_own, "ffi")), 3, "no ligature");
    ht_is(array_length(harfbuzz_shape(_own, "ffi", HarfbuzzDirection.Auto, "", "", "liga")), 1, "a ligature again");
    ht_is(harfbuzz_font_set_features(_own, "nonsense=yes"), HarfbuzzError.InvalidArgument, "not a feature");
    ht_is(harfbuzz_font_set_features(_own, ""), 0, "the usual features");
    var _wide = [];
    for (var _w = 100; _w <= 900; _w += 200)
    {
        var _v = harfbuzz_font_create_variation(_f, $"wght={_w}"), _l = ht_layout("weight", [], 100, _v);
        array_push(_wide, harfbuzz_layout_get_size(_l).width);
        harfbuzz_layout_destroy(_l);
        harfbuzz_font_destroy(_v);
    }
    for (var _i = 1; _i < 5; _i++) ht_ok(_wide[_i] > _wide[_i - 1], $"heavier is wider: {_wide}");
    ht_hash(_wide);
    ht_is(harfbuzz_font_create_variation(_f, "abcd=3"), 0, "no such axis");
    ht_code(HarfbuzzError.InvalidArgument, "no such axis");
    ht_is(harfbuzz_font_create_variation(demo_fonts().notosanshebrew, "wght=700"), 0, "not a variable font");
    var _bold = harfbuzz_font_create_styled(_own, 0.04, 0.2), _a = ht_layout("bold", [], 100, _own), _b = ht_layout("bold", [], 100, _bold);
    ht_ok(harfbuzz_layout_get_size(_b).width > harfbuzz_layout_get_size(_a).width, "made bold");
    harfbuzz_layout_destroy(_a);
    harfbuzz_layout_destroy(_b);
    harfbuzz_font_destroy(_own);
    harfbuzz_font_destroy(_bold);
}

function ht_breaks()
{
    ht_is(harfbuzz_text_get_breaks("ab c", HarfbuzzBreak.Letter), [1, 2, 3, 4], "letters");
    ht_is(harfbuzz_text_get_breaks("éx", HarfbuzzBreak.Letter), [2, 3], "a letter with a mark");
    ht_is(harfbuzz_text_get_breaks("नमस्ते", HarfbuzzBreak.Letter), [1, 2, 6], "syllables");
    ht_is(harfbuzz_text_get_breaks("Hello, big world", HarfbuzzBreak.Word), [5, 6, 7, 10, 11, 16], "words");
    ht_is(harfbuzz_text_get_breaks("Hello, big world", HarfbuzzBreak.Line), [7, 11, 16], "lines");
    ht_is(harfbuzz_text_get_breaks("日本、語。", HarfbuzzBreak.Line), [1, 3, 5], "Japanese lines");
    ht_is(harfbuzz_text_get_breaks("a\nb", HarfbuzzBreak.Line), [2, 3], "line ends");
    ht_is(harfbuzz_text_get_breaks("", HarfbuzzBreak.Line), [], "nothing");
    ht_is(harfbuzz_text_get_breaks("a👨‍👩‍👧‍👦🇲🇽b", HarfbuzzBreak.Letter), [1, 8, 10, 11], "emoji");
    ht_is(array_length(harfbuzz_text_get_breaks("abc", 7)), 0, "no such kind");
    ht_code(HarfbuzzError.InvalidArgument, "no such kind");
    // far more than one of extgen's answers holds
    var _long = string_repeat("word ", 4000);
    ht_is(array_length(harfbuzz_text_get_breaks(_long, HarfbuzzBreak.Letter)), 20000, "a long text");
}

function ht_words()
{
    // demo_fonts has loaded the lists
    ht_is(harfbuzz_text_get_breaks("สวัสดีชาวโลก", HarfbuzzBreak.Line, "th"), [6, 9, 12], "Thai");
    ht_is(harfbuzz_text_get_breaks("មនុស្សទាំងអស់", HarfbuzzBreak.Line, "km"), [6, 13], "Khmer");
    ht_hash(harfbuzz_text_get_breaks("มนุษย์ทั้งหลายเกิดมามีอิสระและเสมอภาคกัน", HarfbuzzBreak.Word, "th"));
    ht_hash(harfbuzz_text_get_breaks("လူတိုင်းသည် တူညီ လွတ်လပ်သော", HarfbuzzBreak.Line, "my"));
    var _b = buffer_create(40, buffer_fixed, 1);
    ht_is(harfbuzz_words_add(_b, 0, 40), HarfbuzzError.InvalidArgument, "not a word list");
    ht_ok(!harfbuzz_words_load("gmharfbuzz/nothing.hbwords"), "no such file");
    buffer_delete(_b);
}

function ht_layouts()
{
    var _l = ht_layout("Hello"), _s = harfbuzz_layout_get_size(_l);
    ht_is([_s.lines, _s.missing, _s.truncated, _s.right_to_left], [1, 0, false, false], "one line");
    var _g = harfbuzz_layout_get_glyphs(_l), _w = 0;
    for (var _i = 0; _i < array_length(_g); _i++) _w += _g[_i].advance;
    ht_is(array_length(_g), 5, "five glyphs");
    ht_near(_s.width, _w, 0.01, "the width of the glyphs");
    ht_near(_s.height, (1.069 + 0.293) * 32, 0.01, "the height of the font");
    ht_hash([_s.width, _s.height]);
    ht_is(harfbuzz_layout_set_text(_l, "two\nlines\r\nand three"), 0, "another text");
    var _k = harfbuzz_layout_get_lines(_l);
    ht_is([array_length(_k), _k[0].first, _k[0].last, _k[1].first, _k[1].last, _k[2].first, _k[2].last], [3, 0, 4, 4, 11, 11, 20], "three lines");
    ht_is(harfbuzz_layout_set_text(_l, ""), 0, "no text");
    _s = harfbuzz_layout_get_size(_l);
    ht_is([_s.width, _s.lines], [0, 1], "an empty text has a line");
    ht_ok(_s.height > 40, "and a height");
    ht_is(array_length(harfbuzz_layout_get_glyphs(_l)), 0, "and no glyphs");
    harfbuzz_layout_destroy(_l);
    // all samples
    var _all = demo_samples();
    for (var _i = 0; _i < array_length(_all); _i++)
    {
        _l = ht_layout(_all[_i][2], [HarfbuzzOption.Width, 300], 24);
        harfbuzz_layout_set_language(_l, _all[_i][1]);
        _s = harfbuzz_layout_get_size(_l);
        ht_ok(_s.missing == 0 && _s.width <= 300.01, $"{_all[_i][0]}: {_s.missing} missing, {_s.width} wide");
        _g = harfbuzz_layout_get_glyphs(_l);
        var _places = [];
        for (var _j = 0; _j < array_length(_g); _j++) array_push(_places, _g[_j].glyph, _g[_j].cluster, _g[_j].line, _g[_j].left, _g[_j].baseline);
        ht_hash(_places);
        _k = harfbuzz_layout_get_lines(_l);
        for (var _j = 1; _j < array_length(_k); _j++) if (_k[_j].first != _k[_j - 1].last) ht_ok(false, $"{_all[_i][0]}: a hole between lines");
        harfbuzz_layout_destroy(_l);
    }
    ht_for_browser();
    // a letter that no font has
    _l = ht_layout("a" + chr(0x2E9D) + "b", [], 32, demo_fonts().notosanshebrew);
    ht_ok(harfbuzz_layout_get_size(_l).missing >= 1, "a box for a missing letter");
    harfbuzz_layout_destroy(_l);
}

/// Widths and line ends for tests/browser/compare.py, which asks a browser for the same
function ht_for_browser()
{
    if (os_browser != browser_not_a_browser) return;
    var _all = demo_samples(), _out = [];
    for (var _i = 0; _i < array_length(_all); _i++)
    {
        var _rtl = array_contains(["ar", "fa", "ur", "he"], _all[_i][1]), _l = ht_layout(_all[_i][2], [HarfbuzzOption.Direction, _rtl ? HarfbuzzDirection.RightToLeft : HarfbuzzDirection.LeftToRight], 100, demo_font_for(_all[_i][1]));
        harfbuzz_layout_set_language(_l, _all[_i][1]);
        var _one = { name: _all[_i][0], lang: _all[_i][1], text: _all[_i][2], rtl: _rtl, width: harfbuzz_layout_get_size(_l).width, widths: [1000, 700, 450], lines: [] };
        for (var _k = 0; _k < 3; _k++)
        {
            harfbuzz_layout_set_option(_l, HarfbuzzOption.Width, _one.widths[_k]);
            var _lines = harfbuzz_layout_get_lines(_l), _ends = [];
            for (var _j = 0; _j < array_length(_lines); _j++) array_push(_ends, _lines[_j].last);
            array_push(_one.lines, _ends);
        }
        harfbuzz_layout_destroy(_l);
        array_push(_out, _one);
    }
    var _f = file_text_open_write("gmharfbuzz_autotest_layouts.json");
    file_text_write_string(_f, json_stringify(_out));
    file_text_close(_f);
}

function ht_options()
{
    var _text = "The quick brown fox jumps over the lazy dog", _l = ht_layout(_text);
    var _all = [[HarfbuzzOption.Width, 200], [HarfbuzzOption.Align, HarfbuzzAlign.Right], [HarfbuzzOption.Direction, 2], [HarfbuzzOption.Wrap, 1], [HarfbuzzOption.LineHeight, 50],
                [HarfbuzzOption.LetterSpacing, -1.5], [HarfbuzzOption.WordSpacing, 4], [HarfbuzzOption.MaxLines, 3], [HarfbuzzOption.TabWidth, 90]];
    for (var _i = 0; _i < array_length(_all); _i++)
    {
        ht_is(harfbuzz_layout_get_option(_l, _all[_i][0]), 0, $"option {_all[_i][0]} at first");
        ht_is(harfbuzz_layout_set_option(_l, _all[_i][0], _all[_i][1]), 0, $"option {_all[_i][0]}");
        ht_is(harfbuzz_layout_get_option(_l, _all[_i][0]), _all[_i][1], $"option {_all[_i][0]} after that");
    }
    ht_is(harfbuzz_layout_set_option(_l, 99, 1), HarfbuzzError.InvalidArgument, "no such option");
    ht_is(harfbuzz_layout_set_option(_l, HarfbuzzOption.Align, 9), HarfbuzzError.InvalidArgument, "no such alignment");
    harfbuzz_layout_destroy(_l);

    _l = ht_layout(_text, [HarfbuzzOption.Width, 200]);
    var _k = harfbuzz_layout_get_lines(_l);
    ht_ok(array_length(_k) >= 4, $"{array_length(_k)} lines");
    for (var _i = 0; _i < array_length(_k); _i++) ht_ok(_k[_i].width <= 200.01 && _k[_i].left == 0, "a line fits");
    harfbuzz_layout_set_option(_l, HarfbuzzOption.Align, HarfbuzzAlign.Right);
    _k = harfbuzz_layout_get_lines(_l);
    for (var _i = 0; _i < array_length(_k); _i++) ht_near(_k[_i].left + _k[_i].width, 200, 0.01, "on the right");
    harfbuzz_layout_set_option(_l, HarfbuzzOption.Align, HarfbuzzAlign.Center);
    _k = harfbuzz_layout_get_lines(_l);
    for (var _i = 0; _i < array_length(_k); _i++) ht_near(_k[_i].left * 2 + _k[_i].width, 200, 0.01, "in the middle");
    harfbuzz_layout_set_option(_l, HarfbuzzOption.Align, HarfbuzzAlign.Justify);
    _k = harfbuzz_layout_get_lines(_l);
    for (var _i = 0; _i < array_length(_k) - 1; _i++) ht_near(_k[_i].width, 200, 0.01, "justified");
    ht_ok(_k[array_length(_k) - 1].width < 199, "but not the last line");
    harfbuzz_layout_set_option(_l, HarfbuzzOption.MaxLines, 2);
    var _s = harfbuzz_layout_get_size(_l);
    ht_is([_s.lines, _s.truncated], [2, true], "cut after two lines");
    ht_ok(_s.width <= 200.01, "with room for the dots");
    harfbuzz_layout_set_option(_l, HarfbuzzOption.MaxLines, 0);
    harfbuzz_layout_set_option(_l, HarfbuzzOption.LineHeight, 50);
    _k = harfbuzz_layout_get_lines(_l);
    ht_is([_k[1].top, _k[2].top, _k[2].baseline - _k[1].baseline], [50, 100, 50], "line height");
    harfbuzz_layout_set_option(_l, HarfbuzzOption.Wrap, HarfbuzzWrap.None);
    ht_is(harfbuzz_layout_get_size(_l).lines, 1, "no wrap");
    var _w = harfbuzz_layout_get_size(_l).width;
    harfbuzz_layout_set_option(_l, HarfbuzzOption.LetterSpacing, 2);
    ht_near(harfbuzz_layout_get_size(_l).width, _w + 2 * string_length(_text), 0.1, "space between letters");
    harfbuzz_layout_set_option(_l, HarfbuzzOption.LetterSpacing, 0);
    harfbuzz_layout_set_option(_l, HarfbuzzOption.WordSpacing, 10);
    ht_near(harfbuzz_layout_get_size(_l).width, _w + 80, 0.1, "space between words");
    harfbuzz_layout_destroy(_l);
    _l = ht_layout("a\tb", [HarfbuzzOption.TabWidth, 90]);
    ht_is(harfbuzz_layout_get_caret(_l, 2, false).left, 90, "tab");
    harfbuzz_layout_destroy(_l);
}

function ht_styles()
{
    var _l = ht_layout("plain big plain"), _h = harfbuzz_layout_get_size(_l).height, _f = demo_fonts();
    ht_is(harfbuzz_layout_span(_l, 6, 9, HarfbuzzSpan.Size, 64), 0, "a larger word");
    ht_near(harfbuzz_layout_get_size(_l).height, _h * 2, 0.1, "a higher line");
    ht_is(harfbuzz_layout_span(_l, 6, 9, HarfbuzzSpan.Font, _f.notosanshebrew), 0, "another font");
    ht_is(harfbuzz_layout_get_glyphs(_l)[6].font == _f.notosanshebrew || harfbuzz_layout_get_size(_l).missing > 0, true, "it is used");
    ht_is(harfbuzz_layout_clear_spans(_l), 0, "clear");
    ht_near(harfbuzz_layout_get_size(_l).height, _h, 0.01, "as before");
    for (var _i = HarfbuzzSpan.Color; _i <= HarfbuzzSpan.ShadowAlpha; _i++) ht_is(harfbuzz_layout_span(_l, 0, -1, _i, 1), 0, $"span {_i}");
    ht_is(harfbuzz_layout_span(_l, 0, -1, 99, 1), HarfbuzzError.InvalidArgument, "no such span");
    ht_is(harfbuzz_layout_span(_l, 0, -1, HarfbuzzSpan.Size, 0), HarfbuzzError.InvalidArgument, "size 0");
    ht_is(harfbuzz_layout_span(_l, 0, -1, HarfbuzzSpan.Font, 99999), HarfbuzzError.InvalidHandle, "no such font");
    harfbuzz_layout_destroy(_l);
    _l = ht_layout("ffi ffi");
    ht_is(array_length(harfbuzz_layout_get_glyphs(_l)), 3, "two ligatures");
    ht_is(harfbuzz_layout_span_features(_l, 0, 3, "liga=0"), 0, "harfbuzz_layout_span_features");
    ht_is(array_length(harfbuzz_layout_get_glyphs(_l)), 5, "one ligature");
    ht_is(harfbuzz_layout_span_features(_l, 0, 3, "nonsense=yes"), HarfbuzzError.InvalidArgument, "not a feature");
    harfbuzz_layout_destroy(_l);
}

function ht_rtl()
{
    var _l = ht_layout("שלום", [HarfbuzzOption.Width, 300]), _s = harfbuzz_layout_get_size(_l), _k = harfbuzz_layout_get_lines(_l);
    ht_ok(_s.right_to_left && _k[0].right_to_left, "Hebrew");
    ht_near(_k[0].left + _k[0].width, 300, 0.01, "begins on the right");
    var _g = harfbuzz_layout_get_glyphs(_l);
    ht_is([_g[0].cluster, _g[3].cluster], [3, 0], "the last letter is on the left");
    harfbuzz_layout_set_option(_l, HarfbuzzOption.Direction, HarfbuzzDirection.LeftToRight);
    ht_is(harfbuzz_layout_get_lines(_l)[0].left, 0, "in an English paragraph");
    harfbuzz_layout_destroy(_l);
    // joined letters stay joined where a line breaks and where a style changes
    _l = ht_layout("سلام");
    var _w = harfbuzz_layout_get_size(_l).width;
    harfbuzz_layout_span(_l, 1, 2, HarfbuzzSpan.Color, c_red);
    ht_near(harfbuzz_layout_get_size(_l).width, _w, 0.01, "a coloured letter inside a word");
    harfbuzz_layout_destroy(_l);
    _l = ht_layout("abc שלום 123 def");
    var _order = [];
    _g = harfbuzz_layout_get_glyphs(_l);
    for (var _i = 0; _i < array_length(_g); _i++) array_push(_order, _g[_i].cluster);
    ht_is(_order, [0, 1, 2, 3, 9, 10, 11, 8, 7, 6, 5, 4, 12, 13, 14, 15], "mixed directions");
    harfbuzz_layout_destroy(_l);
}

function ht_carets()
{
    var _l = ht_layout("abc שלום def"), _w = harfbuzz_layout_get_size(_l).width;
    ht_is(harfbuzz_layout_get_caret(_l, 0, false).left, 0, "at the start");
    ht_near(harfbuzz_layout_get_caret(_l, 12, false).left, _w, 0.01, "at the end");
    var _a = harfbuzz_layout_get_caret(_l, 4, true), _b = harfbuzz_layout_get_caret(_l, 4, false);
    ht_ok(_a.left < _b.left && !_a.right_to_left && _b.right_to_left, "two places where directions meet");
    // a click on every place comes back to it, and the arrow goes from left to right
    var _x = -1, _index = 0, _after = false, _steps = 0;
    repeat (30)
    {
        var _c = harfbuzz_layout_get_caret(_l, _index, _after);
        if (!ht_ok(_c.left >= _x, $"step {_steps} goes to the right")) break;
        _x = _c.left;
        var _h = harfbuzz_layout_hit(_l, _x, 10);
        ht_near(harfbuzz_layout_get_caret(_l, _h.index, _h.after).left, _x, 0.02, $"a click at {_x}");
        var _m = harfbuzz_layout_move_caret(_l, _index, _after, HarfbuzzMove.Right, -1);
        if (_m.index == _index && _m.after == _after) break;
        _index = _m.index;
        _after = _m.after;
        _steps++;
    }
    ht_is([_index, _steps >= 12], [12, true], "through the text");
    ht_is(harfbuzz_layout_hit(_l, 1, 10).character, 0, "the character under the point");
    ht_is(harfbuzz_layout_hit(_l, 1, -50).character, -1, "nothing under the point");
    ht_is(harfbuzz_layout_move_caret(_l, 0, false, HarfbuzzMove.WordRight, -1).index, 4, "a word on");
    ht_is(harfbuzz_layout_move_caret(_l, 12, false, HarfbuzzMove.WordLeft, -1).index, 9, "a word back");
    harfbuzz_layout_destroy(_l);

    _l = ht_layout("one two\nthree\n");
    ht_is(harfbuzz_layout_get_caret(_l, 8, false).line, 1, "the second line");
    ht_is(harfbuzz_layout_get_caret(_l, 14, false).line, 2, "after the last line end");
    ht_is(harfbuzz_layout_move_caret(_l, 2, false, HarfbuzzMove.LineEnd, -1).index, 7, "the end of the line");
    ht_is(harfbuzz_layout_move_caret(_l, 11, false, HarfbuzzMove.LineStart, -1).index, 8, "the start of the line");
    ht_is(harfbuzz_layout_move_caret(_l, 2, false, HarfbuzzMove.Up, -1).index, 0, "above the first line");
    var _d = harfbuzz_layout_move_caret(_l, 0, false, HarfbuzzMove.Down, -1);
    ht_is(_d.index, 8, "down");
    ht_is(harfbuzz_layout_move_caret(_l, 8, false, HarfbuzzMove.Left, -1).index, 7, "over the line end");
    harfbuzz_layout_destroy(_l);
    // one step over a family, and inside a ligature
    _l = ht_layout("👨‍👩‍👧‍👦ffi");
    ht_is(harfbuzz_layout_move_caret(_l, 0, false, HarfbuzzMove.Right, -1).index, 7, "over a family");
    var _p = [harfbuzz_layout_get_caret(_l, 7, false).left, harfbuzz_layout_get_caret(_l, 8, false).left, harfbuzz_layout_get_caret(_l, 9, false).left, harfbuzz_layout_get_caret(_l, 10, false).left];
    ht_near(_p[1] - _p[0], _p[3] - _p[2], 0.05, "the letters of a ligature share its width");
    ht_hash(_p);
    harfbuzz_layout_destroy(_l);
}

function ht_selections()
{
    var _l = ht_layout("abc שלום def\nnext"), _s = harfbuzz_layout_get_selection(_l, 0, 3);
    ht_ok(array_length(_s) == 1 && _s[0][0] == 0 && _s[0][1] == 0 && _s[0][2] > 20, $"three letters: {_s}");
    ht_is(array_length(harfbuzz_layout_get_selection(_l, 2, 6)), 2, "two parts where directions mix");
    ht_is(array_length(harfbuzz_layout_get_selection(_l, 0, 12)), 1, "the whole line is one");
    ht_is(array_length(harfbuzz_layout_get_selection(_l, 0, 17)), 2, "two lines");
    ht_is(array_length(harfbuzz_layout_get_selection(_l, 5, 5)), 0, "nothing");
    ht_is(array_length(harfbuzz_layout_get_selection(_l, 12, 13)), 1, "the line end alone can be seen");
    ht_hash(harfbuzz_layout_get_selection(_l, 2, 15));
    harfbuzz_layout_destroy(_l);
}

function ht_errors()
{
    ht_is(harfbuzz_layout_create(123456, 20, "x"), 0, "no such font");
    ht_code(HarfbuzzError.InvalidHandle, "no such font");
    ht_is(harfbuzz_layout_create(demo_fonts().all, 0, "x"), 0, "size 0");
    ht_code(HarfbuzzError.InvalidArgument, "size 0");
    ht_is(harfbuzz_layout_destroy(0), HarfbuzzError.InvalidHandle, "layout 0");
    ht_is(harfbuzz_layout_set_text(99999, "x"), HarfbuzzError.InvalidHandle, "no such layout");
    ht_is(harfbuzz_layout_get_size(99999).width, 0, "the size of nothing");
    ht_is(array_length(harfbuzz_layout_get_glyphs(99999)), 0, "the glyphs of nothing");
    ht_is(array_length(harfbuzz_layout_get_lines(99999)), 0, "the lines of nothing");
    ht_is(harfbuzz_layout_get_caret(99999, 3, false).left, 0, "a caret in nothing");
    ht_is(harfbuzz_layout_hit(99999, 3, 3).index, 0, "a click on nothing");
    ht_is(harfbuzz_font_add_fallback(demo_fonts().all, demo_fonts().all, ""), HarfbuzzError.InvalidArgument, "its own fallback");
    ht_is(harfbuzz_font_add_fallback(demo_fonts().all, demo_fonts().notosanshebrew, "Hebrew"), HarfbuzzError.InvalidArgument, "not a script");
    ht_is(harfbuzz_atlas_configure(1000, 4), HarfbuzzError.InvalidArgument, "not a power of two");
    ht_is(harfbuzz_atlas_configure(1024, 99), HarfbuzzError.InvalidArgument, "too many pages");
    var _b = buffer_create(4, buffer_fixed, 1);
    __harfbuzz_text_breaks("hello world", HarfbuzzBreak.Letter, "");
    ht_is(__harfbuzz_result_read(_b, 0), HarfbuzzError.BufferTooSmall, "too small a buffer");
    buffer_delete(_b);
    // any numbers, any text
    var _l = ht_layout("abc");
    ht_ok(harfbuzz_layout_get_caret(_l, 1000, true).left > 0 && harfbuzz_layout_get_caret(_l, -5, true).left == 0, "places outside the text");
    ht_is(harfbuzz_layout_move_caret(_l, 99, true, HarfbuzzMove.Right, -1).index, 3, "from outside the text");
    ht_is(harfbuzz_layout_set_text(_l, chr(1) + chr(0x200F) + chr(0xFFFD) + chr(0x301) + " x"), 0, "odd characters");
    ht_ok(harfbuzz_layout_get_size(_l).lines == 1, "one line of them");
    harfbuzz_layout_destroy(_l);
    ht_is(harfbuzz_layout_exists(_l), false, "gone");
}

// --- Pictures ----------------------------------------------------------------------------------------------------------
/// Draws on a surface of its own and reads it: draw is a function without arguments
function ht_shoot(_w, _h, _back, _draw)
{
    var _t = global.ht, _s = surface_create(_w, _h);
    surface_set_target(_s);
    draw_clear_alpha(_back, 1);
    _draw();
    surface_reset_target();
    if (_t.pixels != -1) buffer_delete(_t.pixels);
    _t.pixels = buffer_create(_w * _h * 4, buffer_fixed, 1);
    buffer_get_surface(_t.pixels, _s, 0);
    _t.w = _w;
    _t.h = _h;
    surface_free(_s);
}

/// [red, green, blue]
function ht_pixel(_x, _y)
{
    var _t = global.ht, _p = (_y * _t.w + _x) * 4;
    return [buffer_peek(_t.pixels, _p, buffer_u8), buffer_peek(_t.pixels, _p + 1, buffer_u8), buffer_peek(_t.pixels, _p + 2, buffer_u8)];
}

/// Where a black picture isn't black: { l, t, r, b, sum } (sum: of the green channel, in full pixels)
function ht_ink()
{
    var _t = global.ht, _i = { l: 99999, t: 99999, r: -1, b: -1, sum: 0 };
    for (var _y = 0; _y < _t.h; _y++)
        for (var _x = 0; _x < _t.w; _x++)
        {
            var _v = buffer_peek(_t.pixels, (_y * _t.w + _x) * 4 + 1, buffer_u8);
            if (_v == 0) continue;
            _i.sum += _v / 255;
            if (_v < 64) continue;
            _i.l = min(_i.l, _x);
            _i.r = max(_i.r, _x);
            _i.t = min(_i.t, _y);
            _i.b = max(_i.b, _y);
        }
    return _i;
}

function ht_color(_x, _y, _expected, _by, _what)
{
    var _c = ht_pixel(_x, _y);
    ht_ok(abs(_c[0] - _expected[0]) <= _by && abs(_c[1] - _expected[1]) <= _by && abs(_c[2] - _expected[2]) <= _by, $"{_what}: got {_c}, expected {_expected}");
}

function ht_drawing()
{
    var _shader = shader_current(), _filter = gpu_get_tex_filter();
    draw_set_color(c_white);
    harfbuzz_draw_set_font(demo_fonts().notosans, 100);
    // H is 714 units high and stands on the baseline (1069 units below the top, rounded to a whole pixel)
    ht_shoot(160, 160, c_black, function() { harfbuzz_draw_text(10, 10, "H"); });
    var _a = ht_ink();
    ht_near(_a.b + 1, 10 + 107, 1, "the bottom of an H");
    ht_near(_a.t, 10 + 107 - 71.4, 1, "the top of an H");
    ht_near(_a.l, 10 + 9.8, 1, "the left of an H");
    ht_ok(_a.sum > 1500 && _a.sum < 2600, $"{_a.sum} pixels");
    // the bar of an H is above its middle: the picture isn't upside down
    var _up = 0, _down = 0, _mid = (_a.l + _a.r) div 2;
    for (var _y = _a.t; _y <= _a.b; _y++) if (ht_pixel(_mid, _y)[1] > 128) { if (_y < (_a.t + _a.b) / 2) _up++; else _down++; }
    ht_ok(_up + _down >= 6 && _up + _down <= 12, $"the bar of an H: {_up} + {_down}");
    ht_shoot(160, 160, c_black, function() { harfbuzz_draw_text(10, 10, "L"); });
    var _l = ht_ink(), _low = 0, _high = 0;
    for (var _x = _l.l; _x <= _l.r; _x++) { if (ht_pixel(_x, _l.b - 3)[1] > 128) _low++; if (ht_pixel(_x, _l.t + 3)[1] > 128) _high++; }
    ht_ok(_low > _high * 2, $"an L stands on its foot: {_low}, {_high}");
    ht_ok(ht_pixel(_l.l + 3, _l.t + 10)[1] > 200 && ht_pixel(_l.r - 3, _l.t + 10)[1] == 0, "and isn't mirrored");
    // as wide as it says
    var _w = harfbuzz_string_width("Hamburg"), _h = harfbuzz_string_height("Hamburg");
    ht_shoot(600, 160, c_black, function() { harfbuzz_draw_text(10, 10, "Hamburg"); });
    var _i = ht_ink();
    ht_ok(_i.l >= 10 && _i.r <= 10 + _w && _i.r > _w - 10 && _i.b <= 10 + _h, $"inside its size: {_i}, {_w} x {_h}");
    ht_near(_h, 136.2, 0.1, "height");
    // alignment
    draw_set_halign(fa_right);
    draw_set_valign(fa_bottom);
    ht_shoot(600, 160, c_black, function() { harfbuzz_draw_text(590, 150, "Hamburg"); });
    var _r = ht_ink();
    ht_near(_r.r - _i.r, 590 - 10 - _w, 1, "on the right");
    ht_near(_r.b - _i.b, 150 - 10 - _h, 1, "at the bottom");
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    ht_shoot(600, 160, c_black, function() { harfbuzz_draw_text(300, 80, "Hamburg"); });
    _r = ht_ink();
    ht_near(_r.l - _i.l, 300 - 10 - _w / 2, 1, "in the middle");
    ht_near(_r.b - _i.b, 80 - 10 - _h / 2, 1, "in the middle, up and down");
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    // an English word at the beginning of an Arabic line
    harfbuzz_draw_set_language("ar", HarfbuzzDirection.RightToLeft);
    ht_shoot(600, 160, c_black, function() { harfbuzz_draw_text(10, 10, "H -"); });
    var _m = ht_ink();
    ht_ok(ht_pixel(_m.r - 2, _m.t + 4)[1] > 100 && ht_pixel(_m.l + 2, _m.t + 4)[1] == 0, "the H is on the right");
    harfbuzz_draw_set_language("");
    // lines
    harfbuzz_draw_set_font(demo_fonts().notosans, 30);
    ht_ok(harfbuzz_string_width_ext("one two three", -1, 110) <= 110 && harfbuzz_string_height_ext("one two three", -1, 110) > 80, "harfbuzz_string_width_ext");
    ht_is(harfbuzz_string_height_ext("one two three", 50, 130), 100, "harfbuzz_string_height_ext");
    ht_shoot(200, 160, c_black, function() { harfbuzz_draw_text_ext(0, 0, "H\nH", 70, -1); });
    _r = ht_ink();
    ht_near(_r.b - _r.t, 70 + 21, 1.5, "two lines, 70 pixels apart");
    // numbers are texts too
    ht_shoot(200, 60, c_black, function() { harfbuzz_draw_text(0, 0, 12345); });
    ht_ok(ht_ink().sum > 100, "a number");
    ht_shoot(200, 60, c_black, function() { harfbuzz_draw_text(0, 0, ""); harfbuzz_draw_text(0, 0, "  \n "); });
    ht_is(ht_ink().sum, 0, "nothing to see");
    // a text that writes itself
    global.ht.got = ht_layout("HHHH", [], 60);
    ht_shoot(300, 100, c_black, function() { harfbuzz_layout_draw(global.ht.got, 0, 0, 1, 1, 0, c_white, 1, -1); });
    var _all = ht_ink();
    ht_shoot(300, 100, c_black, function() { harfbuzz_layout_draw(global.ht.got, 0, 0, 1, 1, 0, c_white, 1, 2); });
    ht_near(ht_ink().sum, _all.sum / 2, 2, "half of the letters");
    ht_shoot(300, 100, c_black, function() { harfbuzz_layout_draw(global.ht.got, 0, 0, 1, 1, 0, c_white, 1, 0); });
    ht_is(ht_ink().sum, 0, "no letters");
    harfbuzz_layout_destroy(global.ht.got);
    // ours is put away afterwards
    ht_ok(shader_current() == _shader && gpu_get_tex_filter() == _filter, "the shader and the filter are as before");
}

function ht_colors()
{
    harfbuzz_draw_set_font(demo_fonts().notosans, 100);
    // the em dash is a wide bar: its middle is solid
    draw_set_color(#ff8020);
    ht_shoot(160, 160, c_black, function() { harfbuzz_draw_text(10, 10, "—"); });
    var _i = ht_ink(), _x = (_i.l + _i.r) div 2, _y = (_i.t + _i.b) div 2;
    ht_color(_x, _y, [255, 128, 32], 3, "the draw colour");
    draw_set_alpha(0.5);
    ht_shoot(160, 160, c_black, function() { harfbuzz_draw_text(10, 10, "—"); });
    ht_color(_x, _y, [128, 64, 16], 4, "half of it");
    draw_set_alpha(1);
    ht_shoot(160, 160, c_white, function() { harfbuzz_draw_text(10, 10, "—"); });
    ht_color(_x, _y, [255, 128, 32], 3, "on white");
    ht_color(2, 2, [255, 255, 255], 0, "nothing around it");
    var _l = harfbuzz_layout_create(demo_fonts().notosans, 100, "—");
    harfbuzz_layout_span(_l, 0, -1, HarfbuzzSpan.Color, #20a0f0);
    harfbuzz_layout_span(_l, 0, -1, HarfbuzzSpan.Alpha, 0.5);
    global.ht.got = _l;
    ht_shoot(160, 160, c_black, function() { harfbuzz_layout_draw(global.ht.got, 10, 10, 1, 1, 0, c_lime, 1); });
    ht_color(_x, _y, [16, 80, 120], 4, "a colour of its own");
    harfbuzz_layout_clear_spans(_l);
    harfbuzz_layout_set_text(_l, "    ");
    harfbuzz_layout_span(_l, 0, -1, HarfbuzzSpan.Underline, 1);
    ht_shoot(160, 160, c_black, function() { harfbuzz_layout_draw(global.ht.got, 10, 10, 1, 1, 0, c_lime, 1); });
    var _u = ht_ink();
    ht_ok(_u.sum > 300 && _u.t > 117 && _u.b < 140 && _u.r - _u.l > 90, $"an underline: {_u}");
    harfbuzz_layout_clear_spans(_l);
    harfbuzz_layout_span(_l, 0, -1, HarfbuzzSpan.Strike, 1);
    ht_shoot(160, 160, c_black, function() { harfbuzz_layout_draw(global.ht.got, 10, 10, 1, 1, 0, c_lime, 1); });
    _u = ht_ink();
    ht_ok(_u.sum > 300 && _u.b < 110 && _u.t > 60, $"a strike: {_u}");
    harfbuzz_layout_destroy(_l);
}

function ht_transform()
{
    draw_set_color(c_white);
    harfbuzz_draw_set_font(demo_fonts().notosans, 40);
    ht_shoot(400, 300, c_black, function() { harfbuzz_draw_text(20, 20, "HH"); });
    var _one = ht_ink();
    ht_shoot(400, 300, c_black, function() { harfbuzz_draw_text_transformed(20, 20, "HH", 3, 3, 0); });
    var _three = ht_ink();
    ht_near(_three.sum / _one.sum, 9, 0.35, "three times as large");
    ht_near(_three.l - 20, (_one.l - 20) * 3, 2, "from the same corner");
    ht_shoot(400, 300, c_black, function() { harfbuzz_draw_text_transformed(200, 200, "HH", 1, 1, 90); });
    var _turned = ht_ink();
    ht_near(_turned.b - _turned.t, _one.r - _one.l, 2, "turned: as high as it was wide");
    ht_near(200 - _turned.b, _one.l - 20, 2, "turned against the clock, upwards");
    ht_near(_turned.l - 200, _one.t - 20, 2, "turned to the right of the point");
    ht_near(_turned.sum, _one.sum, _one.sum * 0.03, "the same amount of ink");
    ht_shoot(400, 300, c_black, function() { harfbuzz_draw_text_ext_transformed(20, 20, "H H", 60, 30, 1, 1, 0); });
    ht_near(ht_ink().b - ht_ink().t, 60 + 28, 2, "lines and a scale of 1");
    // a small letter from a large one's picture is as sharp: few grey pixels
    ht_shoot(400, 300, c_black, function() { harfbuzz_draw_text_transformed(20, 20, "H", 6, 6, 0); });
    var _grey = 0, _i = ht_ink();
    for (var _x = _i.l; _x <= _i.r; _x++) { var _v = ht_pixel(_x, _i.b - 20)[1]; if (_v > 8 && _v < 247) _grey++; }
    ht_ok(_grey <= 6, $"sharp edges at 240 pixels: {_grey} grey pixels in a row");
    // through a world matrix of the game
    ht_shoot(400, 300, c_black, function()
    {
        matrix_set(matrix_world, matrix_build(100, 50, 0, 0, 0, 0, 2, 2, 1));
        harfbuzz_draw_text(20, 20, "HH");
        matrix_set(matrix_world, matrix_build_identity());
    });
    var _m = ht_ink();
    ht_near(_m.l, 100 + _one.l * 2, 2, "under a matrix");
    ht_near(_m.sum / _one.sum, 4, 0.2, "twice as large");
}

function ht_effects()
{
    draw_set_color(c_white);
    harfbuzz_draw_set_font(demo_fonts().notosans, 100);
    ht_shoot(200, 200, c_black, function() { harfbuzz_draw_text(40, 20, "H"); });
    var _plain = ht_ink();
    harfbuzz_draw_set_outline(6, c_lime);
    ht_shoot(200, 200, c_black, function() { harfbuzz_draw_text(40, 20, "H"); });
    var _o = ht_ink();
    ht_near(_plain.l - _o.l, 6, 1, "an outline of 6 pixels");
    ht_near(_o.b - _plain.b, 6, 1, "also at the bottom");
    ht_color(_o.l + 3, (_o.t + _o.b) div 2, [0, 255, 0], 4, "its colour");
    ht_color(_plain.l + 4, (_o.t + _o.b) div 2, [255, 255, 255], 4, "the letter over it");
    harfbuzz_draw_set_outline(0);
    harfbuzz_draw_set_shadow(20, 30, 0, c_lime, 1);
    ht_shoot(200, 200, c_black, function() { harfbuzz_draw_text(40, 20, "H"); });
    _o = ht_ink();
    ht_near(_o.r - _plain.r, 20, 1, "a shadow to the right");
    ht_near(_o.b - _plain.b, 30, 1, "and below");
    ht_color(_o.l + 24, _o.b - 5, [0, 255, 0], 4, "its colour");
    harfbuzz_draw_set_shadow(20, 30, 14, c_lime, 1);
    ht_shoot(200, 200, c_black, function() { harfbuzz_draw_text(40, 20, "H"); });
    var _c = ht_pixel(_o.l + 24, _o.b - 5);
    var _edge = ht_pixel(_o.l + 18, _o.b - 25)[1];
    ht_ok(_edge > 20 && _edge < 220, $"a soft shadow: {_edge}");
    harfbuzz_draw_set_shadow(0, 0, 0, c_black, 0);
}

function ht_emoji()
{
    draw_set_color(c_red); // it doesn't change them
    var _fonts = [demo_fonts().notocoloremoji, demo_fonts().notocoloremoji_pictures];
    for (var _i = 0; _i < 2; _i++)
    {
        harfbuzz_draw_set_font(_fonts[_i], 100);
        ht_shoot(200, 200, c_black, function() { harfbuzz_draw_text(20, 20, "😀"); });
        var _k = ht_ink(), _x = (_k.l + _k.r) div 2, _c = ht_pixel(_x, _k.t + 14);
        ht_ok(_k.r - _k.l > 90 && _k.r - _k.l < 130, $"{_i}: its size {_k}");
        ht_ok(_c[0] > 230 && _c[1] > 170 && _c[2] < 120, $"{_i}: a yellow face {_c}");
        // the mouth is below the middle
        var _dark = 0;
        for (var _y = (_k.t + _k.b) div 2 + 5; _y < _k.b - 10; _y++) if (ht_pixel(_x, _y)[1] < 100) _dark++;
        ht_ok(_dark > 5, $"{_i}: a mouth {_dark}");
        draw_set_alpha(0.5);
        ht_shoot(200, 200, c_black, function() { harfbuzz_draw_text(20, 20, "😀"); });
        var _half = ht_pixel(_x, _k.t + 14);
        ht_near(_half[0], _c[0] / 2, 4, $"{_i}: half as strong");
        draw_set_alpha(1);
        ht_shoot(200, 200, c_white, function() { harfbuzz_draw_text(20, 20, "😀"); });
        ht_color(_x, _k.t + 14, _c, 4, $"{_i}: the same on white");
        // no dark seam around it
        var _seam = 255;
        for (var _y = _k.t - 6; _y < _k.t + 10; _y++) _seam = min(_seam, ht_pixel(_x, _y)[0]);
        ht_ok(_seam > 215, $"{_i}: no dark seam: {_seam}");
    }
    var _f = demo_fonts().all, _l = ht_layout("👨‍👩‍👧‍👦🇲🇽👍🏽❤️1️⃣", [], 40);
    var _g = harfbuzz_layout_get_glyphs(_l);
    ht_is(array_length(_g), 5, "a family, a flag, a hand, a heart and a key");
    for (var _i = 0; _i < array_length(_g); _i++) ht_ok(_g[_i].font == demo_fonts().notocoloremoji, $"glyph {_i} is from the emoji font");
    harfbuzz_layout_destroy(_l);
    draw_set_color(c_white);
    ht_ok(_f > 0, "fonts");
}

/// GameMaker's surfaces can vanish
function ht_lost()
{
    draw_set_color(c_white);
    harfbuzz_draw_set_font(demo_fonts().notosans, 50);
    ht_shoot(300, 100, c_black, function() { harfbuzz_draw_text(10, 10, "Lost?"); });
    var _a = ht_ink(), _pages = __harfbuzz().pages;
    for (var _i = 0; _i < array_length(_pages); _i++) if (_pages[_i] != -1 && surface_exists(_pages[_i])) surface_free(_pages[_i]);
    ht_shoot(300, 100, c_black, function() { harfbuzz_draw_text(10, 10, "Lost?"); });
    var _b = ht_ink();
    ht_near(_b.sum, _a.sum, 0.5, "the same picture after the pages were lost");
    harfbuzz_draw_free();
    ht_shoot(300, 100, c_black, function() { harfbuzz_draw_text(10, 10, "Lost?"); });
    ht_near(ht_ink().sum, _a.sum, 0.5, "and after harfbuzz_draw_free");
    harfbuzz_atlas_clear();
    ht_shoot(300, 100, c_black, function() { harfbuzz_draw_text(10, 10, "Lost?"); });
    ht_near(ht_ink().sum, _a.sum, 0.5, "and after harfbuzz_atlas_clear");
}

/// Far more letters than the pages hold
function ht_pages()
{
    ht_is(harfbuzz_atlas_configure(256, 1), 0, "one small page");
    var _f = demo_fonts().notosans, _i = harfbuzz_atlas_get_info();
    ht_is([_i.pages, _i.page_size, _i.max_pages, _i.glyphs], [0, 256, 1, 0], "empty");
    harfbuzz_draw_set_font(_f, 70);
    draw_set_color(c_white);
    var _first = 0;
    for (var _k = 0; _k < 60; _k++)
    {
        global.ht.got = "Page " + chr(65 + _k mod 26) + chr(0xC0 + _k) + chr(0x410 + _k mod 32);
        ht_shoot(400, 100, c_black, function() { harfbuzz_draw_text(10, 0, "Page"); harfbuzz_draw_text(190, 0, string_delete(global.ht.got, 1, 5)); });
        if (_k == 0) _first = ht_ink();
        // the word "Page" must never change, whatever was thrown out
        var _sum = 0;
        for (var _y = 0; _y < 100; _y++) for (var _x = 0; _x < 180; _x += 3) _sum += ht_pixel(_x, _y)[1];
        if (_k == 0) global.ht.page_sum = _sum;
        else if (abs(_sum - global.ht.page_sum) > 60) ht_ok(false, $"round {_k}: another picture, {_sum} and {global.ht.page_sum}");
    }
    _i = harfbuzz_atlas_get_info();
    ht_ok(_i.evictions > 0 && _i.pages == 1 && _i.used <= 1 && _i.bytes == 256 * 256 * 4, $"pages were emptied: {_i}");
    // one text that needs more than everything
    var _many = "";
    for (var _k = 0x410; _k < 0x500; _k++) _many += chr(_k);
    ht_is(harfbuzz_preload(_f, 150, _many), HarfbuzzError.AtlasFull, "too much for one text");
    ht_is(harfbuzz_atlas_configure(1024, 4), 0, "as usual");
    ht_is(harfbuzz_preload(_f, 40, "abc abc"), 3, "three new letters");
    ht_is(harfbuzz_preload(_f, 40, "abcd"), 1, "one new letter");
    ht_is(harfbuzz_preload(_f, 45, "abcd"), 0, "the same pictures serve several sizes");
    harfbuzz_atlas_clear();
    ht_is(harfbuzz_atlas_get_info().glyphs, 0, "cleared");
}

/// A thousand texts that change, then nothing is left of them
function ht_many()
{
    harfbuzz_draw_set_font(demo_fonts().notosans, 20);
    ht_shoot(100, 100, c_black, function() { for (var _i = 0; _i < 1000; _i++) harfbuzz_draw_text(0, 0, $"Score {_i}"); });
    ht_ok(ds_map_size(__harfbuzz().texts) >= 1000, "a thousand kept texts");
    global.ht.got = current_time;
    return function()
    {
        if (current_time - global.ht.got < 4500) { __harfbuzz_sweep(__harfbuzz()); return false; }
        ht_ok(ds_map_size(__harfbuzz().styles) <= 3, $"{ds_map_size(__harfbuzz().styles)} styles are left after four seconds");
        return true;
    };
}

/// Fonts live as long as something uses them
function ht_lifetimes()
{
    var _a = harfbuzz_font_add("gmharfbuzz/notosanshebrew.ttf"), _b = harfbuzz_font_add("gmharfbuzz/notosansthai.ttf");
    ht_is(harfbuzz_font_add_fallback(_a, _b, "Thai"), 0, "Thai for the Hebrew font");
    ht_is(harfbuzz_font_add_fallback(_b, _a, "Hebr"), 0, "and Hebrew for the Thai one");
    var _l = ht_layout("שלום สวัสดี", [], 32, _a), _w = harfbuzz_layout_get_size(_l).width;
    harfbuzz_font_destroy(_a);
    harfbuzz_font_destroy(_b);
    harfbuzz_layout_set_text(_l, "");
    harfbuzz_layout_set_text(_l, "שלום สวัสดี");
    var _s = harfbuzz_layout_get_size(_l);
    ht_near(_s.width, _w, 0.01, "a layout keeps its fonts");
    ht_is(_s.missing, 0, "and their fallbacks");
    ht_is(harfbuzz_layout_destroy(_l), 0, "destroy");
    // a fallback that comes later
    _a = harfbuzz_font_add("gmharfbuzz/notosanshebrew.ttf");
    _l = ht_layout("สวัสดี", [], 32, _a);
    ht_ok(harfbuzz_layout_get_size(_l).missing > 0, "no Thai");
    harfbuzz_font_add_fallback(_a, demo_fonts().notosansthai, "");
    ht_is(harfbuzz_layout_get_size(_l).missing, 0, "Thai, without a new layout");
    ht_is(harfbuzz_font_clear_fallbacks(_a), 0, "harfbuzz_font_clear_fallbacks");
    ht_ok(harfbuzz_layout_get_size(_l).missing > 0, "no Thai again");
    harfbuzz_layout_destroy(_l);
    harfbuzz_font_destroy(_a);
    var _glyphs = harfbuzz_atlas_get_info().glyphs;
    repeat (30)
    {
        _a = harfbuzz_font_add("gmharfbuzz/notosanshebrew.ttf");
        _l = ht_layout("שלום", [], 32, _a);
        __harfbuzz_mesh_prepare(_l, 1);
        harfbuzz_font_destroy(_a);
        harfbuzz_layout_destroy(_l);
    }
    ht_ok(harfbuzz_atlas_get_info().glyphs == _glyphs, "the letters of destroyed fonts are forgotten");
}

function ht_shutdown()
{
    var _l = ht_layout("bye"), _f = demo_fonts().all;
    ht_is(harfbuzz_shutdown(), 0, "shutdown");
    ht_ok(!harfbuzz_layout_exists(_l) && !harfbuzz_font_exists(_f), "all is gone");
    ht_is(harfbuzz_layout_create(_f, 20, "x"), 0, "nothing to write with");
    draw_set_color(c_white);
    harfbuzz_draw_set_font(_f, 20);
    harfbuzz_draw_text(0, 0, "nothing");
    ht_ok(true, "drawing without a font does nothing");
    // and again
    global.hb_fonts = undefined;
    harfbuzz_draw_free();
    demo_fonts();
    _l = ht_layout("back");
    ht_ok(harfbuzz_layout_get_size(_l).width > 20, "it works again");
    harfbuzz_layout_destroy(_l);
}

/// Every shader of the extension's tools and of the demo's pages
function ht_shaders()
{
    ht_ok(shader_is_compiled(shd_harfbuzz), "shd_harfbuzz");
    ht_ok(shader_is_compiled(shd_harfbuzz_copy), "shd_harfbuzz_copy");
    ht_ok(shader_is_compiled(shd_hb_glow), "shd_hb_glow");
    ht_ok(shader_is_compiled(shd_hb_street), "shd_hb_street");
    ht_ok(shader_is_compiled(shd_hb_toys), "shd_hb_toys");
    var _shops = neon_shops(), _missing = "";
    for (var _i = 0; _i < array_length(_shops); _i++) _missing += harfbuzz_font_get_missing(neon_font(_shops[_i][1]), _shops[_i][2]);
    ht_is(_missing, "", "every letter of the signs is there");
}
