@echo off
setlocal
if "%~1"=="" (
  echo Usage: jsonviewer.cmd "path\to\file.json"
  exit /b 1
)
powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "%~dp0jsonviewer.ps1" "%~1"
endlocal
