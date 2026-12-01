@echo off
if not exist "%~dp0..\RaceMode.ps1" (
    echo Please unzip the whole folder first: right-click the zip and choose Extract All.
    pause
    exit /b
)
echo Testing Race Mode. This takes about a minute. A window will open and close by itself.
echo.
powershell.exe -NoProfile -ExecutionPolicy Bypass -STA -File "%~dp0SelfTest.ps1"
echo.
echo The report and pictures are in the results folder.
pause
