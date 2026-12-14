# HTML5

The browser runs the same C++ as the other platforms, compiled to WebAssembly and packed into `GMHarfBuzz.js`. The autotest gives the same glyphs, positions and
checksum there as on Windows.

## Wait until it is ready

`harfbuzz_is_ready()` is true at once in most browsers. Some refuse to start a module of this size while the page waits, and then it takes a moment longer:

```gml
// Step event of the first room
if (!harfbuzz_is_ready()) exit;
font = harfbuzz_font_add("notosans.ttf");
room_goto_next();
```

Before that, functions return 0, an empty text or `undefined`, and draw nothing.

Included files load at once, as with GameMaker's own file functions. A font from another address goes through `http_get_file` or `buffer_load_async`, then
`harfbuzz_font_create`.

## How much it adds to the download

| | with gzip | leaves out |
|---|---|---|
| `GMHarfBuzz.js` | 371 KB | nothing |
| `extras/GMHarfBuzz_small.js` | 263 KB | colour emoji, `.otf` fonts with CFF outlines, Apple's own tables (AAT) |

For the small one, copy `extras/GMHarfBuzz_small.js` over `extensions/GMHarfBuzz/GMHarfBuzz.js`. It passes all tests except those of colour emoji. In it, an emoji of a
colour font takes its place but shows nothing. Most fonts from Google Fonts are TrueType (`.ttf`) and work.

Fonts usually weigh more than the code. A whole Noto Sans has 600 KB; Chinese, Japanese and Korean fonts have 5 to 20 MB. Ship only the letters the game uses:
`pyftsubset font.ttf --text-file=all_texts.txt --layout-features='*'` (from fontTools), or see `tools/make_fonts.py`. A font with fewer letters is still whole for shaping
as long as `--layout-features='*'` is there.

## What is different

- Letters need WebGL: set it to *Required* in the HTML5 options.
- New letters cost more than on Windows: about 1 to 2 ms for a Chinese letter on a laptop. Call `harfbuzz_preload` behind a loading screen.
- A text that changes every frame costs 0.2 to 0.4 ms. For a score or a timer in English, `draw_text` is faster.
- It needs a browser of 2023 or later.

## For those who change the extension

Three things of the HTML5 runner (2024.14.4) that GMHarfBuzz works around, in `__harfbuzz_pages` and `__harfbuzz_put`:

1. `buffer_set_surface` gives a wrong picture with any offset but 0.
2. `buffer_set_surface` reads the buffer later, when the browser draws. A buffer that is written again in the same frame shows the newer bytes. `buffer_get_surface`
   right after it hides the fault.
3. `surface_copy` and the built-in shader leave out texels with an alpha of 0, even without blending and alpha test.

`bash tools/web/build_wasm.sh [small]` compiles (emscripten 4.0.15 on the Mac), `bash tools/web/run_web.sh` builds the demo and tests it in a hidden Edge.
