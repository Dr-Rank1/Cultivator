#Requires -Version 5.1
# Captures every screen into build/ui_review/round_N/ using a scratch save.
param([int]$Round = 1, [string]$Sizes = "s,m,l", [string]$Only = "all")
. "$PSScriptRoot\env.ps1"
$ErrorActionPreference = "Continue"
$out = Join-Path $RepoRoot "build\ui_review\round_$Round"
$scratch = Join-Path $RepoRoot "build\ui_review\appdata"
New-Item -ItemType Directory -Force $out, $scratch | Out-Null
$saved = $env:APPDATA
$env:APPDATA = $scratch
& $GodotExe --path $RepoRoot -s res://tools/capture_ui.gd -- $out $Sizes $Only
$code = $LASTEXITCODE
$env:APPDATA = $saved
exit $code
