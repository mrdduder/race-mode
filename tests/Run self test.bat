@echo off
if not exist "%~dp0..\RaceMode.ps1" (
    echo Please unzip the whole folder first: right-click the zip and choose Extract All.
    pause
    exit /b
)
echo Testing Race Mode, once for each style. This can take 15 minutes or more. Windows will open and close by themselves.
echo.
powershell.exe -NoProfile -ExecutionPolicy Bypass -STA -File "%~dp0SelfTest.ps1" -StyleName "Minimalist"
powershell.exe -NoProfile -ExecutionPolicy Bypass -STA -File "%~dp0SelfTest.ps1" -StyleName "Lap Data"
powershell.exe -NoProfile -ExecutionPolicy Bypass -STA -File "%~dp0SelfTest.ps1" -StyleName "Dash"
powershell.exe -NoProfile -ExecutionPolicy Bypass -STA -File "%~dp0SelfTest.ps1" -StyleName "Telemetry"
powershell.exe -NoProfile -ExecutionPolicy Bypass -STA -File "%~dp0SelfTest.ps1" -StyleName "Carbon"
powershell.exe -NoProfile -ExecutionPolicy Bypass -STA -File "%~dp0SelfTest.ps1" -StyleName "Timing Tower"
powershell.exe -NoProfile -ExecutionPolicy Bypass -STA -File "%~dp0SelfTest.ps1" -StyleName "80s Dash"
powershell.exe -NoProfile -ExecutionPolicy Bypass -STA -File "%~dp0SelfTest.ps1" -StyleName "Flag Wave"
powershell.exe -NoProfile -ExecutionPolicy Bypass -STA -File "%~dp0SelfTest.ps1" -StyleName "Tachometer"
powershell.exe -NoProfile -ExecutionPolicy Bypass -STA -File "%~dp0SelfTest.ps1" -StyleName "Neon Night"
echo.
echo The report and pictures are in the results folder.
pause
