#!/bin/bash
# Copies what extgen generated on the Mac (and the Mac/iOS binaries) back into this repo.
# Run it after every extgen run, before the next sync_to_mac.sh / sync_to_windowspc.sh: those send this repo's
# GMHarfBuzz.yy, which must be the one extgen patched.
set -e
cd "$(dirname "$0")/../../.."
E=GMHarfBuzz/source/GMHarfBuzz_gml/extensions/GMHarfBuzz
ssh macmini "cd ~/Github && tar cf - GMHarfBuzz/docs GMHarfBuzz/source/GMHarfBuzz_gml/scripts/GMHarfBuzz_API GMHarfBuzz/source/GMHarfBuzz_gml/scripts/ExtensionCore_api \
  $E/GMHarfBuzz.yy $E/injections $E/AndroidSource/Java $E/source/code_gen $E/source/cmake $E/source/CMakeLists.txt \
  $E/source/CMakePresets.json $E/source/extgen.schema.json $E/source/src/native/GMHarfBuzz_native.h \
  \$(ls -d $E/libGMHarfBuzz.dylib $E/iOSSourceFromMac 2>/dev/null)" | tar xf -
