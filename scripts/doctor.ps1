#Requires -Version 5.1
. "$PSScriptRoot\env.ps1"
$ErrorActionPreference = "Continue"

$failed = 0

function Write-Check {
    param(
        [string]$Name,
        [bool]$Ok,
        [string]$Detail
    )
    if ($Ok) {
        Write-Host ("GREEN  {0}: {1}" -f $Name, $Detail) -ForegroundColor Green
    } else {
        Write-Host ("RED    {0}: {1}" -f $Name, $Detail) -ForegroundColor Red
        $script:failed++
    }
}

function Invoke-NativeText {
    param(
        [string]$FilePath,
        [string[]]$ArgumentList
    )
    $cmd = Get-Command $FilePath -ErrorAction SilentlyContinue
    if (-not $cmd) { return $null }
    $prev = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    $output = & $cmd.Source @ArgumentList 2>&1 | ForEach-Object {
        if ($_ -is [System.Management.Automation.ErrorRecord]) { $_.ToString() } else { "$_" }
    }
    $ErrorActionPreference = $prev
    return (($output | Out-String).Trim())
}

Write-Host "Ninefold Ascension doctor"
Write-Host "Repo: $RepoRoot"
Write-Host ""

$git = Invoke-NativeText "git" @("--version")
Write-Check "git" ([bool]$git) ($(if ($git) { $git } else { "not found" }))

$node = Invoke-NativeText "node" @("--version")
$nodeOk = $false
if ($node -match "v(\d+)") { $nodeOk = [int]$Matches[1] -ge 20 }
Write-Check "node" $nodeOk ($(if ($node) { $node } else { "not found (need 20+)" }))

$py = Invoke-NativeText "python" @("--version")
Write-Check "python" ([bool]$py) ($(if ($py) { $py } else { "not found" }))

$java = Invoke-NativeText "java" @("-version")
$javaOk = $java -match "17\."
Write-Check "java" $javaOk ($(if ($java) { ($java -split "`n")[0].Trim() } else { "not found (need JDK 17)" }))

$godotOk = Test-Path $GodotExe
$godotVer = $null
if ($godotOk) { $godotVer = Invoke-NativeText $GodotExe @("--version") }
Write-Check "godot" ($godotOk -and $godotVer -match "4\.7\.2") ($(if ($godotVer) { "$godotVer @ $GodotExe" } else { "missing $GodotExe" }))

$adbOk = Test-Path $Adb
$adbVer = $null
if ($adbOk) { $adbVer = Invoke-NativeText $Adb @("version") }
Write-Check "adb" $adbOk ($(if ($adbVer) { (($adbVer -split "`n")[0]).Trim() + " @ $Adb" } else { "missing $Adb" }))

Write-Check "android_sdk" (Test-Path (Join-Path $AndroidSdk "platform-tools\adb.exe")) $AndroidSdk
Write-Check "java_home" (Test-Path (Join-Path $JavaHome "bin\java.exe")) $JavaHome
Write-Check "platform_android_35" (Test-Path (Join-Path $AndroidSdk "platforms\android-35")) "platforms\android-35"
Write-Check "build_tools_35.0.1" (Test-Path (Join-Path $AndroidSdk "build-tools\35.0.1")) "build-tools\35.0.1"
Write-Check "cmake_3.10.2" (Test-Path (Join-Path $AndroidSdk "cmake\3.10.2.4988404")) "cmake\3.10.2.4988404"
$ndkOk = (Test-Path (Join-Path $AndroidSdk "ndk\28.1.13356709")) -or (Test-Path (Join-Path $AndroidSdk "ndk\28.2.13676358"))
$ndkDetail = if (Test-Path (Join-Path $AndroidSdk "ndk\28.1.13356709")) { "ndk\28.1.13356709" } elseif (Test-Path (Join-Path $AndroidSdk "ndk\28.2.13676358")) { "ndk\28.2.13676358 (docs list 28.1; 28.2 already installed)" } else { "NDK missing" }
Write-Check "ndk" $ndkOk $ndkDetail
Write-Check "debug_keystore" (Test-Path $DebugKeystore) $DebugKeystore
Write-Check "export_templates" (Test-Path (Join-Path $ExportTemplates "android_debug.apk")) $ExportTemplates
Write-Check "project" (Test-Path (Join-Path $RepoRoot "project.godot")) "project.godot"

$devices = @()
if ($adbOk) {
    $deviceText = Invoke-NativeText $Adb @("devices")
    $devices = $deviceText -split "`n" | Select-Object -Skip 1 | Where-Object { $_ -match "device$" }
}
Write-Check "adb_device" ($devices.Count -gt 0) ($(if ($devices.Count -gt 0) { ($devices -join "; ") } else { "no phone or emulator attached" }))

Write-Host ""
if ($failed -gt 0) {
    Write-Host "$failed check(s) failed." -ForegroundColor Red
    exit 1
}
Write-Host "All checks passed." -ForegroundColor Green
exit 0
