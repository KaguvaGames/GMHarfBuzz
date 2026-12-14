#!/bin/bash
# Times without sanitizers: bash tests/speed.sh <fonts of docs/DOWNLOADS.md>
cd "$(dirname "$0")"; export TMPDIR="${TMPDIR:-/tmp}/gmhb_speed"; mkdir -p "$TMPDIR"; Z="-g -O2 -DNDEBUG -ffp-contract=off"; . ./lib.sh
c++ $F speed_test.cpp $O/l/*.o $O/s/*.o -o $O/speed && $O/speed "$1"
