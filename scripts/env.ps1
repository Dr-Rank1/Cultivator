# Shared toolchain paths for Ninefold Ascension. Dot-source from other scripts.
$ErrorActionPreference = "Continue"

$script:RepoRoot = Split-Path -Parent $PSScriptRoot
$script:GodotExe = "C:\Users\Ian\tools\godot\4.7.2\Godot_v4.7.2-stable_win64_console.exe"
$script:JavaHome = "C:\Program Files\Eclipse Adoptium\jdk-17.0.20.101-hotspot"
$script:AndroidSdk = Join-Path $env:LOCALAPPDATA "Android\Sdk"
$script:Adb = Join-Path $script:AndroidSdk "platform-tools\adb.exe"
$script:DebugKeystore = "C:\Users\Ian\tools\godot\keystores\ninefold-debug.keystore"
$script:ExportTemplates = Join-Path $env:APPDATA "Godot\export_templates\4.7.2.stable"
$script:DebugApk = Join-Path $script:RepoRoot "build\ninefold-debug.apk"
$script:PackageId = "com.example.ninefold"

function Get-GodotPath { $script:GodotExe }
