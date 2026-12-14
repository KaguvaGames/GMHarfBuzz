#!/bin/bash
# Compiles the extension to WebAssembly on the Mac (emsdk 4.0.15) and makes GMHarfBuzz.js here. From the laptop, Git Bash.
#     bash tools/web/build_wasm.sh          the whole library
#     bash tools/web/build_wasm.sh small    without colour emoji, .otf fonts with CFF outlines and Apple's own tables, into extras/GMHarfBuzz_small.js: copy it over extensions/GMHarfBuzz/GMHarfBuzz.js
set -e
SMALL="${1:-}"
cd "$(dirname "$0")/../.."
bash tools/mac/sync_to_mac.sh
ssh macmini "~/tools/heavy.sh bash -s -- $SMALL" <<'R'
set -e -o pipefail
source ~/tools/emsdk/emsdk_env.sh >/dev/null 2>&1
S=~/Github/GMHarfBuzz/source/GMHarfBuzz_gml/extensions/GMHarfBuzz/source; O=/tmp/gmharfbuzz_wasm; rm -rf $O; mkdir -p $O; cd $O
T=$S/third_party
# The same definitions as third_party/CMakeLists.txt, without those that begin or end a list there
DEF=$(sed -n '/^set(_HB_DEFINES/,/)/p' $T/CMakeLists.txt | tr -d '()' | sed 's/^set_HB_DEFINES//' | tr -s ' \n' ' ' | sed 's/ \([A-Z]\)/ -D\1/g')
if [ "$1" = small ]; then DEF="$DEF -DGMHB_NO_COLOR -DHB_NO_COLOR -DHB_NO_PAINT -DHB_NO_AAT -DHB_NO_CFF -DHB_NO_VAR_COMPOSITES -DHB_NO_VAR_HVF -DHB_NO_BEYOND_64K -DHB_NO_CUBIC_GLYF -DHB_NO_VERTICAL"; else DEF="$DEF -DHAVE_RASTER -DHB_HAS_RASTER"; fi
INC="$DEF -I$T -I$T/harfbuzz -I$T/sheenbidi/Headers -I$T/sheenbidi/Source -I$T/unibreak -I$S -I$S/src -I$S/src/native -I$S/src/core -I$S/src/include -I$S/code_gen"
F="-Os -DNDEBUG -fno-exceptions -ffp-contract=off -fvisibility=hidden -ffunction-sections -fdata-sections"
em++ -std=c++17 $F -w -fno-rtti -fno-threadsafe-statics $INC -c $T/gmhb_harfbuzz.cc -o harfbuzz.o &
emcc -std=gnu11 $F -w $INC -DSB_CONFIG_UNITY -c $T/gmhb_bidi.c -o bidi.o
emcc -std=gnu11 $F -w $INC -c $T/gmhb_png.c -o png.o
for f in unibreakbase unibreakdef linebreak linebreakdata linebreakdef eastasianwidthdef emojidef graphemebreak wordbreak; do emcc -std=gnu11 $F -w $INC -c $T/unibreak/$f.c -o ub_$f.o; done
wait
export INC F
printf '%s\n' $S/src/core/*.cpp $S/src/native/*.cpp $S/code_gen/native/*.cpp $S/code_gen/core/*.cpp \
  | xargs -P 4 -I{} sh -c 'em++ -std=c++17 $F -fno-rtti -Wall -Wextra $INC -c $1 -o $(basename $1).o' _ {}
EXPORTS=$(grep -o '__EXT_NATIVE__[A-Za-z0-9_]*' $S/code_gen/native/GMHarfBuzzInternal_exports.h | sort -u | sed 's/^/,_/' | tr -d '\n')
em++ $F *.o -o GMHarfBuzz.wasm -sSTANDALONE_WASM --no-entry -sALLOW_MEMORY_GROWTH=1 -sINITIAL_MEMORY=16MB -sSTACK_SIZE=1MB \
  -sEXPORTED_FUNCTIONS=_malloc,_free$EXPORTS -sERROR_ON_UNDEFINED_SYMBOLS=0 -sFILESYSTEM=0 -Wl,--gc-sections
node -e "console.log('needs:', WebAssembly.Module.imports(new WebAssembly.Module(fs.readFileSync('GMHarfBuzz.wasm'))).map(i => i.name).join(' '))"
ls -la GMHarfBuzz.wasm; gzip -9 -c GMHarfBuzz.wasm | wc -c
R
mkdir -p _work/web
scp -q macmini:/tmp/gmharfbuzz_wasm/GMHarfBuzz.wasm _work/web/
if [ "$SMALL" = small ]; then
  mkdir -p extras
  python tools/web/make_web.py _work/web/GMHarfBuzz.wasm extras/GMHarfBuzz_small.js
else
  python tools/web/make_web.py _work/web/GMHarfBuzz.wasm
  python tools/web/make_web.py --yy
fi
