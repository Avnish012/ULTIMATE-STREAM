$ErrorActionPreference = "Stop"

# Creates the permanent Android signing key outside the Git repository.
$targetDir = Join-Path $env:USERPROFILE "Documents\UltimateStreamSigning"
New-Item -ItemType Directory -Force -Path $targetDir | Out-Null
$keystorePath = Join-Path $targetDir "ultimate-stream-release.jks"
$base64Path = Join-Path $targetDir "ANDROID_KEYSTORE_BASE64.txt"

if (Test-Path $keystorePath) {
    throw "A keystore already exists at $keystorePath. This script will not overwrite it."
}

$keytool = Get-Command keytool -ErrorAction SilentlyContinue
if (-not $keytool) {
    throw "keytool is unavailable. Install Android Studio / a JDK and run this script again."
}

Write-Host ""
Write-Host "Creation de la cle permanente Ultimate Stream"
Write-Host "Conservez le fichier JKS et son mot de passe en lieu sur."
Write-Host "Ne placez jamais ces fichiers dans GitHub ou dans le code."
Write-Host ""

& $keytool.Source -genkeypair -v -keystore $keystorePath -alias ultimate-stream-release -keyalg RSA -keysize 4096 -validity 10000
if ($LASTEXITCODE -ne 0) {
    Remove-Item $keystorePath -Force -ErrorAction SilentlyContinue
    throw "La creation de la cle a echoue."
}

[Convert]::ToBase64String([IO.File]::ReadAllBytes($keystorePath)) | Set-Content -Path $base64Path -NoNewline -Encoding ASCII

Write-Host ""
Write-Host "Cle creee : $keystorePath"
Write-Host "Valeur encodee pour GitHub Secrets : $base64Path"
Write-Host ""
Write-Host "Ajoutez ensuite ces secrets dans GitHub > Settings > Secrets and variables > Actions :"
Write-Host "ANDROID_KEYSTORE_BASE64 : contenu du fichier ANDROID_KEYSTORE_BASE64.txt"
Write-Host "ANDROID_KEYSTORE_PASSWORD : mot de passe du keystore"
Write-Host "ANDROID_KEY_ALIAS : ultimate-stream-release"
Write-Host "ANDROID_KEY_PASSWORD : mot de passe de la cle (celui saisi dans keytool)"
Write-Host ""
Write-Host "Faites une deuxieme copie securisee du fichier JKS. Sans lui, les mises a jour Android futures seront impossibles."
