#Requires -Version 5.1
. "$PSScriptRoot\env.ps1"
$ErrorActionPreference = "Continue"

if (-not (Test-Path $GodotExe)) {
    Write-Host "Godot missing: $GodotExe"
    exit 1
}

$started = Get-Date
& $GodotExe --headless --path $RepoRoot --import --quit
$importCode = $LASTEXITCODE
if ($importCode -ne 0) {
    Write-Host "Godot import failed with exit $importCode"
    exit $importCode
}

& $GodotExe --headless --path $RepoRoot -s addons/gut/gut_cmdln.gd -gdir=res://tests -gexit
$code = $LASTEXITCODE
$elapsed = ((Get-Date) - $started).TotalSeconds
Write-Host ("scripts/test finished in {0:N1}s with exit {1}" -f $elapsed, $code)
if ($elapsed -gt 20) {
    Write-Host "scripts/test exceeded the 20 s budget"
    if ($code -eq 0) { exit 1 }
}
exit $code
