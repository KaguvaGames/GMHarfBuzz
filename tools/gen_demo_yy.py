"""Writes the demo's .yy files and GMHarfBuzz.yyp by hand (never gm-cli resourcetool): python tools/gen_demo_yy.py"""
import os, sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
G = os.path.join(ROOT, 'source', 'GMHarfBuzz_gml')
sys.path.insert(0, os.path.join(ROOT, 'tools'))
from demo_templates import *

# event file -> (number, type)
EV = {"Create_0": (0, 0), "Step_0": (0, 3), "Draw_64": (64, 8), "Draw_75": (75, 8), "CleanUp_0": (0, 12)}
d = os.path.join(G, 'objects', 'obj_hb_app')
write(os.path.join(d, 'obj_hb_app.yy'), object_yy('obj_hb_app', [EV[f[:-4]] for f in sorted(os.listdir(d)) if f.endswith('.gml')], None))
SCRIPTS = ["scr_hb_demo", "scr_hb_neon", "scr_hb_stage", "scr_hb_join", "scr_hb_planet", "scr_hb_tree", "scr_hb_tests", "scr_hb_bench"]
for s in SCRIPTS:
    write(os.path.join(G, 'scripts', s, s + '.yy'), script_yy(s))
write(os.path.join(G, 'rooms', 'rm_hb_demo', 'rm_hb_demo.yy'), room_yy('rm_hb_demo', ['obj_hb_app']))

res = [("ExtensionCore", "extensions/ExtensionCore/ExtensionCore.yy"), ("GMHarfBuzz", "extensions/GMHarfBuzz/GMHarfBuzz.yy")]
res += [(s, f"scripts/{s}/{s}.yy") for s in ["ExtensionCore_api", "ExtensionCore_exports", "GMHarfBuzz_API", "GMHarfBuzz_Tools"] + SCRIPTS]
res += [(s, f"shaders/{s}/{s}.yy") for s in ["shd_harfbuzz", "shd_harfbuzz_copy", "shd_hb_glow", "shd_hb_street", "shd_hb_toys"]]
res += [("obj_hb_app", "objects/obj_hb_app/obj_hb_app.yy"), ("rm_hb_demo", "rooms/rm_hb_demo/rm_hb_demo.yy")]
write(os.path.join(G, 'GMHarfBuzz.yyp'), project_yy('GMHarfBuzz', res, ['rm_hb_demo'], ['gmharfbuzz/' + f for f in sorted(os.listdir(os.path.join(G, 'datafiles', 'gmharfbuzz')))]))
print('ok', len(res), 'resources')
