"""Makes extensions/GMHarfBuzz/GMHarfBuzz.js: the WebAssembly module (deflated, base64), tools/web/bridge.js and one function per export.

    python tools/web/make_web.py <GMHarfBuzz.wasm>   writes GMHarfBuzz.js (tools/web/build_wasm.sh calls it)
    python tools/web/make_web.py --yy              puts GMHarfBuzz.js and the libraries back into GMHarfBuzz.yy (extgen leaves them out)
"""
import base64, gzip, pathlib, re, sys, zlib

ROOT = pathlib.Path(__file__).resolve().parents[2]
EXT = ROOT / 'source/GMHarfBuzz_gml/extensions/GMHarfBuzz'


def exports():
    text = (EXT / 'source/code_gen/native/GMHarfBuzzInternal_exports.h').read_text(encoding='utf-8')
    for ret, name, params in re.findall(r'^GMEXPORT (double|char\*) (__EXT_NATIVE__\w+)\((.*?)\);', text, re.M):
        params = [p.strip().rsplit(' ', 1) for p in params.split(',') if p.strip()]
        yield ret, name, [(t, n) for t, n in params]


def function(ret, name, params):
    if name.endswith('_queue_buffer'):
        return f'function {name}(b, n) {{ return GMHarfBuzz_wasm.queue(b, n); }}'
    if name.endswith('_invocation_handler'):
        return f'function {name}(b, n) {{ return GMHarfBuzz_wasm.events(b, n); }}'
    names = [n for _, n in params]
    none = "''" if ret == 'char*' else '0'
    if names[:1] == ['__arg_buffer']:
        sig = 'b, n, r, m' if '__ret_buffer' in names else 'b, n'
        assert ret == 'double'
        if name.endswith('harfbuzz_on_ready'): # may be called before WebAssembly is there
            return f'function {name}(b, n) {{ if (!GMHarfBuzz_wasm.ready()) {{ var c = b.slice(0, n); return GMHarfBuzz_wasm.postpone(function () {{ {name}(c, n); }}); }} return GMHarfBuzz_wasm.packed(GMHarfBuzz_wasm.exports().{name}, b, n); }}'
        return f'function {name}({sig}) {{ var e = GMHarfBuzz_wasm.exports(); return e === null ? 0 : GMHarfBuzz_wasm.packed(e.{name}, {sig}); }}'
    has_ret = '__ret_buffer' in names
    js, call = [], []
    for i, (t, n) in enumerate(params):
        v = chr(97 + i)
        js.append(v)
        call.append('GMHarfBuzz_wasm.ret()' if n == '__ret_buffer' else f'GMHarfBuzz_wasm.text({v}, {i})' if t == 'char*' else v if n.startswith('__ret') else f'GMHarfBuzz_wasm.num({v})')
    expr = f'GMHarfBuzz_wasm.exports().{name}({", ".join(call)})'
    if ret == 'char*':
        expr = f'GMHarfBuzz_wasm.string({expr})'
    if has_ret:
        body = f'var v = {expr}; GMHarfBuzz_wasm.result({js[-2]}, {js[-1]}); return v;'
    else:
        body = f'return {expr};'
    return f'function {name}({", ".join(js)}) {{ if (!GMHarfBuzz_wasm.ready()) return {none}; {body} }}'


def make(wasm, to=EXT / 'GMHarfBuzz.js'):
    data = pathlib.Path(wasm).read_bytes()
    out = (ROOT / 'tools/web/bridge.js').read_text(encoding='utf-8')
    out += '\n'.join(function(*e) for e in exports())
    packer = zlib.compressobj(9, zlib.DEFLATED, -15)
    packed = packer.compress(data) + packer.flush()
    out += "\n\nGMHarfBuzz_wasm.load('" + base64.b64encode(packed).decode() + f"', {len(data)});\n"
    pathlib.Path(to).write_text(out, encoding='utf-8', newline='\n')
    print(f'{to}: {len(out) / 1024:.0f} KB, {len(gzip.compress(out.encode(), 9)) / 1024:.0f} KB gzipped '
          f'(wasm alone {len(data) / 1024:.0f} KB, {len(gzip.compress(data, 9)) / 1024:.0f} KB gzipped)')


def yy():
    """extgen writes GMHarfBuzz.yy without the libraries of each platform"""
    path = EXT / 'GMHarfBuzz.yy'
    text = path.read_text(encoding='utf-8')
    assert '"ProxyFiles": [' in text
    for name, mask in (('libGMHarfBuzz.so', 7), ('libGMHarfBuzz.dylib', 1), ('GMHarfBuzz.dll', 6), ('GMHarfBuzz.js', 5)):
        if f'"{name}"' in text:
            continue
        entry = f'''
        {{
          "$GMProxyFile": "",
          "%Name": "{name}",
          "name": "{name}",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": {mask}
        }},'''
        text = text.replace('"ProxyFiles": [', '"ProxyFiles": [' + entry, 1)
        print(name, 'added to GMHarfBuzz.yy')
    path.write_text(text, encoding='utf-8', newline='\n')


if __name__ == '__main__':
    yy() if sys.argv[1:] == ['--yy'] else make(*sys.argv[1:3])
