# Downloads this project needs (asked for on 2026-12-13)

| What | Source | Size | Licence | Used for |
| --- | --- | --- | --- | --- |
| HarfBuzz 15.2.0 source | github.com/harfbuzz/harfbuzz, release 15.2.0 | 20.8 MB | Old MIT | shaping, outlines, colour glyphs, HarfBuzz's own test fonts and expected results |
| HarfBuzz 15.2.0 for Windows (hb-view, hb-shape) | same release, harfbuzz-win64-15.2.0.zip | 6.7 MB | Old MIT | reference pictures, test only, never shipped |
| SheenBidi 3.1.0 source | github.com/Tehreer/SheenBidi | about 7 MB | Apache-2.0 | right-to-left ordering |
| libunibreak 8.0.1 source | github.com/adah1972/libunibreak | 1.1 MB | zlib | line and letter breaks by the Unicode rules |
| stb_image.h | github.com/nothings/stb | 0.3 MB | public domain / MIT | PNG emoji inside fonts |
| Word lists: Thai, Khmer, Burmese, Lao | github.com/unicode-org/icu, data/brkitr/dictionaries | 4.4 MB | Unicode-3.0 and BSD style | line breaks in scripts without spaces |
| Noto Sans, Sans Hebrew, Devanagari, Bengali, Tamil, Thai, Khmer, Myanmar, Naskh Arabic, Nastaliq Urdu | github.com/google/fonts (commit 97b86ff) | 6.0 MB together | SIL OFL 1.1 | demo and tests |
| Noto Sans JP, SC, KR | same | 9.6 + 17.8 + 10.4 MB | SIL OFL 1.1 | cut down to the demo's letters before use |
| Noto Color Emoji, vector (COLRv1) and picture (CBDT) | github.com/googlefonts/noto-emoji, `2D/fonts/` | about 5 + 11 MB | SIL OFL 1.1 | cut down to the demo's emoji before use |

The user said yes to this list on 2026-12-13. SHA-256 sums of what came:

```
623545ee563622f60e87a8bdb9c4ae708d979416dcaad10d497ac06c5cd5dac1 *src/SheenBidi-3.1.0.tar.gz
e2ec49090744383cdbe7df808c1cedaafba06a97be8dc4211fe546ba585f12cb *src/harfbuzz-15.2.0.tar.xz
43c087782785cb87eb487e4347daa48952983551ab66a497fef680717c43f671 *src/harfbuzz-win64-15.2.0.zip
ac0dcc96c395bc86ff7f86f6b91d8b45bc8c39db775f3f1e73f947a11520737b *src/libunibreak-8.0.1.tar.gz
dfc2aadda6295f67f677587773f25e5bf8c8ad427ed0db7c518525c91e72e020 *src/stb_image.h
61d8abc3d9102b2f9bf0c9f44db0d7ab89b18172d8cd26832e4c83174bd8673b *words/burmesedict.txt
87bee2d17cd5148aa36957eb05409eefc124de8ad519b81b789298ef3e60b5d9 *words/khmerdict.txt
3c876934a3fa81031d2333525eafaca6a7c9f842e3b98f18c38880420afb5d36 *words/laodict.txt
3166abde40c0f44ab91c28f5ce96d7d1472cb7882e1c0bda0a72f8f69dba4274 *words/thaidict.txt
b8e25ea68db82f9e4d0aee921f4420be2be39887bd5c893a2ad98710531f9d0c *fonts/Noto-COLRv1.ttf
15671215ab769fdc7162a045d56fd7d7e477c51b04e6b3c761d914d8fdd6cc44 *fonts/NotoColorEmoji.ttf
67b5a525a661b607971fbd3f96a81b89d3a768e74534fca84f18ac97e6fab72f *fonts/NotoNaskhArabic.ttf
98a4787f34eb6fde57fb9a1121a8f216301196ab0da98ea110cad581be8abbcd *fonts/NotoNastaliqUrdu.ttf
bfb7bb691513f12e734dc346c03a03f784912432d7e3fa8e56efcf906fe86b3d *fonts/NotoSans.ttf
dcd42978094e584a849c84a51450eeac40c8826057d566ea6d4b9627a403a05a *fonts/NotoSansBengali.ttf
14ec4af41f27482216d1c2229f417ff9b1425e1babb014e57d1d40d03229853e *fonts/NotoSansDevanagari.ttf
7ef36a2c3593758cdb622e1bdef4f84523e92fbc3ccc667438dd80ff54c2de88 *fonts/NotoSansHebrew.ttf
c2f3b4d463500a2ddcd3849cded1fceeb9fd6d1c32e6cbecd568453ba50fc68f *fonts/NotoSansJP.ttf
194018e6b2b293a7964f037b25c0249ce1418bc9ab3c971060a03aa57861e252 *fonts/NotoSansKR.ttf
f37a8431a0c5d5ed2f81a767417546aca576a81fb7eff9c924d46aecf828f2ca *fonts/NotoSansKhmer.ttf
7abbbfbe2514105d7ce94937aee3feb2ba89b73a256c8b77b5866bd9b83e32ec *fonts/NotoSansMyanmar.ttf
a3041811a78c361b1de50f953c805e0244951c21c5bd412f7232ef0d899af0da *fonts/NotoSansSC.ttf
aa3a9b321f4b0bb2c40203ffbde9af89713227866e0e13f76e5b9eeea727cf88 *fonts/NotoSansTamil.ttf
5a1c559bb539583c8a1fd99d1c5b9491e5e14478c9cd2bd0970d5c3096cc9ef8 *fonts/NotoSansThai.ttf
cee9892f9f0cc8fe882c9e9537ee6a89621d86ee7ceaf70b02e2b2b1c25c061a *fonts/OFL.txt
```
