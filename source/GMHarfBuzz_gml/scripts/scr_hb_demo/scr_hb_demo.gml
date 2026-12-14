// The demo's pages. Fonts are Noto (SIL OFL), cut down to these texts by tools/make_fonts.py

#macro DEMO_W 1280
#macro DEMO_H 720
#macro DEMO_AUTOTEST false
#macro DEMO_BACK #f4f1ea
#macro DEMO_INK #26313d
#macro DEMO_SOFT #7a8490
#macro DEMO_RED #c8553d
#macro DEMO_BLUE #2f6f8f

/// Loads the fonts once. global.hb_fonts: name -> font, and "all": Noto Sans with a fallback for every script
function demo_fonts()
{
    if (variable_global_exists("hb_fonts") && global.hb_fonts != undefined) return global.hb_fonts;
    var _f = {}, _names = ["notosans", "notonaskharabic", "notonastaliqurdu", "notosanshebrew", "notosansdevanagari", "notosansbengali", "notosanstamil", "notosansthai", "notosanskhmer", "notosansmyanmar", "notosansjp", "notosanssc", "notosanskr", "notocoloremoji", "notocoloremoji_pictures"];
    for (var _i = 0; _i < array_length(_names); _i++) struct_set(_f, _names[_i], harfbuzz_font_add($"gmharfbuzz/{_names[_i]}.ttf"));
    global.hb_fonts = _f;
    var _all = _f.notosans;
    harfbuzz_font_add_fallback(_all, _f.notonaskharabic, "Arab");
    harfbuzz_font_add_fallback(_all, _f.notosanshebrew, "Hebr");
    harfbuzz_font_add_fallback(_all, _f.notosansdevanagari, "Deva");
    harfbuzz_font_add_fallback(_all, _f.notosansbengali, "Beng");
    harfbuzz_font_add_fallback(_all, _f.notosanstamil, "Taml");
    harfbuzz_font_add_fallback(_all, _f.notosansthai, "Thai");
    harfbuzz_font_add_fallback(_all, _f.notosanskhmer, "Khmr");
    harfbuzz_font_add_fallback(_all, _f.notosansmyanmar, "Mymr");
    harfbuzz_font_add_fallback(_all, _f.notosansjp, "");
    harfbuzz_font_add_fallback(_all, _f.notosanssc, "");
    harfbuzz_font_add_fallback(_all, _f.notosanskr, "");
    harfbuzz_font_add_fallback(_all, _f.notocoloremoji, "");
    _f.all = _all;
    _f.bold = harfbuzz_font_create_variation(_all, "wght=700");
    _f.black = harfbuzz_font_create_variation(_all, "wght=900");
    harfbuzz_font_add_fallback(_f.bold, _f.notonaskharabic, "Arab");
    harfbuzz_font_add_fallback(_f.bold, _f.notocoloremoji, "");
    harfbuzz_font_add_fallback(_f.notonastaliqurdu, _all, "");
    var _words = ["thai", "khmer", "burmese"];
    for (var _i = 0; _i < array_length(_words); _i++) harfbuzz_words_load($"gmharfbuzz/{_words[_i]}.hbwords");
    return _f;
}

function demo_text(_x, _y, _text, _size = 18, _color = DEMO_INK, _font = undefined)
{
    draw_set_color(_color);
    harfbuzz_draw_set_font(_font ?? global.hb_fonts.all, _size);
    harfbuzz_draw_text(_x, _y, _text);
}

/// The same texts as tests/samples.json, which a browser and hb-shape showed for comparison
function demo_samples()
{
    return [
        ["English", "en", "Office AVATAR, waffle To Yo"],
        ["Vietnamese", "vi", "Tất cả mọi người sinh ra đều được tự do và bình đẳng"],
        ["Vietnamese, separate marks", "vi", "Tất cả mọi người"],
        ["Arabic", "ar", "يولد جميع الناس أحرارًا متساوين في الكرامة والحقوق"],
        ["Persian", "fa", "تمام افراد بشر آزاد به دنیا می‌آیند"],
        ["Urdu", "ur", "تمام انسان آزاد اور حقوق و عزت کے اعتبار سے برابر پیدا ہوئے ہیں"],
        ["Hebrew", "he", "כל בני האדם נולדו בני חורין (שָׁלוֹם)"],
        ["Mixed directions", "ar", "HP 100 نقطة حياة (Level 3) مرحبا!"],
        ["Hindi", "hi", "सभी मनुष्यों को गौरव और अधिकारों के मामले में स्वतन्त्रता"],
        ["Bengali", "bn", "সমস্ত মানুষ স্বাধীনভাবে সমান মর্যাদা এবং অধিকার নিয়ে জন্মগ্রহণ করে"],
        ["Tamil", "ta", "மனிதப் பிறவியினர் சகலரும் சுதந்திரமாகவே பிறக்கின்றனர்"],
        ["Thai", "th", "มนุษย์ทั้งหลายเกิดมามีอิสระและเสมอภาคกัน ที่นี่ น้ำ"],
        ["Khmer", "km", "មនុស្សទាំងអស់ កើតមកមានសេរីភាព និងសមភាព"],
        ["Burmese", "my", "လူတိုင်းသည် တူညီ လွတ်လပ်သော ဂုဏ်သိက္ခာဖြင့်"],
        ["Japanese", "ja", "すべての人間は、生まれながらにして自由であり、平等である。"],
        ["Chinese", "zh-Hans", "人人生而自由，在尊严和权利上一律平等。"],
        ["Korean", "ko", "모든 인간은 태어날 때부터 자유로우며 동등하다."],
        ["Korean, separate letters", "ko", "한글"],
        ["Emoji", "en", "😀 👩‍💻 👨‍👩‍👧‍👦 🇲🇽 👍🏽 ❤️"]
    ];
}

