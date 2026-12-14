# Compiles the libraries and the engine once for the C++ tests: . tests/lib.sh; sets $O (objects), $F (flags)
S="$(cd "$(dirname "${BASH_SOURCE[0]}")/../source/GMHarfBuzz_gml/extensions/GMHarfBuzz/source" && pwd)"; T=$S/third_party; O=${TMPDIR:-/tmp}/gmhb_tests; mkdir -p $O/l $O/s
D="-DHB_NO_MT -DHB_NO_MMAP -DHB_NO_OPEN -DHB_NO_SETLOCALE -DHB_NO_GETENV -DHB_NO_ATEXIT -DHB_NO_ERRNO -DHB_DISABLE_DEPRECATED -DHB_NO_MATH -DHB_NO_META -DHB_NO_OT_FETCH -DHB_NO_BUFFER_SERIALIZE -DHB_NO_BUFFER_VERIFY -DHB_NO_BUFFER_MESSAGE -DHB_NO_LAYOUT_COLLECT_GLYPHS -DHB_NO_SVG -DHB_NO_SUBSET_DEPEND -DHAVE_RASTER -DHB_HAS_RASTER"
Z="${Z:--g -O1 -ffp-contract=off -fsanitize=address,undefined}"
F="-std=c++17 $Z $D -I$S/src/core -isystem $T -isystem $T/harfbuzz -isystem $T/sheenbidi/Headers -isystem $T/unibreak"
if [ ! -f $O/l/done ]; then
  c++ -std=c++17 $Z $D -w -I$T/harfbuzz -c $T/gmhb_harfbuzz.cc -o $O/l/hb.o &
  cc $Z -w -DSB_CONFIG_UNITY -I$T/sheenbidi/Headers -I$T/sheenbidi/Source -c $T/gmhb_bidi.c -o $O/l/sb.o &
  cc $Z -w -c $T/gmhb_png.c -o $O/l/png.o &
  for f in unibreakbase unibreakdef linebreak linebreakdata linebreakdef eastasianwidthdef emojidef graphemebreak wordbreak; do cc $Z -w -c $T/unibreak/$f.c -o $O/l/ub_$f.o || exit 1; done
  wait; [ -f $O/l/hb.o ] && [ -f $O/l/sb.o ] && [ -f $O/l/png.o ] && touch $O/l/done
fi
BAD=0; for f in $S/src/core/*.cpp; do o=$O/s/$(basename $f .cpp).o; { [ $o -nt $f ] && [ $o -nt $S/src/core/hb_core.h ]; } || c++ $F -Wall -Wextra -Wconversion -Wno-missing-field-initializers -c $f -o $o || BAD=1; done
[ $BAD = 0 ] || exit 1
