@echo off
setlocal
title Ultimate Stream - Generateur de cle Android
chcp 65001 >nul

echo.
echo ================================================
echo   ULTIMATE STREAM - CLE DE SIGNATURE ANDROID
echo ================================================
echo.
echo Ce programme cree la cle Android permanente sur ce PC.
echo Ne partagez jamais le fichier JKS ni vos mots de passe.
echo.

set "TARGET_DIR=%USERPROFILE%\Documents\UltimateStreamSigning"
set "KEYSTORE=%TARGET_DIR%\ultimate-stream-release.jks"
set "BASE64=%TARGET_DIR%\ANDROID_KEYSTORE_BASE64.txt"
set "KEY_ALIAS=ultimate-stream-release"

rem Recherche keytool dans le PATH, JAVA_HOME et les emplacements Android Studio habituels.
set "KEYTOOL_EXE="
for /f "delims=" %%K in ('where keytool.exe 2^>nul') do if not defined KEYTOOL_EXE set "KEYTOOL_EXE=%%K"

if not defined KEYTOOL_EXE if defined JAVA_HOME if exist "%JAVA_HOME%\bin\keytool.exe" set "KEYTOOL_EXE=%JAVA_HOME%\bin\keytool.exe"
if not defined KEYTOOL_EXE if exist "%ProgramFiles%\Android\Android Studio\jbr\bin\keytool.exe" set "KEYTOOL_EXE=%ProgramFiles%\Android\Android Studio\jbr\bin\keytool.exe"
if not defined KEYTOOL_EXE if exist "%ProgramFiles(x86)%\Android\Android Studio\jbr\bin\keytool.exe" set "KEYTOOL_EXE=%ProgramFiles(x86)%\Android\Android Studio\jbr\bin\keytool.exe"
if not defined KEYTOOL_EXE if exist "%LOCALAPPDATA%\Programs\Android Studio\jbr\bin\keytool.exe" set "KEYTOOL_EXE=%LOCALAPPDATA%\Programs\Android Studio\jbr\bin\keytool.exe"
if not defined KEYTOOL_EXE if exist "C:\Android\Android Studio\jbr\bin\keytool.exe" set "KEYTOOL_EXE=C:\Android\Android Studio\jbr\bin\keytool.exe"

if not defined KEYTOOL_EXE (
  echo Aucun Java n'a ete trouve. Le programme peut installer le JDK 17 officiel.
  echo Cette installation ne telecharge pas Android Studio.
  echo.
  where winget >nul 2>nul
  if errorlevel 1 (
    echo ERREUR : winget est indisponible sur ce PC.
    echo Installez un JDK 17 depuis https://adoptium.net/temurin/releases/
    echo Puis relancez ce fichier CMD.
    echo.
    pause
    exit /b 1
  )
  choice /C ON /N /M "Installer automatiquement Eclipse Temurin JDK 17 ? (O/N) "
  if errorlevel 2 (
    echo Installation annulee. Aucun changement effectue.
    pause
    exit /b 1
  )
  winget install --id EclipseAdoptium.Temurin.17.JDK -e --accept-package-agreements --accept-source-agreements
  if errorlevel 1 (
    echo L'installation automatique a echoue.
    echo Vous pouvez installer le JDK depuis https://adoptium.net/temurin/releases/
    pause
    exit /b 1
  )
  for /d %%D in ("%ProgramFiles%\Eclipse Adoptium\jdk-17*") do if exist "%%~fD\bin\keytool.exe" set "KEYTOOL_EXE=%%~fD\bin\keytool.exe"
  if not defined KEYTOOL_EXE (
    echo Le JDK a ete installe. Fermez cette fenetre et relancez le CMD.
    echo.
    pause
    exit /b 1
  )
)


echo Outil Java trouve :
echo "%KEYTOOL_EXE%"

if exist "%KEYSTORE%" (
  echo ERREUR : une cle existe deja :
  echo "%KEYSTORE%"
  echo.
  echo Par securite, ce generateur ne remplace jamais une cle existante.
  pause
  exit /b 1
)

if not exist "%TARGET_DIR%" mkdir "%TARGET_DIR%"
if errorlevel 1 (
  echo ERREUR : impossible de creer le dossier de destination.
  pause
  exit /b 1
)

echo Une fenetre de saisie va demander les informations de la cle.
echo Choisissez un mot de passe fort et conservez-le en lieu sur.
echo.
"%KEYTOOL_EXE%" -genkeypair -v -keystore "%KEYSTORE%" -alias "%KEY_ALIAS%" -keyalg RSA -keysize 4096 -validity 10000
if errorlevel 1 (
  if exist "%KEYSTORE%" del "%KEYSTORE%"
  echo.
  echo ERREUR : la creation de la cle a echoue.
  pause
  exit /b 1
)

set "KEYSTORE_PATH=%KEYSTORE%"
set "BASE64_PATH=%BASE64%"
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "[Convert]::ToBase64String([IO.File]::ReadAllBytes($env:KEYSTORE_PATH)) | Set-Content -Path $env:BASE64_PATH -NoNewline -Encoding ASCII"
if errorlevel 1 (
  echo ERREUR : la cle est creee, mais son encodage Base64 a echoue.
  echo Ne supprimez pas le fichier JKS : "%KEYSTORE%"
  pause
  exit /b 1
)

echo.
echo ================================================
echo   CLE ANDROID CREEE AVEC SUCCES
echo ================================================
echo.
echo Fichier de cle :
echo "%KEYSTORE%"
echo.
echo Fichier Base64 pour GitHub :
echo "%BASE64%"
echo.
echo Ajoutez ces 4 secrets dans GitHub :
echo Repository - Settings - Secrets and variables - Actions
echo.
echo ANDROID_KEYSTORE_BASE64 = contenu du fichier Base64
echo ANDROID_KEYSTORE_PASSWORD = mot de passe du keystore
echo ANDROID_KEY_ALIAS = %KEY_ALIAS%
echo ANDROID_KEY_PASSWORD = mot de passe de la cle
echo.
echo Faites une deuxieme copie securisee du fichier JKS.
echo Sans cette cle, les futures mises a jour Android seront impossibles.
echo Ne placez aucun de ces fichiers dans le depot Git.
echo.
pause
exit /b 0