/// The font of a sample: Urdu has a hand of its own, and Chinese and Korean signs have their own shapes
function demo_font_for(_language)
{
    var _f = global.hb_fonts;
    switch (_language)
    {
        case "ur": return _f.notonastaliqurdu;
        case "zh-Hans": return _f.notosanssc;
        case "ja": return _f.notosansjp;
        case "ko": return _f.notosanskr;
    }
    return _f.all;
}

// ---------------------------------------------------------------------------------------------------------------------
function DemoLanguages() constructor
{
    title = "One font size, one call: harfbuzz_draw_text";
    samples = demo_samples();
    static step = function() {}
    static clean = function() {}
    static draw = function()
    {
        var _n = array_length(samples);
        for (var _i = 0; _i < _n; _i++)
        {
            var _s = samples[_i], _x = _i < 10 ? 32 : 656, _y = 100 + (_i mod 10) * 61, _w = 592;
            draw_set_color(#e6e1d6);
            draw_rectangle(_x, _y + 57, _x + _w, _y + 57.5, false);
            demo_text(_x, _y, _s[0], 13, DEMO_SOFT);
            var _rtl = array_contains(["ar", "fa", "ur", "he"], _s[1]);
            harfbuzz_draw_set_language(_s[1], _rtl ? HarfbuzzDirection.RightToLeft : HarfbuzzDirection.LeftToRight);
            harfbuzz_draw_set_font(demo_font_for(_s[1]), 23);
            draw_set_color(DEMO_INK);
            draw_set_halign(_rtl ? fa_right : fa_left);
            draw_set_valign(fa_middle);
            var _fit = min(1, _w / harfbuzz_string_width(_s[2]));
            harfbuzz_draw_text_transformed(_rtl ? _x + _w : _x, _y + 36, _s[2], _fit, _fit, 0);
            draw_set_halign(fa_left);
            draw_set_valign(fa_top);
            harfbuzz_draw_set_language("");
        }
    }
}

// ---------------------------------------------------------------------------------------------------------------------
function DemoStyles() constructor
{
    title = "Styles, lines and effects";
    time = 0;
    var _f = global.hb_fonts;
    // a text with styles of its own
    rich = harfbuzz_layout_create(_f.all, 25, "Colours, bold words, underlines, strikes, H2O, E = mc2 and 🎮 in one text. העברית نص عربي together.");
    harfbuzz_layout_set_option(rich, HarfbuzzOption.Width, 560);
    var _part = function(_word, _what, _value, _skip = 0, _length = string_length(_word))
    {
        var _at = string_pos(_word, "Colours, bold words, underlines, strikes, H2O, E = mc2 and 🎮 in one text. העברית نص عربي together.") - 1 + _skip;
        harfbuzz_layout_span(rich, _at, _at + _length, _what, _value);
    };
    _part("Colours", HarfbuzzSpan.Color, DEMO_RED);
    _part("bold words", HarfbuzzSpan.Font, _f.bold);
    _part("underlines", HarfbuzzSpan.Underline, 1);
    _part("strikes", HarfbuzzSpan.Strike, 1);
    _part("H2O", HarfbuzzSpan.Size, 16, 1, 1);
    _part("H2O", HarfbuzzSpan.Shift, -4, 1, 1);
    _part("mc2", HarfbuzzSpan.Size, 16, 2, 1);
    _part("mc2", HarfbuzzSpan.Shift, 10, 2, 1);
    _part("העברית", HarfbuzzSpan.Color, DEMO_BLUE);
    _part("عربي", HarfbuzzSpan.Color, DEMO_RED);
    // a text that writes itself
    typed_text = "مرحبا يا صديقي! Welcome to the village 🏡 สวัสดี";
    typed = harfbuzz_layout_create(_f.all, 25, typed_text);
    harfbuzz_layout_set_option(typed, HarfbuzzOption.Width, 560);

    static step = function() { time++; }
    static clean = function() { harfbuzz_layout_destroy(rich); harfbuzz_layout_destroy(typed); harfbuzz_font_destroy(features); }
    static draw = function()
    {
        var _f = global.hb_fonts;
        harfbuzz_draw_set_outline(5, #3b2416);
        harfbuzz_draw_set_shadow(0, 7, 5, c_black, 0.45);
        demo_text(32, 92, "LEVEL UP! مستوى", 76, #ffcf4a, _f.black);
        harfbuzz_draw_set_outline(0);
        harfbuzz_draw_set_shadow(0, 0, 0, c_black, 0);
        demo_text(32, 212, "harfbuzz_draw_set_outline, harfbuzz_draw_set_shadow", 13, DEMO_SOFT);

        demo_text(32, 250, "harfbuzz_layout_span", 13, DEMO_SOFT);
        harfbuzz_layout_draw(rich, 32, 270, 1, 1, 0, DEMO_INK, 1);
        demo_text(32, 388, "harfbuzz_layout_draw(..., letters)", 13, DEMO_SOFT);
        harfbuzz_layout_draw(typed, 32, 408, 1, 1, 0, DEMO_INK, 1, (time div 5) mod (string_length(typed_text) + 30));

        demo_text(32, 466, "OpenType features: liga, smcp, tnum, zero", 13, DEMO_SOFT);
        demo_text(32, 486, "waffle office 1101 0", 27);
        demo_text(340, 486, "waffle office 1101 0", 27, DEMO_BLUE, features);

        demo_text(32, 552, "Any size from one picture, any angle", 13, DEMO_SOFT);
        draw_set_color(DEMO_INK);
        harfbuzz_draw_set_font(_f.all, 24);
        draw_set_valign(fa_middle);
        for (var _i = 0; _i < 5; _i++) harfbuzz_draw_text_transformed(32 + [0, 34, 88, 176, 322][_i], 626, "Aあع", [0.4, 0.7, 1.2, 2, 3.4][_i], [0.4, 0.7, 1.2, 2, 3.4][_i], 0);
        draw_set_valign(fa_top);

        // lines
        var _w = 300 + 240 * (0.5 + 0.5 * dsin(time * 0.6)), _x = 680;
        draw_set_color(#e6e1d6);
        draw_rectangle(_x + _w + 4, 96, _x + _w + 6, 600, false);
        var _texts = [
            ["English", "Lines break where the rules of Unicode allow it – never before a comma, and long-winded words stay whole.", fa_left],
            ["Arabic", "تبدأ السطور من اليمين، وتبقى الحروف متصلة عندما ينكسر السطر (حتى مع English في الوسط).", fa_right],
            ["Thai, with a word list", "ภาษาไทยเขียนติดกันโดยไม่เว้นวรรคระหว่างคำ บรรทัดจึงต้องตัดตามพจนานุกรม", fa_left],
            ["Japanese", "日本語の文章は、どこでも改行できますが、「、」や「。」は行の始めに来ません。", fa_left]];
        for (var _i = 0; _i < 4; _i++)
        {
            demo_text(_x, 92 + _i * 130, _texts[_i][0], 13, DEMO_SOFT);
            draw_set_color(DEMO_INK);
            harfbuzz_draw_set_font(_i == 3 ? _f.notosansjp : _f.all, 21);
            draw_set_halign(_texts[_i][2]);
            harfbuzz_draw_text_ext(_texts[_i][2] == fa_right ? _x + _w : _x, 112 + _i * 130, _texts[_i][1], -1, _w);
            draw_set_halign(fa_left);
        }
        draw_set_halign(fa_center);
        draw_set_valign(fa_middle);
        harfbuzz_draw_set_font(_f.bold, 30);
        draw_set_color(DEMO_RED);
        harfbuzz_draw_text_transformed(1180, 655, "שלום 🎉", 1, 1, 8 * dsin(time * 2));
        draw_set_halign(fa_left);
        draw_set_valign(fa_top);
    }
    features = harfbuzz_font_create_variation(_f.all, "wght=400");
    harfbuzz_font_set_features(features, "liga=0, smcp, tnum, zero");
}

// ---------------------------------------------------------------------------------------------------------------------
/// A caret, a selection and typing in a text of mixed directions, made of the layout functions only
function DemoCaret() constructor
{
    title = "Carets and selections: click, drag, arrow keys (with Ctrl and Shift), or type";
    text = "Click anywhere. שלום עולם means hello world, and so does مرحبا بالعالم!\nนี่คือภาษาไทย – office, waffle, 👨‍👩‍👧‍👦 and नमस्ते are single steps for the caret.";
    size = 34;
    left = 60;
    top = 130;
    layout = harfbuzz_layout_create(global.hb_fonts.all, size, text);
    harfbuzz_layout_set_option(layout, HarfbuzzOption.Width, 1160);
    index = 21;
    after = false;
    anchor = 16;
    goal = -1;
    blink = 0;
    keyboard_string = "";
    last_typed = "";

    static clean = function() { harfbuzz_layout_destroy(layout); }
    static place = function(_hit, _extend)
    {
        index = _hit.index;
        after = _hit.after;
        if (!_extend) anchor = index;
        blink = 0;
    }
    static replace = function(_with)
    {
        var _a = min(index, anchor), _b = max(index, anchor);
        text = string_copy(text, 1, _a) + _with + string_delete(text, 1, _b);
        harfbuzz_layout_set_text(layout, text);
        index = _a + string_length(_with);
        anchor = index;
        after = false;
        blink = 0;
    }
    static step = function()
    {
        blink++;
        var _shift = keyboard_check(vk_shift), _ctrl = keyboard_check(vk_control), _move = -1;
        if (keyboard_check_pressed(vk_left)) _move = _ctrl ? HarfbuzzMove.WordLeft : HarfbuzzMove.Left;
        if (keyboard_check_pressed(vk_right)) _move = _ctrl ? HarfbuzzMove.WordRight : HarfbuzzMove.Right;
        if (keyboard_check_pressed(vk_up)) _move = HarfbuzzMove.Up;
        if (keyboard_check_pressed(vk_down)) _move = HarfbuzzMove.Down;
        if (keyboard_check_pressed(vk_home)) _move = HarfbuzzMove.LineStart;
        if (keyboard_check_pressed(vk_end)) _move = HarfbuzzMove.LineEnd;
        if (_move >= 0) go(_move, _shift);
        if (keyboard_check_pressed(vk_backspace))
        {
            // one character, so that a single mark can be corrected
            if (index == anchor && index > 0) anchor = index - 1;
            replace("");
        }
        else if (keyboard_check_pressed(vk_enter)) replace("\n");
        else if (string_length(keyboard_string) > string_length(last_typed)) replace(string_delete(keyboard_string, 1, string_length(last_typed)));
        last_typed = keyboard_string;
        if (mouse_check_button(mb_left) && device_mouse_y_to_gui(0) > 90)
        {
            place(harfbuzz_layout_hit(layout, device_mouse_x_to_gui(0) - left, device_mouse_y_to_gui(0) - top), !mouse_check_button_pressed(mb_left) || _shift);
            goal = -1;
        }
    }
    static go = function(_move, _extend)
    {
        var _vertical = _move == HarfbuzzMove.Up || _move == HarfbuzzMove.Down;
        if (!_vertical) goal = -1;
        else if (goal < 0) goal = harfbuzz_layout_get_caret(layout, index, after).left;
        place(harfbuzz_layout_move_caret(layout, index, after, _move, goal), _extend);
    }
    static draw = function()
    {
        draw_set_color(c_white);
        draw_roundrect_ext(left - 24, top - 20, left + 1184, top + 330, 16, 16, false);
        draw_set_color(#bcdce8);
        var _parts = harfbuzz_layout_get_selection(layout, min(index, anchor), max(index, anchor));
        for (var _i = 0; _i < array_length(_parts); _i++) draw_rectangle(left + _parts[_i][0], top + _parts[_i][1], left + _parts[_i][2] - 1, top + _parts[_i][3] - 1, false);
        harfbuzz_layout_draw(layout, left, top, 1, 1, 0, DEMO_INK, 1);
        var _c = harfbuzz_layout_get_caret(layout, index, after);
        if ((blink div 30) mod 2 == 0)
        {
            draw_set_color(DEMO_RED);
            draw_rectangle(left + _c.left - 1, top + _c.top + 2, left + _c.left, top + _c.top + _c.height - 3, false);
            // the flag says which way the next letter goes
            draw_rectangle(left + _c.left + (_c.right_to_left ? -7 : 0), top + _c.top + 2, left + _c.left + (_c.right_to_left ? 0 : 6), top + _c.top + 4, false);
        }
        var _s = harfbuzz_layout_get_size(layout);
        demo_text(60, 490, $"index {index} of {string_length(text)}, {after ? "after the letter before it" : "before the letter after it"}, line {_c.line + 1} of {_s.lines}, {_c.right_to_left ? "right to left" : "left to right"}", 18);
        demo_text(60, 520, $"selected: {string_copy(text, min(index, anchor) + 1, abs(index - anchor))}", 18);
        demo_text(60, 570, "The texture pages", 13, DEMO_SOFT);
        var _a = harfbuzz_atlas_get_info();
        demo_text(60, 590, $"{_a.glyphs} letters on {_a.pages} pages of {_a.page_size} pixels, {round(_a.used * 100)}% used", 18);
    }
}
