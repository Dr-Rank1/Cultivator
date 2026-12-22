#Requires -Version 5.1
. "$PSScriptRoot\env.ps1"
$ErrorActionPreference = "Stop"

if (-not (Test-Path $GodotExe)) { throw "Godot not found: $GodotExe" }
New-Item -ItemType Directory -Force -Path (Join-Path $RepoRoot "build") | Out-Null

Push-Location $RepoRoot
try {
    & $GodotExe --headless --path $RepoRoot --import --quit
    if ($LASTEXITCODE -ne 0) { throw "Godot import failed with exit $LASTEXITCODE" }
    & $GodotExe --headless --path $RepoRoot --export-debug "Android" $DebugApk
    if ($LASTEXITCODE -ne 0) { throw "Godot export failed with exit $LASTEXITCODE" }
} finally {
    Pop-Location
}

if (-not (Test-Path $DebugApk)) { throw "APK was not created: $DebugApk" }
Write-Host "Built $DebugApk"
