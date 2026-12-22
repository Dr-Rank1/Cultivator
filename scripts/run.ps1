#Requires -Version 5.1
. "$PSScriptRoot\env.ps1"
$ErrorActionPreference = "Continue"

if (-not (Test-Path $GodotExe)) {
    Write-Host "Godot missing: $GodotExe"
    exit 1
}

& $GodotExe --path $RepoRoot
exit $LASTEXITCODE
