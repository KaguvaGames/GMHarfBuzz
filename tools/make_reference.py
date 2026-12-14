#!/usr/bin/env python3
"""Writes datafiles/gmharfbuzz/reference.json: what HarfBuzz's own program hb-shape says about the demo's texts and fonts.
Run tools/make_fonts.py first, then:
    python tools/make_reference.py write <folder with the fonts, as hb-shape will see it>      writes hb_calls.txt
    hb-shape --batch < hb_calls.txt > hb_answers.txt                                           on any machine
    python tools/make_reference.py hb_answers.txt """
import json
import pathlib
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
DATA = ROOT / "source/GMHarfBuzz_gml/datafiles/gmharfbuzz"
SAMPLES = {s["name"]: s for s in json.loads((ROOT / "tests/samples.json").read_text(encoding="utf-8"))}

# title, font, text or the name of a sample, right to left, script, language, features, axes
TEXTS = [
    ("English", "notosans", "English", 0, "Latn", "en", "", ""),
    ("English, bold", "notosans", "English", 0, "Latn", "en", "", "wght=700"),
    ("English, weight 333", "notosans", "English", 0, "Latn", "en", "", "wght=333"),
    ("English, no ligatures", "notosans", "English", 0, "Latn", "en", "liga=0", ""),
    ("English, no kerning", "notosans", "English", 0, "Latn", "en", "kern=0", ""),
    ("English, small capitals", "notosans", "English", 0, "Latn", "en", "smcp", ""),
    ("Digits of one width, and a crossed zero", "notosans", "101 0.0", 0, "Latn", "en", "tnum, zero", ""),
    ("Vietnamese", "notosans", "Vietnamese", 0, "Latn", "vi", "", ""),
    ("Vietnamese, separate marks", "notosans", "Vietnamese, separate marks", 0, "Latn", "vi", "", ""),
    ("Arabic", "notonaskharabic", "Arabic", 1, "Arab", "ar", "", ""),
    ("Arabic with vowels", "notonaskharabic", "السَّلَامُ عَلَيْكُمْ", 1, "Arab", "ar", "", ""),
    ("Persian", "notonaskharabic", "Persian", 1, "Arab", "fa", "", ""),
    ("Urdu", "notonastaliqurdu", "Urdu", 1, "Arab", "ur", "", ""),
    ("Urdu in Naskh", "notonaskharabic", "Urdu", 1, "Arab", "ur", "", ""),
    ("Hebrew with vowels", "notosanshebrew", "שָׁלוֹם עוֹלָם", 1, "Hebr", "he", "", ""),
    ("Hindi", "notosansdevanagari", "Hindi", 0, "Deva", "hi", "", ""),
    ("Marathi and Nepali conjuncts", "notosansdevanagari", "क्ष त्र ज्ञ श्र र्‍य द्ध्य", 0, "Deva", "mr", "", ""),
    ("Bengali", "notosansbengali", "Bengali", 0, "Beng", "bn", "", ""),
    ("Tamil", "notosanstamil", "Tamil", 0, "Taml", "ta", "", ""),
    ("Thai", "notosansthai", "Thai", 0, "Thai", "th", "", ""),
    ("Khmer", "notosanskhmer", "Khmer", 0, "Khmr", "km", "", ""),
    ("Burmese", "notosansmyanmar", "Burmese", 0, "Mymr", "my", "", ""),
    ("Japanese", "notosansjp", "Japanese", 0, "Jpan", "ja", "", ""),
    ("Japanese, narrow punctuation", "notosansjp", "Japanese", 0, "Kana", "ja", "palt", ""),
    ("Chinese", "notosanssc", "Chinese", 0, "Hani", "zh-Hans", "", ""),
    ("Korean", "notosanskr", "Korean", 0, "Hang", "ko", "", ""),
    ("Korean, separate letters", "notosanskr", "Korean, separate letters", 0, "Hang", "ko", "", ""),
    ("Emoji", "notocoloremoji", "👩‍💻👨‍👩‍👧‍👦🇲🇽👍🏽❤️1️⃣", 0, "Zyyy", "und", "", ""),
    ("A mark alone", "notosansdevanagari", "ि", 0, "Deva", "hi", "", ""),
]


def main():
    program, fonts = sys.argv[1:2], sys.argv[2] if len(sys.argv) > 2 else ""
    out, calls, count = [], [], 0
    for title, font, text, rtl, script, language, features, axes in TEXTS:
        text = SAMPLES[text]["text"] if text in SAMPLES else text
        script = "Hira" if script == "Jpan" else script
        call = [f"{fonts}/{font}.ttf", "--output-format=json", "--no-glyph-names", "--bot", "--eot", "--shapers=ot", f"--direction={'rtl' if rtl else 'ltr'}", f"--script={script}",
                f"--language={language}"]
        if features:
            call.append(f"--features={features.replace(' ', '')}")
        if axes:
            call.append(f"--variations={axes}")
        calls.append(";".join(call + [f"--unicodes={','.join('%04X' % ord(c) for c in text)}"]))
        out.append({"title": title, "font": font, "text": text, "rtl": bool(rtl), "script_tag": script, "language": language, "features": features, "axes": axes})
    # hb-shape's --batch mode takes one call a line. It is a file here, because a pipe through ssh doesn't end
    if program == ["write"]:
        pathlib.Path("hb_calls.txt").write_text("\n".join(calls) + "\n", encoding="utf-8", newline="")
        return
    result = pathlib.Path(program[0]).read_text(encoding="utf-8")
    lines = [line for line in result.splitlines() if line.startswith("[")]
    assert len(lines) == len(out), result[:500]
    for one, line in zip(out, lines):
        one["glyphs"] = [v for g in json.loads(line) for v in (g["g"], g["cl"], g["dx"], g["dy"], g["ax"], g["ay"])]
        assert one["glyphs"] and all(one["glyphs"][0::6]), f"{one['title']}: a missing glyph {one['glyphs']}"
        count += len(one["glyphs"]) // 6
    (DATA / "reference.json").write_text(json.dumps(out, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")
    print(len(out), "texts,", count, "glyphs")


main()
