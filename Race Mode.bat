@echo off
if not exist "%~dp0RaceMode.ps1" (
    echo Please unzip the whole folder first: right-click the zip and choose Extract All.
    pause
    exit /b
)
start "" powershell.exe -NoProfile -ExecutionPolicy Bypass -STA -WindowStyle Hidden -File "%~dp0RaceMode.ps1"
