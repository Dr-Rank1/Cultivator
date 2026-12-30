#Requires -Version 5.1
# Builds a signed AAB with the "Android Release" preset and verifies it.
. "$PSScriptRoot\env.ps1"
$ErrorActionPreference = "Stop"

$required = @{
    "Godot" = $GodotExe
    "JDK" = (Join-Path $JavaHome "bin\java.exe")
    "Android SDK" = $AndroidSdk
    "Android build template" = (Join-Path $ExportTemplates "android_source.zip")
}
foreach ($name in $required.Keys) {
    if (-not (Test-Path $required[$name])) { throw "$name not found: $($required[$name])" }
}
[void](Get-Bundletool)
Import-ReleaseSigning

$env:JAVA_HOME = $JavaHome
if (-not $env:GRADLE_USER_HOME) { $env:GRADLE_USER_HOME = Join-Path $BuildCache "gradle" }
New-Item -ItemType Directory -Force -Path $env:GRADLE_USER_HOME | Out-Null
# A lingering Gradle daemon keeps the output pipe open after the export ends.
$env:GRADLE_OPTS = "$env:GRADLE_OPTS -Dorg.gradle.daemon=false".Trim()
$buildDir = Join-Path $RepoRoot "build"
New-Item -ItemType Directory -Force -Path $buildDir | Out-Null
if (Test-Path $ReleaseAab) { Remove-Item $ReleaseAab -Force }

$exportArgs = @("--headless", "--path", $RepoRoot)
if (-not (Test-Path (Join-Path $RepoRoot "android\build\build.gradle"))) {
    $exportArgs += "--install-android-build-template"
}
$exportArgs += @("--export-release", $ReleasePreset, $ReleaseAab)

$log = Join-Path $buildDir "release.log"
$ErrorActionPreference = "Continue"
Push-Location $RepoRoot
try {
    & $GodotExe --headless --path $RepoRoot --import --quit *> $null
    if ($LASTEXITCODE -ne 0) { throw "Godot import failed with exit $LASTEXITCODE" }
    Write-Host "Exporting $ReleasePreset (log: $log)"
    $secret = $env:GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD
    $writer = New-Object IO.StreamWriter($log, $false, (New-Object Text.UTF8Encoding($false)))
    $writer.AutoFlush = $true
    try {
        & $GodotExe @exportArgs 2>&1 | ForEach-Object { $writer.WriteLine("$_".Replace($secret, "***")) }
        $code = $LASTEXITCODE
    } finally {
        $writer.Dispose()
    }
} finally {
    Pop-Location
}
$ErrorActionPreference = "Stop"

if ($code -ne 0 -or -not (Test-Path $ReleaseAab)) {
    Get-Content $log -Tail 40 | Write-Host
    throw "Release export failed with exit $code"
}
Write-Host "Built $ReleaseAab"
& python (Join-Path $RepoRoot "tools\verify_release.py") $ReleaseAab `
    --java-home $JavaHome --build-tools $BuildTools --bundletool $Bundletool `
    --out (Join-Path $RepoRoot "docs\RELEASE_EVIDENCE.md")
if ($LASTEXITCODE -ne 0) { throw "Release verification failed" }
