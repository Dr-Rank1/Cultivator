#Requires -Version 5.1
. "$PSScriptRoot\env.ps1"
$ErrorActionPreference = "Stop"

if (-not (Test-Path $Adb)) { throw "adb not found: $Adb" }
if (-not (Test-Path $DebugApk)) { throw "APK missing. Run scripts/build_debug.ps1 first." }

$devices = & $Adb devices | Select-Object -Skip 1 | Where-Object { $_ -match "device$" }
if (-not $devices) {
    Write-Host "No device attached. Enable USB debugging:"
    Write-Host "1. On the phone, open Settings > About phone and tap Build number 7 times."
    Write-Host "2. Open Settings > System > Developer options and turn on USB debugging."
    Write-Host "3. Connect the phone with a data USB cable."
    Write-Host "4. Unlock the phone and accept the 'Allow USB debugging?' prompt."
    Write-Host "5. Run adb devices and confirm the phone shows as 'device', then rerun this script."
    exit 1
}

& $Adb install -r $DebugApk
if ($LASTEXITCODE -ne 0) { throw "adb install failed" }
& $Adb shell monkey -p $PackageId -c android.intent.category.LAUNCHER 1
if ($LASTEXITCODE -ne 0) { throw "failed to launch $PackageId" }
Write-Host "Installed and launched $PackageId"
