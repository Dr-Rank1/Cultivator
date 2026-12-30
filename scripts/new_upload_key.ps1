#Requires -Version 5.1
# One-time creation of the Play upload key. Refuses to overwrite an existing key.
. "$PSScriptRoot\env.ps1"
$ErrorActionPreference = "Stop"

if ((Test-Path $UploadKeystore) -or (Test-Path $UploadSecret)) {
    throw "An upload key or secret already exists. Not overwriting. See docs/SIGNING.md."
}
New-Item -ItemType Directory -Force -Path (Split-Path -Parent $UploadKeystore) | Out-Null

function Lock-ToCurrentUser([string]$Path) {
    $me = [Security.Principal.WindowsIdentity]::GetCurrent().Name
    & icacls.exe $Path /inheritance:r /grant:r "${me}:(F)" | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "Could not restrict access to $Path" }
}

$alphabet = "ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789".ToCharArray()
$rng = [Security.Cryptography.RandomNumberGenerator]::Create()
$chars = New-Object System.Text.StringBuilder
$byte = New-Object byte[] 1
$limit = 256 - (256 % $alphabet.Length)
while ($chars.Length -lt 32) {
    $rng.GetBytes($byte)
    if ($byte[0] -lt $limit) { [void]$chars.Append($alphabet[$byte[0] % $alphabet.Length]) }
}

[IO.File]::WriteAllText($UploadSecret, "")
Lock-ToCurrentUser $UploadSecret
[IO.File]::WriteAllText($UploadSecret, $chars.ToString())

$env:NINEFOLD_NEW_KEY = $chars.ToString()
try {
    $ErrorActionPreference = "Continue"
    & (Join-Path $JavaHome "bin\keytool.exe") -genkeypair -keystore $UploadKeystore -storetype PKCS12 `
        -alias $UploadAlias -keyalg RSA -keysize 4096 -validity 10000 `
        -storepass:env NINEFOLD_NEW_KEY -keypass:env NINEFOLD_NEW_KEY `
        -dname "CN=Ninefold Ascension Upload" 2>&1 | Out-Null
    if ($LASTEXITCODE -ne 0 -or -not (Test-Path $UploadKeystore)) {
        Remove-Item $UploadSecret -Force
        throw "keytool failed to create the upload key"
    }
} finally {
    Remove-Item Env:NINEFOLD_NEW_KEY -ErrorAction SilentlyContinue
}
$ErrorActionPreference = "Stop"
Lock-ToCurrentUser $UploadKeystore
Write-Host "Created $UploadKeystore (alias $UploadAlias). Back it up now: docs/SIGNING.md"
