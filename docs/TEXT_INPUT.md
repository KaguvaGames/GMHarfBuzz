# Typing with GMTextInput

[GMTextInput](https://github.com/KaguvaGames/GMTextInput) knows the keyboard, the input methods (Japanese, Chinese, Korean ...), the clipboard and undo. GMHarfBuzz knows how the
text looks and where each letter is. Neither needs the other: the game joins them with the code below. Both count places in a text as
`string_length` does, so numbers go straight from one to the other.

GMTextInput draws with GameMaker's fonts by itself. Use this when players type Hindi, Thai, Khmer, Burmese, Urdu, or colour emoji in a chat.

```gml
/// A field of one line or more, drawn by GMHarfBuzz
function HarfbuzzTextField(_x, _y, _width, _font, _size, _options = {}) constructor
{
    x = _x; y = _y; width = _width; goal = -1; blink = 0; dragging = false;
    field = text_input_create_ext(_options, method(self, function(_event, _field, _detail)
    {
        blink = 0;
        // the field has one line for GMTextInput: up and down are ours, because only the layout knows the lines
        if (_event == TextInputEvent.Above) move(HarfbuzzMove.Up);
        else if (_event == TextInputEvent.Below) move(HarfbuzzMove.Down);
        else goal = -1;
    }));
    layout = harfbuzz_layout_create(_font, _size, "");
    harfbuzz_layout_set_option(layout, HarfbuzzOption.Width, _width);
    text = "";

    static move = function(_how)
    {
        var _caret = text_input_get_caret(field);
        if (goal < 0) goal = harfbuzz_layout_get_caret(layout, _caret, false).left;
        var _to = harfbuzz_layout_move_caret(layout, _caret, false, _how, goal).index;
        text_input_set_selection(field, keyboard_check(vk_shift) ? text_input_get_anchor(field) : _to, _to);
    }
    static step = function()
    {
        var _now = text_input_get_text(field);
        if (_now != text) { text = _now; harfbuzz_layout_set_text(layout, text); }
        var _mx = device_mouse_x_to_gui(0) - x, _my = device_mouse_y_to_gui(0) - y;
        if (mouse_check_button_pressed(mb_left))
        {
            dragging = _mx >= 0 && _mx < width && _my >= 0 && _my < harfbuzz_layout_get_size(layout).height;
            if (dragging) text_input_focus(field); else text_input_blur();
        }
        if (dragging && mouse_check_button(mb_left))
        {
            var _at = harfbuzz_layout_hit(layout, _mx, _my).index;
            text_input_set_selection(field, mouse_check_button_pressed(mb_left) ? _at : text_input_get_anchor(field), _at);
        }
        blink++;
    }
    /// In the Draw GUI event
    static draw = function()
    {
        var _a = text_input_get_anchor(field), _b = text_input_get_caret(field), _c = harfbuzz_layout_get_caret(layout, _b, false);
        // the list of candidates opens under the caret
        var _s = window_get_width() / display_get_gui_width();
        text_input_set_place(field, (x + _c.left) * _s, (y + _c.top) * _s, _s, _s, window_get_width(), window_get_height());

        draw_set_color(#bcdce8);
        var _parts = harfbuzz_layout_get_selection(layout, min(_a, _b), max(_a, _b));
        for (var _i = 0; _i < array_length(_parts); _i++) draw_rectangle(x + _parts[_i][0], y + _parts[_i][1], x + _parts[_i][2] - 1, y + _parts[_i][3] - 1, false);
        draw_set_color(c_black);
        // what the input method is still working on has a line under it
        var _composed = text_input_get_composition(field);
        if (_composed != undefined)
        {
            _parts = harfbuzz_layout_get_selection(layout, _composed.start, _composed.start + _composed.length);
            for (var _i = 0; _i < array_length(_parts); _i++) draw_line_width(x + _parts[_i][0], y + _parts[_i][3] - 1, x + _parts[_i][2], y + _parts[_i][3] - 1, 2);
        }
        harfbuzz_layout_draw(layout, x, y);
        if (text_input_get_focus() == field && (blink div 30) mod 2 == 0) draw_line_width(x + _c.left, y + _c.top, x + _c.left, y + _c.top + _c.height, 2);
    }
    static destroy = function() { text_input_destroy(field); harfbuzz_layout_destroy(layout); }
}
```

- Leave `multiline` out when Up and Down should move between wrapped lines, as above. With it, GMTextInput moves by the lines of its own layout.
- Home, End and the arrow keys left and right are GMTextInput's, and go by letters as a reader sees them.
- `text_input_get_selected_text`, copy, paste, undo, filters and phone keyboards work as with `TextInputBox`.
- `keyboard_check(vk_shift)` can be false on systems where a field hides its keys from the game. Then Shift+Up moves without selecting.
