#Requires -Version 5.1
# Installs the release AAB on a connected device through bundletool, keeping app data.
param([string]$Aab = "", [string]$Serial = "")
. "$PSScriptRoot\env.ps1"
$ErrorActionPreference = "Stop"

if (-not $Aab) { $Aab = $ReleaseAab }
if (-not (Test-Path $Aab)) { throw "AAB missing: $Aab. Run scripts/build_release first." }
$jar = Get-Bundletool
Import-ReleaseSigning
$java = Join-Path $JavaHome "bin\java.exe"

$device = @()
$adbArgs = @()
if ($Serial) { $device = @("--device-id=$Serial"); $adbArgs = @("-s", $Serial) }

$apks = Join-Path $RepoRoot "build\ninefold-release.apks"
New-Item -ItemType Directory -Force -Path (Split-Path -Parent $apks) | Out-Null
$passFile = Join-Path (Split-Path -Parent $UploadSecret) "bundletool-$PID.tmp"
try {
    [IO.File]::WriteAllText($passFile, "")
    $me = [Security.Principal.WindowsIdentity]::GetCurrent().Name
    & icacls.exe $passFile /inheritance:r /grant:r "${me}:(F)" | Out-Null
    [IO.File]::WriteAllText($passFile, $env:GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD)
    $ErrorActionPreference = "Continue"
    & $java -jar $jar build-apks "--bundle=$Aab" "--output=$apks" --overwrite --connected-device "--adb=$Adb" @device `
        "--ks=$env:GODOT_ANDROID_KEYSTORE_RELEASE_PATH" "--ks-key-alias=$env:GODOT_ANDROID_KEYSTORE_RELEASE_USER" `
        "--ks-pass=file:$passFile" "--key-pass=file:$passFile"
    if ($LASTEXITCODE -ne 0) { throw "bundletool build-apks failed" }
} finally {
    Remove-Item $passFile -Force -ErrorAction SilentlyContinue
}
& $java -jar $jar install-apks "--apks=$apks" "--adb=$Adb" @device
if ($LASTEXITCODE -ne 0) { throw "bundletool install-apks failed" }
& $Adb @adbArgs shell am start -a android.intent.action.MAIN -c android.intent.category.LAUNCHER $ReleasePackageId
exit $LASTEXITCODE
