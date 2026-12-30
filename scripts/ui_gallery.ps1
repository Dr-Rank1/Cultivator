#Requires -Version 5.1
# Captures the UI gallery at three sizes into build/ui_gallery/. Use -Open to browse it.
param([switch]$Open)
. "$PSScriptRoot\env.ps1"
$ErrorActionPreference = "Continue"
$scene = "res://ui/gallery/UIGallery.tscn"
if ($Open) {
    & $GodotExe --path $RepoRoot $scene
    exit $LASTEXITCODE
}
$out = Join-Path $RepoRoot "build\ui_gallery"
& $GodotExe --path $RepoRoot -s res://tools/capture_gallery.gd -- $scene $out
exit $LASTEXITCODE
