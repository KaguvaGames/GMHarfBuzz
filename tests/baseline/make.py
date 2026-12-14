"""What draw_text does with each script today, beside a browser. Laptop: python tests/baseline/make.py <work folder>
Makes a small project with fonts of this Windows (never shipped), builds and runs it, and draws the same texts in headless Edge.
Result: <work>/compare.png and <work>/widths.txt"""
import glob, json, os, pathlib, shutil, subprocess, sys, time
HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(ROOT / 'tools'))
from demo_templates import *
W = pathlib.Path(sys.argv[1]).resolve(); P = W / 'proj'; NAME = 'HBBaseline'
BUILD = not (W / 'game.zip').exists()  # delete game.zip to build again
if BUILD: shutil.rmtree(P, ignore_errors=True)
(P / 'datafiles').mkdir(parents=True, exist_ok=True)
samples = json.loads((HERE.parent / 'samples.json').read_text('utf-8'))
fonts = sorted({s['win'] for s in samples})
for f in fonts: shutil.copy('C:/Windows/Fonts/' + f, P / 'datafiles' / f)
shutil.copy(HERE.parent / 'samples.json', P / 'datafiles/samples.json')
for e in ('Create_0', 'Draw_64'):
    (P / 'objects/obj_app').mkdir(parents=True, exist_ok=True); shutil.copy(HERE / (e + '.gml'), P / 'objects/obj_app')
write(P / 'objects/obj_app/obj_app.yy', object_yy('obj_app', [(0, 0), (64, 8)], None))
write(P / 'rooms/rm_app/rm_app.yy', room_yy('rm_app', ['obj_app']).replace('"Height":720', '"Height":1400'))
shutil.copytree(ROOT / 'source/GMHarfBuzz_gml/options', P / 'options', dirs_exist_ok=True)
write(P / (NAME + '.yyp'), project_yy(NAME, [('obj_app', 'objects/obj_app/obj_app.yy'), ('rm_app', 'rooms/rm_app/rm_app.yy')], ['rm_app'], fonts + ['samples.json']))

RT = sys.argv[2] if len(sys.argv) > 2 else 'C:/ProgramData/GameMakerStudio2/Cache/runtimes/runtime-2024.14.4.268'
uf = [os.path.dirname(x) for x in glob.glob(os.environ['APPDATA'] + '/GameMakerStudio2/*/licence.plist')][0]
if BUILD:
    shutil.rmtree(W / 'bin', ignore_errors=True); (W / 'bin').mkdir()
    with open(W / 'igor.log', 'w') as log:
        subprocess.run([RT + '/bin/igor/windows/x64/Igor.exe', '-j=4', f'--project={P / (NAME + ".yyp")}', f'--rp={RT}', f'--uf={uf}', f'--cache={W / "cache"}', f'--temp={W / "temp"}',
                        f'--of={W / "bin/game.win"}', f'--tf={W / "game.zip"}', '-r=VM', '--', 'windows', 'PackageZip'], stdout=log, stderr=log, cwd=W)
    shutil.unpack_archive(W / 'game.zip', W / 'bin')
save = pathlib.Path(os.environ['LOCALAPPDATA']) / NAME
shutil.rmtree(save, ignore_errors=True)
p = subprocess.Popen([RT + '/windows/x64/Runner.exe', '-game', str(W / 'bin/data.win'), '-debugoutput', str(W / 'runner.log')], cwd=W / 'bin')
try: p.wait(600)
except subprocess.TimeoutExpired: p.kill(); print('TIMEOUT')
shutil.copy(save / 'draw_text.png', W); ours = json.loads((save / 'widths.json').read_text())

css = ''.join(f'@font-face{{font-family:"{f}";src:url("proj/datafiles/{f}")}}' for f in fonts)
rows = ''.join(f'<div lang="{s["lang"]}" style="top:{i*72+30}px;font-family:\'{s["win"]}\'"><span dir="auto">{s["text"]}</span></div>' for i, s in enumerate(samples))
(W / 'ref.html').write_text(f'<meta charset=utf-8><style>{css}body{{margin:0;background:#202830;color:#fff}}div{{position:absolute;left:10px;font-size:32px;white-space:nowrap}}</style>{rows}'
    '<script>document.fonts.ready.then(()=>{document.title=1})</script>', 'utf-8')
edge = 'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe'
subprocess.run([edge, '--headless=new', '--disable-gpu', '--allow-file-access-from-files', f'--user-data-dir={W / "edge"}', '--window-size=1280,1400', '--virtual-time-budget=8000',
                f'--screenshot={W / "browser.png"}', (W / 'ref.html').as_uri()], capture_output=True, timeout=120)
from PIL import Image, ImageDraw
a, b = Image.open(W / 'draw_text.png').convert('RGB'), Image.open(W / 'browser.png').convert('RGB')
c = Image.new('RGB', (2000, 1400), '#202830'); c.paste(a.crop((0, 0, 1000, 1400)), (0, 0)); c.paste(b.crop((0, 0, 1000, 1400)), (1000, 0))
d = ImageDraw.Draw(c); d.line((995, 0, 995, 1400), fill='#888'); d.text((1010, 4), 'Browser (HarfBuzz)', fill='#fc6'); d.text((600, 4), 'draw_text', fill='#fc6')
c.save(W / 'compare.png'); print(json.dumps(ours, ensure_ascii=True))
