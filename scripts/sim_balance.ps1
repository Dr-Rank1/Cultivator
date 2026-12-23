#Requires -Version 5.1
. "$PSScriptRoot\env.ps1"
$ErrorActionPreference = "Stop"

if (-not (Test-Path $GodotExe)) { throw "Godot not found: $GodotExe" }

$godotArgs = @("--headless", "--path", $RepoRoot, "-s", "res://tools/sim_balance.gd", "--") + $args
& $GodotExe @godotArgs
exit $LASTEXITCODE
