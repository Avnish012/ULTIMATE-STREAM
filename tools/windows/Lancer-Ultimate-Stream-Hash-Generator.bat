@echo off
title Ultimate Stream - Generateur de hash
cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -STA -File "%~dp0Ultimate-Stream-Hash-Generator.ps1"
if errorlevel 1 (
  echo.
  echo Une erreur est survenue. Cette fenetre restera ouverte.
  pause
)
