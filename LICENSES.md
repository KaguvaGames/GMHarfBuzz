# Licences

GMHarfBuzz itself is under the licence in [LICENSE](LICENSE). It contains these parts. All of them may be used in commercial and
closed games; all ask that their notice goes along with the game (in the credits, or in a text file).

| Part | Version | Licence | In the library? |
| --- | --- | --- | --- |
| [HarfBuzz](https://github.com/harfbuzz/harfbuzz) | 15.2.0 | Old MIT: `third_party/harfbuzz/COPYING` | yes |
| [SheenBidi](https://github.com/Tehreer/SheenBidi) | 3.1.0 | Apache-2.0: `third_party/sheenbidi/LICENSE`, `NOTICE` | yes |
| [libunibreak](https://github.com/adah1972/libunibreak) | 8.0.1 | zlib: `third_party/unibreak/LICENCE` | yes |
| [stb_image](https://github.com/nothings/stb) | 2.34 | public domain, or MIT (at the end of the file) | yes |
| Unicode data inside the three above | 17 | Unicode-3.0 (no notice needed in a program, only with the data) | yes |
| Word lists of [ICU](https://github.com/unicode-org/icu): `thai`, `khmer`, `burmese`, `lao` `.hbwords` | main, 2026-12-13 | Unicode-3.0; Burmese and Lao also the BSD terms below | only if your game ships them |
| [Noto](https://github.com/google/fonts) fonts and [Noto Emoji](https://github.com/googlefonts/noto-emoji) | see [docs/DOWNLOADS.md](docs/DOWNLOADS.md) | SIL Open Font License 1.1: `datafiles/gmharfbuzz/OFL.txt` | demo and tests only; OFL.txt must go with the fonts |

No part is under the GPL or LGPL: right-to-left text is ordered by SheenBidi, not by FriBidi.
The paths `third_party/...` begin in `source/GMHarfBuzz_gml/extensions/GMHarfBuzz/source/`.

## Word lists

`tools/make_words.py` packs ICU's lists into `.hbwords` files. The words are the same; only the form changed.

Thai: Copyright (c) 2006-2015 International Business Machines Corporation, Apple Inc., and others. All Rights Reserved.
Khmer: Copyright (c) 2011-2015 International Business Machines Corporation and others. All Rights Reserved.
Both under the terms at http://www.unicode.org/copyright.html

### Burmese

```
 License & terms of use: http://www.unicode.org/copyright.html
Copyright (c) 2015 International Business Machines Corporation
and others. All Rights Reserved.

burmese-word-list.txt from LeRoy Benjamin Sharon,
with special thanks to Robert Martin Campbell.

This list was created to aid in word wrapping, word segmentation, and spell
checking. It aims to be an exhaustive list of all words in the Burmese language.

Sources include:
- The my-l10n project, hosted at https://code.google.com/p/my-l10n/
- http://sourceforge.net/projects/ncsoft/files/Myanmar-English%20Dictionary/

This list is part of a project hosted at:
  github.com/kanyawtech/myanmar-karen-word-lists

Also for more information and additional projects, see:
  kanyawtech.org

This file is derived from the above dictionary, but:
modified header; deleted parenthetical annotations and final space; deleted
duplicate entries; deleted entries with medial or final hyphens, entries
containing text in Latin/Arabic/NKo script, entries containing medial space,
equals sign, comma, underscore, colon, exclamation point, semicolon, ellipsis,
asterisk, solidus, space, or
\u0361, \u0fff, \u0004, \u0001, \u200b, \u05A1, \u001E, etc.
--------------------------------------------------------------------------------
Copyright (c) 2013, LeRoy Benjamin Sharon
All rights reserved.

Redistribution and use in source and binary forms, with or without modification,
are permitted provided that the following conditions are met:

  Redistributions of source code must retain the above copyright notice, this
  list of conditions and the following disclaimer.

  Redistributions in binary form must reproduce the above copyright notice, this
  list of conditions and the following disclaimer in the documentation and/or
  other materials provided with the distribution.

  Neither the name Myanmar Karen Word Lists, nor the names of its
  contributors may be used to endorse or promote products derived from
  this software without specific prior written permission.

THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS" AND
ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED
WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE
DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDER OR CONTRIBUTORS BE LIABLE FOR
ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES
(INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES;
LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON
ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT
(INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF THIS
SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
--------------------------------------------------------------------------------
```

### Lao

```
 License & terms of use: http://www.unicode.org/copyright.html
Copyright (c) 2015 International Business Machines Corporation
and others. All Rights Reserved.

Lao Word List from Brian Eugene Wilson, Robert Martin Campbell;
with special thanks to Erik Mundall, Arlyta Keosamone, and Bualong Nyoukmai.

This word list was created in order to aid in word wrapping issues.

Project:    https://github.com/rober42539/lao-dictionary
Dictionary: https://github.com/rober42539/lao-dictionary/laodict.txt
License:    https://github.com/rober42539/lao-dictionary/LICENSE.txt
Readme:     https://github.com/rober42539/lao-dictionary/README.md

This file is derived from the above dictionary version of Nov 22, 2020
   @4aa4567ebc3f86a09fbc5a6948ea05ea411707e1.
Modified the header.
--------------------------------------------------------------------------------
Copyright (C) 2013 Brian Eugene Wilson, Robert Martin Campbell.
All rights reserved.

Redistribution and use in source and binary forms, with or without modification,
are permitted provided that the following conditions are met:

	Redistributions of source code must retain the above copyright notice, this
	list of conditions and the following disclaimer. Redistributions in binary
	form must reproduce the above copyright notice, this list of conditions and
	the following disclaimer in the documentation and/or other materials
	provided with the distribution.

THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS" AND
ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED
WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE
DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDER OR CONTRIBUTORS BE LIABLE FOR
ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES
(INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES;
LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON
ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT
(INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF THIS
SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
--------------------------------------------------------------------------------
```
