# What draw_text does today

Measured on 2026-12-13 with runtime 2024.14.4.268 on Windows 11, `font_add` at 24 points and fonts of Windows (`tests/baseline`). Right: the same texts and
fonts in Microsoft Edge, which shapes with HarfBuzz. The runner contains FreeType, and no trace of HarfBuzz.

![draw_text beside a browser](images/draw_text_today.png)

| Text | `draw_text` |
| --- | --- |
| English, kerning | Right, as wide as in the browser |
| Vietnamese, one code for each letter | Right |
| Vietnamese with separate marks | Marks in the wrong place |
| Arabic, Persian, Urdu | Backwards (left to right), no letter joins |
| Persian half-space (U+200C) | Drawn as a visible sign |
| Hebrew | Backwards; brackets too |
| Mixed directions | Each Arabic word backwards |
| Hindi, Bengali, Tamil | Vowel signs after the letter instead of before it, no joined consonants |
| Thai | Tone marks run into the vowels above the letter |
| Khmer, Burmese | Vowels in the wrong place (one with a dotted circle), stacked consonants not stacked |
| Japanese, Chinese | Right |
| Korean syllables | Right; separate letters (jamo) stay separate |
| Emoji | Boxes above U+FFFF, no colour; families and skin tones fall apart |

Nobody here reads all of these: the judgement is the difference from the browser's picture. Not measured: other runtimes and platforms, a font made in the IDE.
