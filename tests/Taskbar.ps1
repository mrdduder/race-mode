# Only on this branch: does the taskbar show another picture for a pinned icon, and what makes it look again?
$ErrorActionPreference = 'Continue'
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type @'
using System; using System.Runtime.InteropServices;
public static class T {
 [DllImport("shell32.dll", CharSet = CharSet.Unicode)] public static extern void SHChangeNotify(int what, uint flags, string a, string b);
 [DllImport("shell32.dll")] public static extern void SHChangeNotify(int what, uint flags, IntPtr a, IntPtr b);
 [DllImport("user32.dll", CharSet = CharSet.Unicode)] public static extern IntPtr SendMessageTimeout(IntPtr w, uint m, IntPtr a, string b, uint f, uint t, out IntPtr r);
 [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
}
'@
[void][T]::SetProcessDPIAware()
$repo = Split-Path $PSScriptRoot
$out = Join-Path $PSScriptRoot 'results'; [void](New-Item $out -ItemType Directory -Force)
$pins = "$env:APPDATA\Microsoft\Internet Explorer\Quick Launch\User Pinned\TaskBar"
$start = [Environment]::GetFolderPath('Programs')
$n = 0
function Shot([string]$name) {
    Start-Sleep 5
    $b = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
    $p = New-Object System.Drawing.Bitmap $b.Width, 60
    $g = [System.Drawing.Graphics]::FromImage($p); $g.CopyFromScreen(0, $b.Height - 60, 0, 0, $p.Size)
    $script:n++; $p.Save((Join-Path $out ("{0:00} {1}.png" -f $script:n, $name)))
    "$script:n $name | pins: $((Get-ChildItem $pins -Filter *.lnk -EA 0 | % Name) -join ', ')"
}
function Icon([string]$style, [string]$what) { Join-Path $repo "Styles\$style\Icons\$what $style 5.4.1.ico" }
$shell = New-Object -ComObject WScript.Shell
$set = @{ 'RM Monitor' = 'Mode monitor'; 'RM Close' = 'Close All Apps'; 'RM VR' = 'Mode headset' }
$exe = "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe"
foreach ($k in $set.Keys) {
    $l = $shell.CreateShortcut("$start\$k.lnk"); $l.TargetPath = $exe; $l.Arguments = "-Run `"$k`""; $l.IconLocation = "$(Icon 'Minimalist' $set[$k]),0"; $l.Save()
}
function Restart-Bar { Stop-Process -Name explorer -Force; for ($i = 0; $i -lt 20 -and -not (Get-Process explorer -EA 0); $i++) { Start-Sleep 1 }; if (-not (Get-Process explorer -EA 0)) { Start-Process explorer.exe }; Start-Sleep 12 }
Shot 'before'
$xml = "$env:TEMP\layout.xml"
$apps = ($set.Keys | % { "<taskbar:DesktopApp DesktopApplicationLinkPath=`"$start\$_.lnk`"/>" }) -join ''
Set-Content $xml "<?xml version=`"1.0`" encoding=`"utf-8`"?><LayoutModificationTemplate xmlns=`"http://schemas.microsoft.com/Start/2014/LayoutModification`" xmlns:defaultlayout=`"http://schemas.microsoft.com/Start/2014/FullDefaultLayout`" xmlns:start=`"http://schemas.microsoft.com/Start/2014/StartLayout`" xmlns:taskbar=`"http://schemas.microsoft.com/Start/2014/TaskbarLayout`" Version=`"1`"><CustomTaskbarLayoutCollection PinListPlacement=`"Replace`"><defaultlayout:TaskbarLayout><taskbar:TaskbarPinList>$apps</taskbar:TaskbarPinList></defaultlayout:TaskbarLayout></CustomTaskbarLayoutCollection></LayoutModificationTemplate>" -Encoding UTF8
foreach ($root in 'HKCU:', 'HKLM:') {
    $key = "$root\Software\Policies\Microsoft\Windows\Explorer"
    [void](New-Item $key -Force); Set-ItemProperty $key StartLayoutFile $xml -Type ExpandString; Set-ItemProperty $key LockedStartLayout 1 -Type DWord
}
Restart-Bar
Shot 'pinned (Minimalist)'
function Change([string]$style, [bool]$tell) {
    foreach ($folder in $pins, $start) { foreach ($f in Get-ChildItem $folder -Filter 'RM*.lnk') {
        $l = $shell.CreateShortcut($f.FullName); $l.IconLocation = "$(Icon $style $set[$f.BaseName]),0"; $l.Save()
        if ($tell) { [T]::SHChangeNotify(0x2000, 5, $f.FullName, [NullString]::Value) }
    } }
    Get-ChildItem $pins -Filter 'RM*.lnk' | % { "   $($_.Name) -> $($shell.CreateShortcut($_.FullName).IconLocation)" }
}
Change 'Lap Data' $true
if ($true) { foreach ($f in Get-ChildItem $pins -Filter 'RM*.lnk') { [T]::SHChangeNotify(0x2000, 5, $f.FullName, [NullString]::Value) } }
Shot 'changed to Lap Data, told like 5.4.1 does'
Start-Sleep 20
Shot 'same, 25 seconds later'
[T]::SHChangeNotify(0x08000000, 0x1000, [IntPtr]::Zero, [IntPtr]::Zero)
Shot 'after ASSOCCHANGED'
& "$env:SystemRoot\System32\ie4uinit.exe" -show
Shot 'after ie4uinit -show'
$r = [IntPtr]::Zero
foreach ($s in 'TraySettings', 'ImmersiveColorSet', 'Environment', 'IconMetrics') { [void][T]::SendMessageTimeout([IntPtr]0xffff, 0x1A, [IntPtr]::Zero, $s, 2, 3000, [ref]$r) }
Shot 'after WM_SETTINGCHANGE'
foreach ($f in Get-ChildItem $pins -Filter 'RM*.lnk') { foreach ($e in 0x4, 0x2, 0x800, 0x1000) { [T]::SHChangeNotify($e, 5, $f.FullName, [NullString]::Value) } }
[T]::SHChangeNotify(0x1000, 5, $pins, [NullString]::Value)
Shot 'after delete-create notices'
# Renaming to a temporary name and back
foreach ($f in Get-ChildItem $pins -Filter 'RM*.lnk') { $t = "$pins\x$($f.Name)"; [T]::SHChangeNotify(1, 5, $f.FullName, $t); [T]::SHChangeNotify(1, 5, $t, $f.FullName) }
Shot 'after rename notices'
Restart-Bar
Shot 'after restarting Explorer'
# The other way: a deleted old icon and only the copy in Start or only the pin.
Get-Process explorer | % { "explorer $($_.Id) $($_.StartTime)" }
Change 'Telemetry' $true
Shot 'changed to Telemetry'
Stop-Process -Name explorer -Force; Start-Sleep 12
Shot 'after a restart only'
Get-ChildItem $env:LOCALAPPDATA\Microsoft\Windows\Explorer -Filter 'iconcache*' | % { "$($_.Name) $($_.Length) $($_.LastWriteTime)" }
