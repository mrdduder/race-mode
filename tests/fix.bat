@echo off
rem Tells the taskbar to look again at Race Mode's pinned icons, and notes what Windows knows about them.
powershell -NoProfile -ExecutionPolicy Bypass -Command "$t=[IO.File]::ReadAllText('%~f0');$i=$t.LastIndexOf('#'+'PS');& ([scriptblock]::Create($t.Substring($i)))"
exit /b
#PS
Add-Type 'using System;using System.Runtime.InteropServices;public static class TB{[DllImport("shell32.dll",CharSet=CharSet.Unicode)]public static extern void SHChangeNotify(int w,uint f,string a,string b);[DllImport("shell32.dll")]public static extern void SHChangeNotify(int w,uint f,IntPtr a,IntPtr b);}'
$pins = "$env:APPDATA\Microsoft\Internet Explorer\Quick Launch\User Pinned\TaskBar"
$shell = New-Object -ComObject WScript.Shell
$say = @("Windows $((Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion').DisplayVersion) $([Environment]::OSVersion.Version) $((Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion').UBR), $(Get-Date)")
$mine = @()
foreach ($f in Get-ChildItem -LiteralPath $pins -Filter *.lnk) {
    $l = $shell.CreateShortcut($f.FullName)
    if ("$($l.TargetPath) $($l.Arguments)" -match 'RaceMode\.(exe|ps1)') { $mine += $f.FullName; $say += "$($f.Name) | $($l.IconLocation) | there: $(Test-Path -LiteralPath ($l.IconLocation -replace ',\d+$', ''))" }
}
[TB]::SHChangeNotify(0x08000000, 0x1000, [IntPtr]::Zero, [IntPtr]::Zero)
Start-Sleep 1
foreach ($f in $mine) { [TB]::SHChangeNotify(1, 0x1005, $f, $f); [TB]::SHChangeNotify(0x2000, 0x1005, $f, [NullString]::Value) }
$band = Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Taskband'
foreach ($name in 'Favorites', 'FavoritesResolve') {
    $b = $band.$name
    foreach ($o in 0, 1) { $say += [regex]::Matches([Text.Encoding]::Unicode.GetString($b, $o, ($b.Length - $o) -band -2), '[\x20-\x7e]{5,}') | ForEach-Object { $_.Value } | Where-Object { $_ -match '\.ico|RaceMode' } | Select-Object -Unique | ForEach-Object { "$name | $_" } }
}
$folder = "$env:USERPROFILE\Documents\RaceMode\Settings"
if (Test-Path -LiteralPath $folder) { Set-Content -LiteralPath "$folder\taskbar-check.txt" -Value $say -Encoding UTF8 }
Write-Host "Done: $($mine.Count) pinned icons refreshed. You can close this."
Start-Sleep 4
