# GMHarfBuzz

Text in every writing system for GameMaker. Arabic letters join, Hindi, Thai and Burmese marks go where they belong, Hebrew runs from right to left, lines break where the rules of Unicode allow it, and emoji have colours. The same letters at the same places on Windows, macOS, Linux, Android, iOS and in browsers.
Every function starts with `harfbuzz_`. Built on [HarfBuzz](https://github.com/harfbuzz/harfbuzz) 15.2.0, which also shapes the text of Chrome, Firefox and Android.

![A street in the rain at night, with neon signs of shops in several writing systems](docs/images/neon.jpg)

Page F6 of the demo: a street of shops with signs in 16 languages. Each sign writes itself letter by letter. The street, its light and the rain are the demo's own shaders. `GMHARFBUZZ_SHOW=1` saves the page as pictures.

Three more pages show letters as things in a small world (keys or touch turn and push them):

- **F7 Joining:** solid letters drop in one by one, and the word takes its joined form each time: Arabic, Urdu, Hindi, Bengali, Thai.
- **F8 Planet:** creatures on a small planet greet in 15 languages and answer with emoji.
- **F9 Tree:** a tree whose leaves are letters of many scripts.

`GMHARFBUZZ_SHOW` set to `street`, `wall`, `join`, `marks`, `planet`, `tree` or `leaves` writes that scene as raw pictures (1920x1080, 60 for each second) to the folder `harfbuzz_show` of the save folder.

```gml
// Create
fnt_game = harfbuzz_font_add("fonts/notosans.ttf");                                   // .ttf or .otf: an included file, lower-case
harfbuzz_font_add_fallback(fnt_game, harfbuzz_font_add("fonts/naskh.ttf"), "Arab");   // for the letters it lacks
harfbuzz_font_add_fallback(fnt_game, harfbuzz_font_add("fonts/emoji.ttf"), "");

// Draw, as with draw_text: the current colour, alpha and alignment
harfbuzz_draw_set_font(fnt_game, 24);
harfbuzz_draw_text(20, 20, "HP 100 مرحبا 👋");
harfbuzz_draw_text_ext(20, 60, text, -1, 400);
```

| `draw_text` today | `harfbuzz_draw_text` |
|---|---|
| ![](docs/images/draw_text_today.png) | ![](docs/images/languages.png) |

What GameMaker does today with each script: [docs/BASELINE.md](docs/BASELINE.md).

## When to use it

**A good choice for:**

- Games in Arabic, Hebrew, Hindi, Thai or Burmese, where letters join, change place or run from right to left.
- Long texts that stay: 2,000 letters took 31 µs to draw on our Windows PC, against 291 µs with draw_text_ext.
- One font for every size, with outlines, shadows, colour emoji and lines that break correctly.

**Better with something else:**

- Short texts in English, Spanish or other simple scripts: draw_text is faster (6.8 against 24 µs) and needs no extension.
- Scores and timers that change every frame: draw_text took 5.7 µs and this 104 µs, so keep GameMaker's font for numbers.
- Pixel fonts and very small text: GameMaker's own fonts look sharper there, and this extension can't read them.

## Status

Version 1.0.0, GameMaker runtime 2024.14.4. The autotest compares 954 glyphs of 29 texts (ids, places, order) with HarfBuzz's own `hb-shape`, then lines, carets, styles, drawn pixels, errors and memory. All platforms give the same checksum. The runs with 391 were before 6 checks for the demo were added.

| | autotest, 2026-12-13 |
|---|---|
| Windows 11 x64, 2 January 2027 | 397 passed, 0 failed |
| macOS 27, Apple M1, 2027-01-02 | 397 passed, 0 failed |
| Ubuntu 24.04 x64, 2027-01-02 | 397 passed, 0 failed |
| HTML5, Edge, 2027-01-02 | 396 passed, 0 failed |
| Android 15, emulator (arm64) | 391 passed, 0 failed |
| iOS, simulator (iPhone 17) | 391 passed, 0 failed |
| iPhone 13 (iOS 27.2) | 391 passed, 0 failed, same checksum |
| Pixel 9 (Android 17), 2026-12-22 | 391 passed, 0 failed, same checksum |

- **Checked against a browser:** 19 texts set with the same fonts in Edge look the same, and break their lines at the same places in 17. In Khmer and Burmese the word lists choose other words. [The comparison](docs/images/browser_comparison.png), made with `tests/browser/compare.py`. Four texts with Arabic or Hebrew are up to 27 pixels wider or narrower at size 100, because the browser takes the spaces from the first font and we take them from the script's own.
- **Checked against Unicode 17:** all test files for directions, letters, words and lines pass, 113,755 cases.
- **Nobody who reads these languages has looked at them yet.** We compared with HarfBuzz and a browser, not with readers.
- Not tried: the IDE's own *Run* button, Windows on ARM, old phones.

## The main ideas

- **Fonts and layouts are numbers** above 0. 0 means it failed. Functions never stop the game: `harfbuzz_last_error()` is a sentence, `harfbuzz_last_error_code()` a `HarfbuzzError`.
- **Any size from one picture.** Letters are kept as distance fields: they stay sharp when they are scaled or turned, and outlines and shadows cost no extra texture.
- **Letters are drawn when a text first needs them.** Nothing to choose beforehand, also for Chinese. The pages have a limit (4 pages, 16 MB) and empty themselves.
- **Texts are kept.** `harfbuzz_draw_text` works a text out once and then only draws it.
- **Places count characters** as `string_length` does.

## Functions

| | |
|---|---|
| Draw | `harfbuzz_draw_text` `harfbuzz_draw_text_ext` `harfbuzz_draw_text_transformed` `harfbuzz_draw_text_ext_transformed` |
| Settings | `harfbuzz_draw_set_font` `harfbuzz_draw_set_outline` `harfbuzz_draw_set_shadow` `harfbuzz_draw_set_language` `harfbuzz_draw_get_font` `harfbuzz_draw_get_size` `harfbuzz_draw_free` |
| Measure | `harfbuzz_string_width` `harfbuzz_string_height` `harfbuzz_string_width_ext` `harfbuzz_string_height_ext` |
| Fonts | `harfbuzz_font_add` `harfbuzz_font_create` `harfbuzz_font_create_variation` `harfbuzz_font_create_styled` `harfbuzz_font_destroy` `harfbuzz_font_exists` `harfbuzz_font_add_fallback` `harfbuzz_font_clear_fallbacks` `harfbuzz_font_set_features` `harfbuzz_font_get_info` `harfbuzz_font_get_axes` `harfbuzz_font_get_missing` |
| Layouts | `harfbuzz_layout_create` `harfbuzz_layout_draw` `harfbuzz_layout_destroy` `harfbuzz_layout_exists` `harfbuzz_layout_set_text` `harfbuzz_layout_set_option` `harfbuzz_layout_get_option` `harfbuzz_layout_set_language` `harfbuzz_layout_get_size` `harfbuzz_layout_get_lines` `harfbuzz_layout_get_glyphs` |
| Styles | `harfbuzz_layout_span` `harfbuzz_layout_span_features` `harfbuzz_layout_clear_spans` |
| Carets | `harfbuzz_layout_get_caret` `harfbuzz_layout_hit` `harfbuzz_layout_move_caret` `harfbuzz_layout_get_selection` |
| Unicode | `harfbuzz_text_get_breaks` `harfbuzz_text_is_right_to_left` `harfbuzz_words_load` `harfbuzz_words_add` `harfbuzz_shape` |
| Texture pages | `harfbuzz_preload` `harfbuzz_atlas_configure` `harfbuzz_atlas_clear` `harfbuzz_atlas_get_info` |
| General | `harfbuzz_get_version` `harfbuzz_is_ready` `harfbuzz_on_ready` `harfbuzz_last_error` `harfbuzz_last_error_code` `harfbuzz_shutdown` |

Arguments are described above each function in `GMHarfBuzz_Tools` and `GMHarfBuzz_API`, and the editor shows them.

## Fonts

The extension brings no fonts: take them from [Google Fonts](https://fonts.google.com/noto). Noto has one for every script, and its licence (SIL OFL) allows games.

- **Sizes are pixels per em**, as in CSS. GameMaker's font sizes are points: size 12 there is about 16 here.
- **Fallbacks.** Letters that a font lacks come from its fallbacks, the first one added first. With scripts (`"Arab"`, `"Deva, Beng"`: [ISO 15924](https://en.wikipedia.org/wiki/ISO_15924)), a fallback is also used before the font itself for those scripts. `harfbuzz_font_get_missing` tells what is still missing, `HarfbuzzSize.missing` too; on the screen it is a box.
- **Chinese, Japanese and Korean** share letters that each language draws in its own way. Give each language its own main font, not one font with the others as fallbacks.
- **Make them small.** Noto Sans JP has 9.6 MB, and 0.26 MB with the letters of our demo. `tools/make_fonts.py` shows how to cut a font down with fontTools. Keep all layout rules (`layout_features = ["*"]`).
- **Variable fonts:** `harfbuzz_font_create_variation(font, "wght=700")`. It shares the file with the first one.
- **OpenType features:** `harfbuzz_font_set_features(font, "tnum, liga=0")`. `tnum` gives digits of one width, good for scores.
- **Colour emoji:** COLR fonts, also version 1 with gradients, and fonts with PNG pictures (CBDT, sbix). Not those with SVG pictures.
- **Not read:** GameMaker's own fonts, WOFF, Type 1 and bitmap fonts without PNG.

## Right to left

Each paragraph follows its first letter: "שלום world" runs from right to left. A game in Arabic, Persian, Urdu or Hebrew has lines that begin with a number or an English name. Say so once:

```gml
harfbuzz_draw_set_language("ar", HarfbuzzDirection.RightToLeft);
draw_set_halign(fa_right);
```

## Lines

`harfbuzz_draw_text_ext` breaks lines by Unicode's rules: between Chinese and Japanese letters, but never before a comma. Thai, Khmer, Burmese and Lao have no spaces between words. For these, include the language's word list from `datafiles/gmharfbuzz` (0.15 to 0.5 MB; Lao comes from `tools/make_words.py`) and load it once: `harfbuzz_words_load("gmharfbuzz/thai.hbwords")`.

## Layouts

A layout is a text with styles of its own, or one that you ask about:

```gml
lay = harfbuzz_layout_create(fnt_game, 24, "Found a Magic Sword!");
harfbuzz_layout_set_option(lay, HarfbuzzOption.Width, 400);
harfbuzz_layout_set_option(lay, HarfbuzzOption.Align, HarfbuzzAlign.Center);
harfbuzz_layout_span(lay, 8, 19, HarfbuzzSpan.Color, c_yellow);    // characters 8 up to 19
harfbuzz_layout_span(lay, 8, 19, HarfbuzzSpan.Font, fnt_bold);

harfbuzz_layout_draw(lay, x, y, 1, 1, 0, c_white, 1, letters);     // letters: how many, for a text that writes itself
height = harfbuzz_layout_get_size(lay).height;
harfbuzz_layout_destroy(lay);
```

`HarfbuzzOption`: width, alignment (also justified), direction, wrapping, line height, space between letters and words, the most lines (ends with "…"), tabs.
`HarfbuzzSpan`: font, size, colour, alpha, underline, strike, shift, space, outline, shadow.

Carets, clicks and selections work in mixed directions: page F3 of the demo is a small editor. Together with GMTextInput: [docs/TEXT_INPUT.md](docs/TEXT_INPUT.md).

## Good to know

- **Draw calls.** Each text is a draw call of its own. A hundred words are fine; for thousands use one layout, or draw them once on a surface.
- **A hitch at first sight.** A new letter takes 0.1 to 0.4 ms to draw. A page of new Chinese text: call `harfbuzz_preload(font, size, text)` while loading.
- **Outlines and blur** reach up to a sixth of the size.
- **Your own shader:** ours replaces it for the text and puts it back. To colour a text with a shader, draw it on a surface first.
- **Very small text** (under about 12 pixels) is softer than GameMaker's, because letters aren't moved onto whole pixels. That is also why it can glide and scale smoothly.
- **Up to down** text (Japanese, Mongolian) isn't done.
- **In a browser** wait for `harfbuzz_is_ready()`: [docs/HTML5.md](docs/HTML5.md).

How it draws, for your own renderer: [docs/DRAWING.md](docs/DRAWING.md).

## Speed

Microseconds for one text, from page F5 of the demo:

| | Windows, i7-7700HQ | macOS, M1 | HTML5, Edge\* |
|---|---|---|---|
| `draw_text`, 43 letters | 6.8 | 2.6 | 18 |
| `harfbuzz_draw_text`, the same | 24 | 9.6 | 36 |
| `harfbuzz_draw_text`, an Arabic sentence | 28 | 9.3 | 37 |
| `draw_text`, "Score 123", a new number every frame | 5.7 | 1.4 | 5 |
| `harfbuzz_draw_text`, the same | 104 | 27 | 260 |
| `draw_text_ext`, 2,000 letters | 291 | 115 | 590 |
| `harfbuzz_draw_text_ext`, the same | 31 | 14 | 25 |
| A new text of 43 letters | 43 | 13 | 210 |
| A new Chinese letter | 341 | 98 | 900 |

\* On the i7 laptop without its graphics card. The best of several runs, as the machines were busy: expect up to three times as much on a hot laptop.

Short texts that stay cost more than with `draw_text`, long ones much less. Numbers that change every frame are the weak spot: up to about ten are no problem.

## Building

Edit `source/spec.gmidl` and `source/src/`, never the generated files. `bash tools/mac/extgen.sh` runs [extgen](https://github.com/YoYoGames/extgen) and puts our patches back.

| | |
|---|---|
| Windows | `tools/windows/hb_build.ps1`, autotest: `hb_task.ps1` |
| macOS | `tools/mac/hb_run_mac.sh` builds and tests |
| Linux | `tools/linux/hb_build.sh`, on Ubuntu 22.04 for old systems |
| HTML5 | `tools/web/build_wasm.sh` (emscripten), `tools/web/run_web.sh` tests in Edge |
| Android | `tools/windows/hb_android.ps1`, `hb_apk.ps1`, `tools/mac/hb_run_emu.sh` |
| iOS | `tools/mac/hb_ios_build.sh`, `hb_ios_sim.sh` |
| C++ alone | `tests/run.sh` `unicode.sh` `shape.sh` `layout.sh` `speed.sh` |
| Against a browser | `tests/browser/compare.py` |

The autotest runs with the environment variable `GMHARFBUZZ_AUTOTEST=1`, the argument `-autotest` or `?autotest=1`, and writes `gmharfbuzz_autotest_log.txt`.

## Support

GMHarfBuzz is free, also in games that you sell (see the licence). If it helps your game, you can support Kaguva
on Ko-fi: https://ko-fi.com/kaguva. Tips pay for new extensions and test devices. They are never required.

## Licences

GMHarfBuzz: free to use, also in games you sell. Your game's credits must say "Uses GMHarfBuzz by Kaguva". See [LICENSE](LICENSE).

HarfBuzz (Old MIT), SheenBidi (Apache-2.0), libunibreak (zlib), stb_image (public domain). No GPL or LGPL. The notices belong into your game's credits: [LICENSES.md](LICENSES.md).
