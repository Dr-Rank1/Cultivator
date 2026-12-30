#Requires -Version 5.1
. "$PSScriptRoot\env.ps1"
$ErrorActionPreference = "Continue"

$scriptsDir = "C:\Users\Ian\AppData\Local\Packages\PythonSoftwareFoundation.Python.3.13_qbz5n2kfra8p0\LocalCache\local-packages\Python313\Scripts"
$gdformat = Join-Path $scriptsDir "gdformat.exe"
$gdlint = Join-Path $scriptsDir "gdlint.exe"
if (-not (Test-Path $gdformat)) { $gdformat = "gdformat" }
if (-not (Test-Path $gdlint)) { $gdlint = "gdlint" }

$targets = @(
    (Join-Path $RepoRoot "sim"),
    (Join-Path $RepoRoot "ui"),
    (Join-Path $RepoRoot "autoload"),
    (Join-Path $RepoRoot "tests"),
    (Join-Path $RepoRoot "tools"),
    (Join-Path $RepoRoot "debug"),
    (Join-Path $RepoRoot "Main.gd")
)

$failed = 0
Write-Host "gdformat --check"
& $gdformat --check --line-length 100 @targets
if ($LASTEXITCODE -ne 0) { $failed++ }

Write-Host "gdlint"
& $gdlint @targets
if ($LASTEXITCODE -ne 0) { $failed++ }

Write-Host "godot headless import"
& $GodotExe --headless --path $RepoRoot --import --quit
if ($LASTEXITCODE -ne 0) { $failed++ }

if ($failed -gt 0) {
    Write-Host "scripts/lint failed"
    exit 1
}
Write-Host "scripts/lint clean"
exit 0
