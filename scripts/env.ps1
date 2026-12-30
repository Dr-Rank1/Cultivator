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

# Release toolchain. Environment variables win so CI and other machines can override.
$script:ReleasePreset = "Android Release"
$script:ReleaseAab = Join-Path $script:RepoRoot "build\ninefold-release.aab"
$script:ReleasePackageId = "io.github.drrank1.ninefold"
$script:UploadKeystore = "C:\Users\Ian\tools\godot\keystores\ninefold-upload.keystore"
$script:UploadSecret = "C:\Users\Ian\tools\godot\keystores\ninefold-upload.secret"
$script:UploadAlias = "ninefold-upload"
$script:BuildCache = if ($env:NINEFOLD_BUILD_CACHE) { $env:NINEFOLD_BUILD_CACHE } else { "D:\ninefold-build" }
$script:BundletoolVersion = "1.18.3"
$script:BundletoolSha256 = "a099cfa1543f55593bc2ed16a70a7c67fe54b1747bb7301f37fdfd6d91028e29"
$script:Bundletool = Join-Path $script:BuildCache "bundletool-all-$($script:BundletoolVersion).jar"
$script:BuildTools = Join-Path $script:AndroidSdk "build-tools\36.1.0"

# Loads signing settings into this process only. Values are never printed.
function Import-ReleaseSigning {
    if (-not $env:GODOT_ANDROID_KEYSTORE_RELEASE_PATH) { $env:GODOT_ANDROID_KEYSTORE_RELEASE_PATH = $script:UploadKeystore }
    if (-not $env:GODOT_ANDROID_KEYSTORE_RELEASE_USER) { $env:GODOT_ANDROID_KEYSTORE_RELEASE_USER = $script:UploadAlias }
    if (-not $env:GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD) {
        if (-not (Test-Path $script:UploadSecret)) { throw "Upload key secret missing. See docs/SIGNING.md." }
        $env:GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD = ([IO.File]::ReadAllText($script:UploadSecret)).Trim()
    }
    if (-not (Test-Path $env:GODOT_ANDROID_KEYSTORE_RELEASE_PATH)) { throw "Upload keystore missing. See docs/SIGNING.md." }
}

function Get-Bundletool {
    if (-not (Test-Path $script:Bundletool)) {
        New-Item -ItemType Directory -Force -Path $script:BuildCache | Out-Null
        $url = "https://github.com/google/bundletool/releases/download/$($script:BundletoolVersion)/bundletool-all-$($script:BundletoolVersion).jar"
        & curl.exe -fsSL -o $script:Bundletool $url
        if ($LASTEXITCODE -ne 0) { throw "bundletool download failed" }
    }
    $hash = (Get-FileHash $script:Bundletool -Algorithm SHA256).Hash.ToLower()
    if ($hash -ne $script:BundletoolSha256) { throw "bundletool checksum mismatch: $hash" }
    return $script:Bundletool
}
