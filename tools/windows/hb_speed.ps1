# tests/speed_test.cpp with Visual C++, against the libraries hb_build.ps1 made. Needs the fonts of docs/DOWNLOADS.md in -Fonts
param([string]$Root = (Resolve-Path "$PSScriptRoot\..\..").Path, [string]$Work = 'C:\gmx\gmharfbuzz\work', [string]$Fonts = 'C:\gmx\gmharfbuzz\fonts')
$S = "$Root\source\GMHarfBuzz_gml\extensions\GMHarfBuzz\source"
$tp = "$S\out\build\win-x64-release\third_party"
$vc = Get-ChildItem 'C:\Program Files*\Microsoft Visual Studio\2022\*\VC\Auxiliary\Build\vcvars64.bat' | Select-Object -First 1
$d = (Select-String -Path "$S\third_party\CMakeLists.txt" -Pattern 'HB_NO_[A-Z0-9_]+|HB_DISABLE_DEPRECATED' -AllMatches).Matches.Value | Where-Object { $_ -ne 'HB_NO_COLOR' } | Select-Object -Unique | ForEach-Object { "/D$_" }
New-Item -ItemType Directory -Force "$Work\speed" | Out-Null
Set-Content -Encoding ascii "$Work\speed\go.cmd" "@call `"$($vc.FullName)`" >nul`r`n@cd /d $Work\speed`r`n@cl /nologo /utf-8 /O2 /DNDEBUG /MD /EHsc /std:c++17 /W0 $d /DHAVE_RASTER /DHB_HAS_RASTER /I$S\src\core /I$S\third_party /I$S\third_party\harfbuzz /I$S\third_party\sheenbidi\Headers /I$S\third_party\unibreak $Root\tests\speed_test.cpp $S\src\core\*.cpp /Fe:speed.exe /link $tp\tp_harfbuzz.dir\Release\tp_harfbuzz.lib $tp\tp_text.dir\Release\tp_text.lib`r`n@speed.exe $Fonts"
& cmd /c "$Work\speed\go.cmd"
