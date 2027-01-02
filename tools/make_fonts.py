#!/usr/bin/env python3
"""Cuts the Noto fonts (docs/DOWNLOADS.md) down to what the demo and the tests show, into datafiles/gmharfbuzz:
    python tools/make_fonts.py <folder with the downloaded fonts> [only these...]        needs fontTools
All layout rules stay for the letters that stay. Chinese, Japanese, Korean and emoji keep only the letters of the demo's texts.
To use other texts in the demo, add them to EXTRA and run this again. A game can do the same with its own texts and fonts."""
import json
import pathlib
import sys

from fontTools import subset
from fontTools.ttLib import TTFont
from fontTools.varLib import instancer

ROOT = pathlib.Path(__file__).resolve().parent.parent
OUT = ROOT / "source/GMHarfBuzz_gml/datafiles/gmharfbuzz"
SAMPLES = json.loads((ROOT / "tests/samples.json").read_text(encoding="utf-8"))
DEMO = "".join(p.read_text(encoding="utf-8") for p in (ROOT / "source/GMHarfBuzz_gml/scripts").glob("scr_hb_*/*.gml") if p.stem != "scr_hb_neon")
SIGNS = (ROOT / "source/GMHarfBuzz_gml/scripts/scr_hb_neon/scr_hb_neon.gml").read_text(encoding="utf-8")
EXTRA = "日本語中文人間一二三四五六七八九十百千万円年月日、。「」ー・…！？：（），0123456789"
PUNCTUATION = list(range(0x2000, 0x2070)) + [0x25CC, 0xA0, 0x20]


def texts(*languages):
    return "".join(s["text"] for s in SAMPLES if s["lang"] in languages)


def part(text, low_high):
    return [ord(c) for c in text if any(low <= ord(c) <= high for low, high in low_high)]


ASCII = list(range(0x20, 0x7F))
CJK = [(0x3000, 0x30FF), (0x4E00, 0x9FFF), (0xFF00, 0xFFEF), (0x2026, 0x2026)]
HANGUL = [(0x1100, 0x11FF), (0xAC00, 0xD7AF), (0x3000, 0x303F)]
EMOJI = [(0x1F000, 0x1FAFF), (0x2600, 0x27BF), (0x2B00, 0x2BFF), (0xFE0F, 0xFE0F), (0x200D, 0x200D)]
KEEP = {
    # file: (font, characters, axes that stay)
    "notosans": ("NotoSans", list(range(0x20, 0x250)) + list(range(0x300, 0x370)) + list(range(0x1E00, 0x1F00)) + list(range(0x370, 0x530)) + PUNCTUATION
                 + [0x20AB, 0x20AC, 0x2122, 0x2212] + list(range(0x2190, 0x2194)), ["wght"]),
    "notonaskharabic": ("NotoNaskhArabic", list(range(0x600, 0x700)) + list(range(0x750, 0x780)) + PUNCTUATION, []),
    "notonastaliqurdu": ("NotoNastaliqUrdu", list(range(0x600, 0x700)) + PUNCTUATION, []),
    "notosanshebrew": ("NotoSansHebrew", list(range(0x590, 0x600)) + PUNCTUATION, []),
    "notosansdevanagari": ("NotoSansDevanagari", list(range(0x900, 0x980)) + PUNCTUATION, []),
    "notosansbengali": ("NotoSansBengali", list(range(0x980, 0xA00)) + [0x964, 0x965] + PUNCTUATION, []),
    "notosanstamil": ("NotoSansTamil", list(range(0xB80, 0xC00)) + PUNCTUATION, []),
    "notosansthai": ("NotoSansThai", list(range(0xE00, 0xE80)) + PUNCTUATION, []),
    "notosanskhmer": ("NotoSansKhmer", list(range(0x1780, 0x1800)) + PUNCTUATION, []),
    "notosansmyanmar": ("NotoSansMyanmar", list(range(0x1000, 0x10A0)) + PUNCTUATION, []),
    "notosansjp": ("NotoSansJP", part(texts("ja") + DEMO + EXTRA, CJK) + list(range(0x3040, 0x3100)) + ASCII, []),
    "notosanssc": ("NotoSansSC", part(texts("zh-Hans") + DEMO + EXTRA, CJK) + ASCII, []),
    "notosanskr": ("NotoSansKR", part(texts("ko") + DEMO, HANGUL) + [0x1112, 0x1161, 0x11AB, 0x1100, 0x1173, 0x11AF, ord("한"), ord("글")] + ASCII, []),
    # the shops of the page "Neon": files of their own, so that the glyph numbers in reference.json stay
    "notosanssc_signs": ("NotoSansSC", part(SIGNS, [(0x4E00, 0x9FFF)]), []),
    "notosanskr_signs": ("NotoSansKR", part(SIGNS, [(0xAC00, 0xD7AF)]), []),
    "notocoloremoji": ("Noto-COLRv1", part(texts("en", "es") + DEMO, EMOJI) + [0x20E3, 0x23, 0x2A] + list(range(0x30, 0x3A)), None),
    "notocoloremoji_pictures": ("NotoColorEmoji", [0x1F600, 0x2764, 0xFE0F, 0x1F44D, 0x1F3FD], None),
}


def main():
    source = pathlib.Path(sys.argv[1])
    OUT.mkdir(parents=True, exist_ok=True)
    for name, (file, characters, axes) in KEEP.items():
        if len(sys.argv) > 2 and name not in sys.argv[2:]:
            continue
        font = TTFont(source / f"{file}.ttf")
        if axes is not None and "fvar" in font:
            pinned = {a.axisTag: a.defaultValue for a in font["fvar"].axes if a.axisTag not in axes}
            # CJK fonts begin at the thinnest weight
            if "wght" in pinned:
                pinned["wght"] = 400
            if pinned:
                font = instancer.instantiateVariableFont(font, pinned)
        if "gvar" in font:
            # fontTools wants an entry for every glyph, and Noto Sans leaves out those that don't change
            have = font["gvar"].variations
            for glyph in font.getGlyphOrder():
                if glyph not in have:
                    have[glyph] = []
        options = subset.Options()
        options.layout_features = ["*"]
        options.name_IDs = [1, 2, 13, 14, 16, 17, 256, 257, 258, 259, 260]
        options.name_languages = [0x409]
        options.hinting = False
        options.notdef_outline = True
        options.drop_tables += ["DSIG", "meta", "STAT"]
        tool = subset.Subsetter(options)
        tool.populate(unicodes=set(characters))
        tool.subset(font)
        font.save(OUT / f"{name}.ttf")
        print(f"{name}.ttf: {(OUT / f'{name}.ttf').stat().st_size} bytes, {len(font.getGlyphOrder())} glyphs")
    (OUT / "OFL.txt").write_bytes((source / "OFL.txt").read_bytes())


main()
