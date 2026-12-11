@echo off
setlocal
cd /d "%~dp0"
where powershell.exe >nul 2>nul
if errorlevel 1 (
  echo Windows PowerShell est introuvable.
  pause
  exit /b 1
)
powershell.exe -NoProfile -ExecutionPolicy Bypass -STA -File "%~dp0Ultimate-Stream-Password-Generator.ps1"
if errorlevel 1 (
  echo.
  echo Le generateur s'est ferme avec une erreur.
  pause
)
endlocal
