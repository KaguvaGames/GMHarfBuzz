#!/bin/bash
# HarfBuzz's own shaping tests through our shape(): bash tests/shape.sh <unpacked HarfBuzz sources>
cd "$(dirname "$0")"; . ./lib.sh
c++ $F shape_test.cpp $O/l/*.o $O/s/*.o -o $O/shape && $O/shape "$1"/test/shape/data
