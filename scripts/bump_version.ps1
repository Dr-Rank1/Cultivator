#Requires -Version 5.1
# Usage: scripts/bump_version major|minor|patch
param([Parameter(Mandatory = $true)][ValidateSet("major", "minor", "patch")][string]$Part)
. "$PSScriptRoot\env.ps1"
$ErrorActionPreference = "Stop"

$projectPath = Join-Path $RepoRoot "project.godot"
$presetsPath = Join-Path $RepoRoot "export_presets.cfg"
$project = [IO.File]::ReadAllText($projectPath)
$presets = [IO.File]::ReadAllText($presetsPath)

$pattern = '(?m)^config/version="(\d+)\.(\d+)\.(\d+)"'
$match = [regex]::Match($project, $pattern)
if (-not $match.Success) { throw "config/version missing from project.godot" }
$major = [int]$match.Groups[1].Value
$minor = [int]$match.Groups[2].Value
$patch = [int]$match.Groups[3].Value
switch ($Part) {
    "major" { $major++; $minor = 0; $patch = 0 }
    "minor" { $minor++; $patch = 0 }
    "patch" { $patch++ }
}
$version = "$major.$minor.$patch"

$codes = [regex]::Matches($presets, '(?m)^version/code=(\d+)') | ForEach-Object { [int]$_.Groups[1].Value }
if (-not $codes) { throw "version/code missing from export_presets.cfg" }
$code = ($codes | Measure-Object -Maximum).Maximum + 1

$project = [regex]::Replace($project, $pattern, "config/version=`"$version`"")
$presets = [regex]::Replace($presets, '(?m)^version/code=\d+', "version/code=$code")
$presets = [regex]::Replace($presets, '(?m)^version/name="[^"]*"', "version/name=`"$version`"")
$utf8 = New-Object System.Text.UTF8Encoding($false)
[IO.File]::WriteAllText($projectPath, $project, $utf8)
[IO.File]::WriteAllText($presetsPath, $presets, $utf8)
Write-Host "Version $version (code $code)"
