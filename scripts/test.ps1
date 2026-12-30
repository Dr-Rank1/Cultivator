#Requires -Version 5.1
. "$PSScriptRoot\env.ps1"
$ErrorActionPreference = "Continue"

if (-not (Test-Path $GodotExe)) {
    Write-Host "Godot missing: $GodotExe"
    exit 1
}

$started = Get-Date
$cache = Join-Path $RepoRoot ".godot\global_script_class_cache.cfg"
$needImport = -not (Test-Path $cache)
if (-not $needImport) {
    $stamp = (Get-Item $cache).LastWriteTimeUtc
    $watch = @(
        (Join-Path $RepoRoot "sim"),
        (Join-Path $RepoRoot "ui"),
        (Join-Path $RepoRoot "autoload"),
        (Join-Path $RepoRoot "tests"),
        (Join-Path $RepoRoot "tools"),
        (Join-Path $RepoRoot "debug"),
        (Join-Path $RepoRoot "addons"),
        (Join-Path $RepoRoot "Main.gd"),
        (Join-Path $RepoRoot "project.godot")
    )
    foreach ($path in $watch) {
        if (-not (Test-Path $path)) { continue }
        $newer = Get-ChildItem $path -Recurse -File -ErrorAction SilentlyContinue |
            Where-Object { $_.LastWriteTimeUtc -gt $stamp } |
            Select-Object -First 1
        if ($newer) {
            $needImport = $true
            break
        }
    }
}
if ($needImport) {
    & $GodotExe --headless --path $RepoRoot --import --quit
    $importCode = $LASTEXITCODE
    if ($importCode -ne 0) {
        Write-Host "Godot import failed with exit $importCode"
        exit $importCode
    }
}

& $GodotExe --headless --path $RepoRoot -s addons/gut/gut_cmdln.gd -gdir=res://tests -gexit
$code = $LASTEXITCODE
$elapsed = ((Get-Date) - $started).TotalSeconds
Write-Host ("scripts/test finished in {0:N1}s with exit {1}" -f $elapsed, $code)
if ($elapsed -gt 20) {
    Write-Host "scripts/test exceeded the 20 s budget"
    if ($code -eq 0) { exit 1 }
}

# Walking every live screen compiles the whole UI, so it runs after the timed suite.
Write-Host "scripts/test: walking every screen"
& $GodotExe --headless --path $RepoRoot -s addons/gut/gut_cmdln.gd -gdir=res://tests/walk -gexit
if ($LASTEXITCODE -ne 0) { $code = $LASTEXITCODE }
Write-Host "scripts/test walk finished with exit $LASTEXITCODE"
exit $code
