# Capture a filtered Android log for Ninefold Ascension. No personal data is added.
$ErrorActionPreference = "Stop"
$adb = Get-Command adb -ErrorAction SilentlyContinue
if ($null -eq $adb) {
    Write-Error "adb is not on PATH"
    exit 1
}
$devices = & adb devices | Select-String "device$"
if (-not $devices) {
    Write-Error "no Android device connected"
    exit 2
}
$outDir = Join-Path $PSScriptRoot "..\build"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null
$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$dest = Join-Path $outDir "logcat-$stamp.txt"
& adb logcat -d -v time *:S godot:V Godot:V DEBUG:V AndroidRuntime:E |
    Out-File -Encoding utf8 $dest
Write-Output $dest
