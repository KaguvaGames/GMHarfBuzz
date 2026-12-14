#!/bin/bash
# Unicode's own tests through our breaks and directions: bash tests/unicode.sh <SheenBidi sources> <libunibreak sources>
cd "$(dirname "$0")"; . ./lib.sh
c++ $F unicode_test.cpp $O/l/*.o $O/s/*.o -o $O/uni && $O/uni "$1/Tools/Unicode/BidiCharacterTest.txt" "$2"/src/{Grapheme,Word,Line}BreakTest.txt
