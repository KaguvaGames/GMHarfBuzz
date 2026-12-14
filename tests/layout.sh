#!/bin/bash
# Layouts, carets, emoji, random texts: bash tests/layout.sh <fonts of docs/DOWNLOADS.md> <.hbwords files>
cd "$(dirname "$0")"; . ./lib.sh
c++ $F layout_test.cpp $O/l/*.o $O/s/*.o -o $O/layout && $O/layout "$1" "$2"
