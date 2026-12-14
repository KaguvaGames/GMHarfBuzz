# Kills the demo while it writes (GMHARFBUZZ_KILL=write), then looks at what is left (GMHARFBUZZ_KILL=check), several times. The database stays between the
# rounds. Must run in the desktop session: hb_task.ps1 -Script hb_kill.ps1, after hb_run.ps1 has built the game.
param([string]$Root, [string]$Work = 'C:\gmx\gmharfbuzz\work', [int]$Rounds = 10)
$bin = "$Work\bin"; $save = Join-Path $env:LOCALAPPDATA 'GMHarfBuzz'
$rt = (Get-ChildItem 'C:\ProgramData\GameMakerStudio2\Cache\runtimes' -Directory -Filter 'runtime-*' | Sort-Object { [version]($_.Name -replace 'runtime-', '') } -Descending | Select-Object -First 1).FullName
$runner = "$rt\windows\x64\Runner.exe"
$a = "-game `"$bin\data.win`" -debugoutput `"$Work\out\kill.log`""
Remove-Item Env:GMHARFBUZZ_AUTOTEST -ErrorAction SilentlyContinue
Get-ChildItem $save -Filter 'gmharfbuzz_autotest_kill*' -ErrorAction SilentlyContinue | Remove-Item -Force -Confirm:$false
$bad = 0
for ($i = 1; $i -le $Rounds; $i++) {
    $env:GMHARFBUZZ_KILL = 'write'
    $p = Start-Process -FilePath $runner -ArgumentList $a -WorkingDirectory $bin -PassThru
    Start-Sleep -Milliseconds (3000 + (Get-Random -Maximum 3000))
    $p.Kill(); $p.WaitForExit()
    $left = (Get-ChildItem $save -Filter 'gmharfbuzz_autotest_kill.db*' | ForEach-Object { "$($_.Name) $($_.Length)" }) -join ', '
    $env:GMHARFBUZZ_KILL = 'check'
    Remove-Item "$save\gmharfbuzz_autotest_kill_log.txt" -ErrorAction SilentlyContinue
    $p = Start-Process -FilePath $runner -ArgumentList $a -WorkingDirectory $bin -PassThru
    if (-not $p.WaitForExit(60000)) { $p.Kill() }
    $r = Get-Content "$save\gmharfbuzz_autotest_kill_log.txt" -ErrorAction SilentlyContinue
    if ("$r" -notmatch 'RESULT=PASS') { $bad++ }
    "round ${i}: left [$left]  $r"
}
Get-ChildItem $save -Filter 'gmharfbuzz_autotest_kill*' -ErrorAction SilentlyContinue | Remove-Item -Force -Confirm:$false
if ($bad) { "KILL FAIL ($bad)" } else { 'KILL PASS' }
