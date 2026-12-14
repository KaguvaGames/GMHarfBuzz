#!/bin/bash
# The C++ tests that need no GameMaker, with the sanitizers (macOS or Linux): bash tests/run.sh
set -e
cd "$(dirname "$0")"; S=../source/GMHarfBuzz_gml/extensions/GMHarfBuzz/source/src/core; O=$(mktemp -d)
c++ -std=c++17 -O2 -g -Wall -Wextra -Wconversion -ffp-contract=off -fsanitize=address,undefined -I$S core_test.cpp $S/hb_sdf.cpp $S/hb_atlas.cpp -o $O/t
$O/t; rm -rf $O
