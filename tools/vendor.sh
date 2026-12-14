#!/bin/bash
# Copies the parts of the libraries that we compile into third_party, unmodified. On the Mac or Linux:
#     bash tools/vendor.sh <harfbuzz folder> <SheenBidi folder> <libunibreak folder> <stb_image.h>
# The archives and their checksums are in docs/DOWNLOADS.md
set -e
cd "$(dirname "$0")/.."
T=source/GMHarfBuzz_gml/extensions/GMHarfBuzz/source/third_party
rm -rf $T/harfbuzz $T/sheenbidi $T/unibreak $T/stb; mkdir -p $T/harfbuzz $T/sheenbidi $T/unibreak $T/stb
(cd "$1/src" && find . \( -name '*.cc' -o -name '*.hh' -o -name '*.h' \) \
  | grep -vE '^\./(test|main|sample|gen-|fuzz|ms-use|wasm)|subset[^/]*\.cc$|hb-(gpu|vector-|vector\.h$|vector\.cc|cairo|coretext|directwrite|gdi|uniscribe|glib|gobject|graphite2|icu|ft|wasm|kbts|harfrust|fontations|features)|harfbuzz-(world|subset)|/rust/|OT/.*/test' > /tmp/hb_files; tar cf - -T /tmp/hb_files) | tar xf - -C $T/harfbuzz
cp "$1/COPYING" $T/harfbuzz/
cp -R "$2/Headers" "$2/Source" "$2/LICENSE" "$2/NOTICE" $T/sheenbidi/
for f in "$3"/src/*.[ch] "$3/LICENCE"; do case $f in *test*) ;; *) cp "$f" $T/unibreak/;; esac; done
cp "$4" $T/stb/
du -sh $T/*
