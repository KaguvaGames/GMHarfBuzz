#!/usr/bin/env python3
"""Asks a browser (Edge, without a window) how wide the demo's texts are and where their lines break, with the same fonts, and
compares that with gmharfbuzz_autotest_layouts.json of an autotest. Also draws the demo's first page by the browser:
    python tests/browser/compare.py <gmharfbuzz_autotest_layouts.json> [picture.png]
A browser shapes with HarfBuzz too, but finds directions, fonts and line breaks by itself."""
import functools
import html
import http.server
import json
import pathlib
import subprocess
import sys
import tempfile
import threading

ROOT = pathlib.Path(__file__).resolve().parents[2]
EDGE = r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"
FONTS = ["notosans", "notonaskharabic", "notosanshebrew", "notosansdevanagari", "notosansbengali", "notosanstamil", "notosansthai", "notosanskhmer", "notosansmyanmar", "notosansjp",
         "notosanssc", "notosanskr", "notocoloremoji"]
FIRST = {"ur": "notonastaliqurdu", "zh-Hans": "notosanssc", "ja": "notosansjp", "ko": "notosanskr"}
SCRIPT = """
document.fonts.ready.then(async () => {
  await Promise.all([...document.fonts].map(f => f.load()));
  const out = DATA.map((d, i) => {
    const b = document.getElementById('b' + i), t = b.firstChild, one = { lines: [] };
    const range = document.createRange(); range.selectNodeContents(b);
    b.style.whiteSpace = 'pre'; one.width = range.getBoundingClientRect().width; b.style.whiteSpace = 'pre-wrap';
    for (const w of d.widths) {
      b.style.width = w + 'px';
      // a new line begins where a letter lies beside or before the end of the one before, and lower
      const ends = []; let place = 0, top = null;
      const letters = [...new Intl.Segmenter('en').segment(d.text)];
      for (const s of letters) {
        range.setStart(t, s.index); range.setEnd(t, s.index + s.segment.length);
        const r = [...range.getClientRects()].find(r => r.width > 0);
        if (r) { if (top !== null && r.bottom > top + 60) ends.push([...d.text.slice(0, s.index)].length); if (top === null || r.bottom > top + 60) top = r.bottom; }
      }
      ends.push([...d.text].length); one.lines.push(ends);
    }
    b.style.width = '';
    return one;
  });
  document.body.textContent = 'RESULT' + JSON.stringify(out) + 'END';
});
"""


def main():
    ours = json.loads(pathlib.Path(sys.argv[1]).read_text(encoding="utf-8"))
    faces = "".join(f"@font-face {{ font-family: {f}; src: url(/{f}.ttf); font-weight: 100 900; }}" for f in FONTS + ["notonastaliqurdu"])
    stack = lambda lang: ", ".join(dict.fromkeys([FIRST.get(lang, "notosans")] + FONTS))
    with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as temp:
        pages = {}

        class Handler(http.server.SimpleHTTPRequestHandler):
            def do_GET(self):
                if self.path in pages:
                    body = pages[self.path].encode()
                    self.send_response(200)
                    self.send_header("Content-Type", "text/html; charset=utf-8")
                    self.send_header("Content-Length", str(len(body)))
                    self.end_headers()
                    self.wfile.write(body)
                else:
                    super().do_GET()

            def log_message(self, *_):
                pass
        server = http.server.ThreadingHTTPServer(("127.0.0.1", 0), functools.partial(Handler, directory=ROOT / "source/GMHarfBuzz_gml/datafiles/gmharfbuzz"))
        threading.Thread(target=server.serve_forever, daemon=True).start()
        blocks = "".join(f"<div id=b{i} lang={d['lang']} dir={'rtl' if d['rtl'] else 'ltr'} style='font-family: {stack(d['lang'])}'>{html.escape(d['text'])}</div>" for i, d in enumerate(ours))
        pages["/lines"] = (f"<!doctype html><meta charset=utf-8><style>{faces} div {{ font-size: 100px; line-break: strict; overflow-wrap: anywhere; position: absolute; text-rendering: geometricPrecision }}</style>{blocks}"
                           f"<script>const DATA = {json.dumps(ours)};{SCRIPT}</script>")
        shown = ""
        for i, d in enumerate(ours):
            x, y = (32 if i < 10 else 656), 100 + i % 10 * 61
            shown += (f"<small style='left:{x}px;top:{y}px'>{d['name']}</small><p lang={d['lang']} dir={'rtl' if d['rtl'] else 'ltr'} style='font-family: {stack(d['lang'])};"
                      f"font-size:{23 * min(1, 592 / (d['width'] * 0.23))}px;left:{x}px;top:{y + 14}px;width:592px'>{html.escape(d['text'])}</p>")
        pages["/page"] = (f"<!doctype html><meta charset=utf-8><style>{faces} body {{ background: #f4f1ea; color: #26313d; margin: 0 }} p, small {{ position: absolute; margin: 0; white-space: pre }}"
                          f"p {{ height: 44px; line-height: 44px }} small {{ font: 13px notosans; color: #7a8490 }}</style>{shown}")
        call = [EDGE, "--headless=new", "--disable-gpu", "--no-first-run", f"--user-data-dir={temp}", "--virtual-time-budget=20000", "--force-device-scale-factor=1"]
        url = f"http://127.0.0.1:{server.server_port}"
        if len(sys.argv) > 2:
            subprocess.run(call + ["--window-size=1280,720", f"--screenshot={pathlib.Path(sys.argv[2]).resolve()}", url + "/page"], capture_output=True, timeout=90)
        dom = subprocess.run(call + ["--dump-dom", url + "/lines"], capture_output=True, timeout=90).stdout.decode("utf-8", "replace")
        server.shutdown()
    theirs = json.loads(html.unescape(dom[dom.index("RESULT") + 6:dom.index("END")]))
    bad = 0
    for d, t in zip(ours, theirs):
        wide = abs(d["width"] - t["width"]) > 0.2
        lines = [f"{w} px: {a} and {b}" for w, a, b in zip(d["widths"], d["lines"], t["lines"]) if a != b]
        bad += wide + bool(lines)
        print(f"{d['name']}: {d['width']:.2f} px, the browser {t['width']:.2f}{' DIFFERENT' if wide else ''}; line ends {'the same' if not lines else 'DIFFERENT at ' + '; '.join(lines)}")
    print(bad, "differences in", len(ours), "texts")


main()
