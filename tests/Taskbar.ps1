# Only on this branch: does the taskbar show another picture for a pinned icon, and what makes it look again?
param([string]$Case)
$ErrorActionPreference = 'Continue'
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type @'
using System; using System.Runtime.InteropServices;
public static class T {
 [DllImport("shell32.dll", CharSet = CharSet.Unicode)] static extern int SHParseDisplayName(string n, IntPtr bc, out IntPtr pidl, uint a, out uint b);
 [DllImport("shell32.dll", CharSet = CharSet.Unicode)] static extern int Shell_GetCachedImageIndexW(string file, int index, uint flags);
 [DllImport("shell32.dll", CharSet = CharSet.Unicode)] static extern void SHUpdateImageW(string file, int index, uint flags, int image);
 public static int TellId(string name, int what) { IntPtr p; uint b; int r = SHParseDisplayName(name, IntPtr.Zero, out p, 0, out b); if (r == 0) { SHChangeNotify(what, 0x1000, p, IntPtr.Zero); Marshal.FreeCoTaskMem(p); } return r; }
 public static int Image(string file) { int i = Shell_GetCachedImageIndexW(file, 0, 0); SHUpdateImageW(file, 0, 0, i); return i; }

 [StructLayout(LayoutKind.Sequential, Pack=4)] public struct PK { public Guid f; public uint id; }
 [StructLayout(LayoutKind.Sequential)] public struct PV { public ushort vt, a, b, c; public IntPtr p; public IntPtr q; }
 [ComImport, Guid("886d8eeb-8cf2-4446-8d02-cdba1dbdcf99"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)] interface IPS { void Count(out uint n); void At(uint i, out PK k); void Get(ref PK k, out PV v); void Set(ref PK k, ref PV v); void Commit(); }
 [DllImport("shell32.dll", CharSet = CharSet.Unicode, PreserveSig = false)] static extern void SHGetPropertyStoreFromParsingName(string path, IntPtr bc, int flags, ref Guid iid, out IPS store);
 public static void SetId(string file, string id) { Guid g = new Guid("886d8eeb-8cf2-4446-8d02-cdba1dbdcf99"); IPS s; SHGetPropertyStoreFromParsingName(file, IntPtr.Zero, 2, ref g, out s);
  PK k = new PK(); k.f = new Guid("9F4C2855-9F79-4B39-A8D0-E1D42DE1D5F3"); k.id = 5; PV v = new PV(); v.vt = 31; v.p = Marshal.StringToCoTaskMemUni(id); s.Set(ref k, ref v); s.Commit(); Marshal.ReleaseComObject(s); }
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
$desk = [Environment]::GetFolderPath('Desktop')
$exe = "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe"
$lib = "$env:USERPROFILE\Documents\RaceMode\Styles"
# A: the pin alone. B: with a copy in Start. C: with a copy in Start that carries the ID, as Windows makes them.
$set = [ordered]@{ 'RM A' = 'Mode monitor'; 'RM B' = 'Mode headset'; 'RM C' = 'Close All Apps' }
function Put([string]$style, [string]$version) {
    [void](New-Item "$lib\$style\Icons" -ItemType Directory -Force)
    foreach ($w in $set.Values) { Copy-Item (Icon $style $w) "$lib\$style\Icons\$w $style $version.ico" }
}
function Mark([string]$style, [string]$version, [string]$what) { "$lib\$style\Icons\$what $style $version.ico,0" }
Put 'Minimalist' '5.4'
foreach ($k in $set.Keys) {
    foreach ($folder in $desk, $start) {
        if ($k -eq 'RM A' -and $folder -eq $start) { continue }
        $l = $shell.CreateShortcut("$folder\$k.lnk"); $l.TargetPath = $exe; $l.Arguments = "-NoProfile -Run $($k[3])"; $l.IconLocation = (Mark 'Minimalist' '5.4' $set[$k]); $l.Save()
        [T]::SHChangeNotify(2, 5, "$folder\$k.lnk", [NullString]::Value)
    }
}
Start-Sleep 8
Get-StartApps | ? Name -like 'RM*' | % { "   start app: $($_.Name) = $($_.AppID)" }
$id = (Get-StartApps | ? Name -eq 'RM C').AppID
if ($id) { [T]::SetId("$start\RM C.lnk", $id) }
function Restart-Bar { Stop-Process -Name explorer -Force; for ($i = 0; $i -lt 20 -and -not (Get-Process explorer -EA 0); $i++) { Start-Sleep 1 }; if (-not (Get-Process explorer -EA 0)) { Start-Process explorer.exe }; Start-Sleep 12 }
function Dump([string]$when) {
    $t = Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Taskband' -EA 0
    foreach ($name in 'Favorites', 'FavoritesResolve') {
        $b = $t.$name; if (-not $b) { "   $when $name none"; continue }
        foreach ($o in 0, 1) { $u = [Text.Encoding]::Unicode.GetString($b, $o, ($b.Length - $o) -band -2); [regex]::Matches($u, '[\x20-\x7e]{5,}') | % Value | ? { $_ -match 'ico|RM|AutoGen' } | select -Unique | % { "   $when $name | $_" } }
    }
}
$xml = "$env:TEMP\layout.xml"
$apps = "<taskbar:DesktopApp DesktopApplicationLinkPath=`"$desk\RM A.lnk`"/>" + (('RM B', 'RM C' | % { "<taskbar:DesktopApp DesktopApplicationLinkPath=`"$start\$_.lnk`"/>" }) -join '')
Set-Content $xml "<?xml version=`"1.0`" encoding=`"utf-8`"?><LayoutModificationTemplate xmlns=`"http://schemas.microsoft.com/Start/2014/LayoutModification`" xmlns:defaultlayout=`"http://schemas.microsoft.com/Start/2014/FullDefaultLayout`" xmlns:start=`"http://schemas.microsoft.com/Start/2014/StartLayout`" xmlns:taskbar=`"http://schemas.microsoft.com/Start/2014/TaskbarLayout`" Version=`"1`"><CustomTaskbarLayoutCollection PinListPlacement=`"Replace`"><defaultlayout:TaskbarLayout><taskbar:TaskbarPinList>$apps</taskbar:TaskbarPinList></defaultlayout:TaskbarLayout></CustomTaskbarLayoutCollection></LayoutModificationTemplate>" -Encoding UTF8
foreach ($root in 'HKCU:', 'HKLM:') {
    $key = "$root\Software\Policies\Microsoft\Windows\Explorer"
    [void](New-Item $key -Force); Set-ItemProperty $key StartLayoutFile $xml -Type ExpandString; Set-ItemProperty $key LockedStartLayout 1 -Type DWord
}
Restart-Bar
# From here on they are ordinary pins.
foreach ($root in 'HKCU:', 'HKLM:') { Remove-ItemProperty "$root\Software\Policies\Microsoft\Windows\Explorer" StartLayoutFile, LockedStartLayout -EA 0 }
Shot 'pinned with 5.4 pictures'
function Change([string]$style, [string]$version) {
    foreach ($folder in $desk, $pins, $start) { foreach ($f in Get-ChildItem $folder -Filter 'RM*.lnk') {
        $l = $shell.CreateShortcut($f.FullName); $l.IconLocation = (Mark $style $version $set[$f.BaseName]); $l.Save(); [T]::SHChangeNotify(0x2000, 5, $f.FullName, [NullString]::Value)
    } }
    foreach ($f in Get-ChildItem $pins -Filter 'RM*.lnk') { [T]::SHChangeNotify(0x2000, 5, $f.FullName, [NullString]::Value) }
}
$ids = @{}; Get-StartApps | ? Name -like 'RM*' | % { $ids[$_.Name] = $_.AppID }
function Update-All { Put 'Minimalist' '5.4.1'; Put 'Lap Data' '5.4.1'; Put 'Telemetry' '5.4.1' }
if ($Case -eq 'replay') {
    # His PC: at the last start the pins had 5.4 and the copies in Start still pointed to 5.2, which was gone.
    foreach ($f in Get-ChildItem $start -Filter 'RM*.lnk') { $l = $shell.CreateShortcut($f.FullName); $l.IconLocation = (Mark 'Minimalist' '5.2' $set[$f.BaseName]); $l.Save() }
    Restart-Bar
    Shot 'pins 5.4, Start copies 5.2 (gone)'
    Remove-Item "$lib\Minimalist\Icons" -Recurse -Force; Update-All
    Start-Sleep 5
    Change 'Minimalist' '5.4.1'
    Shot 'updated to 5.4.1'
    Change 'Lap Data' '5.4.1'
    Shot 'Lap Data'
    Restart-Bar
    Shot 'Explorer restarted'
    Change 'Minimalist' '5.4.1'
    Shot 'Minimalist again'
    [T]::SHChangeNotify(0x08000000, 0x1000, [IntPtr]::Zero, [IntPtr]::Zero)
    Shot 'ASSOCCHANGED'
    Restart-Bar
    Shot 'Explorer restarted again'
    return
}
Update-All
$old = 'Minimalist'
function Fix([string]$from, [string]$to) {
    switch ($Case) {
        'appsfolder' { foreach ($id in $ids.Values) { "   told $id : $([T]::TellId("shell:AppsFolder\$id", 0x2000))" }; "   folder $([T]::TellId('shell:AppsFolder', 0x1000))" }
        'updateimage' { foreach ($w in $set.Values) { "   image $([T]::Image((Mark $from '5.4.1' $w).Replace(',0',''))) $([T]::Image((Mark $to '5.4.1' $w).Replace(',0','')))" } }
        'assoc' { [T]::SHChangeNotify(0x08000000, 0x1000, [IntPtr]::Zero, [IntPtr]::Zero) }
        'ie4uinit' { & "$env:SystemRoot\System32\ie4uinit.exe" -ClearIconCache; Start-Sleep 2; & "$env:SystemRoot\System32\ie4uinit.exe" -show }
        'rewrite' { foreach ($f in Get-ChildItem $pins -Filter 'RM*.lnk') { $b = [IO.File]::ReadAllBytes($f.FullName); [IO.File]::Delete($f.FullName); [T]::SHChangeNotify(4, 0x1005, $f.FullName, [NullString]::Value); [IO.File]::WriteAllBytes($f.FullName, $b); [T]::SHChangeNotify(2, 0x1005, $f.FullName, [NullString]::Value); [T]::SHChangeNotify(0x2000, 0x1005, $f.FullName, [NullString]::Value) } }
    }
}
if ($Case -eq 'samefile') {
    # One fixed file per icon, whose content changes. The shortcuts are never touched again.
    $fix = "$env:USERPROFILE\Documents\RaceMode\Icons"; [void](New-Item $fix -ItemType Directory -Force)
    foreach ($w in $set.Values) { Copy-Item "$lib\Minimalist\Icons\$w Minimalist 5.4.1.ico" "$fix\$w.ico" }
    foreach ($folder in $desk, $pins, $start) { foreach ($f in Get-ChildItem $folder -Filter 'RM*.lnk') { $l = $shell.CreateShortcut($f.FullName); $l.IconLocation = "$fix\$($set[$f.BaseName]).ico,0"; $l.Save() } }
    Restart-Bar
    Shot 'fixed files, Minimalist'
    foreach ($to in 'Lap Data', 'Telemetry') {
        foreach ($w in $set.Values) { Copy-Item "$lib\$to\Icons\$w $to 5.4.1.ico" "$fix\$w.ico" -Force; [T]::SHChangeNotify(0x2000, 0x1005, "$fix\$w.ico", [NullString]::Value); "   image $([T]::Image("$fix\$w.ico"))" }
        Shot "content now $to, UPDATEIMAGE"
        foreach ($folder in $desk, $start, $pins) { foreach ($f in Get-ChildItem $folder -Filter 'RM*.lnk') { [T]::SHChangeNotify(0x2000, 0x1005, $f.FullName, [NullString]::Value) } }
        Shot 'and the shortcuts told'
        [T]::SHChangeNotify(0x08000000, 0x1000, [IntPtr]::Zero, [IntPtr]::Zero)
        Shot 'and ASSOCCHANGED'
    }
    Restart-Bar
    Shot 'Explorer restarted'
    return
}
Change 'Minimalist' '5.4.1'
Restart-Bar; Start-Sleep 25
Shot 'start, Minimalist 5.4.1'
foreach ($to in 'Lap Data', 'Telemetry', 'Minimalist') {
    Change $to '5.4.1'
    Shot "$to, as 5.4.1 does it"
    Fix $old $to
    Shot "$to, with $Case"
    $old = $to
}
Restart-Bar
Shot 'Explorer restarted'
