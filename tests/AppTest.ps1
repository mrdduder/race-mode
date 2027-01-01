# Tests the real app on Windows: builds it, installs it over an older version, opens it, updates it while
# it is open, and removes it again. Meant for GitHub. It uses folders of its own and never your Race Mode.
param([Parameter(Mandatory)][string]$OldZip, [string]$OldSetup = '', [string]$LastZip = '')
$ErrorActionPreference = 'Stop'
$source = Split-Path -Parent $PSScriptRoot
$results = Join-Path $PSScriptRoot 'results\app'
[void](New-Item -ItemType Directory -Path $results -Force)
$lines = New-Object System.Collections.Generic.List[string]
$script:failed = 0
function Say([string]$Line) { $lines.Add($Line); Write-Host $Line }
function Step([string]$Title, $Body) {
    try { & $Body; Say "PASS  $Title" }
    catch { $script:failed++; Say "FAIL  $Title"; Say "      $($_.Exception.Message)"; Say "      $($_.InvocationInfo.PositionMessage -replace '\r?\n', ' ')" }
}
function Check($Ok, [string]$Why) { if (-not $Ok) { throw $Why } }
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
function Save-Screen([string]$Name) {
    $area = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
    $picture = New-Object System.Drawing.Bitmap $area.Width, $area.Height
    $draw = [System.Drawing.Graphics]::FromImage($picture)
    try { $draw.CopyFromScreen($area.Location, [System.Drawing.Point]::Empty, $area.Size); $picture.Save((Join-Path $results "$Name.png")) }
    catch { Say "      (no picture: $($_.Exception.Message))" } finally { $draw.Dispose(); $picture.Dispose() }
}
# The taskbar itself, without the clock: a picture, and how many dots differ between two of them.
function Get-Taskbar([string]$Name) {
    $area = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
    $picture = New-Object System.Drawing.Bitmap ([int]($area.Width * 0.72)), 46
    $draw = [System.Drawing.Graphics]::FromImage($picture)
    $draw.CopyFromScreen(0, $area.Height - 46, 0, 0, $picture.Size)
    $draw.Dispose()
    $picture.Save((Join-Path $results "taskbar-$Name.png"))
    return $picture
}
function Get-Difference($One, $Two) {
    $count = 0
    for ($x = 0; $x -lt $One.Width; $x++) { for ($y = 0; $y -lt $One.Height; $y++) {
        $a = $One.GetPixel($x, $y); $b = $Two.GetPixel($x, $y)
        if ([math]::Abs($a.R - $b.R) + [math]::Abs($a.G - $b.G) + [math]::Abs($a.B - $b.B) -gt 60) { $count++ }
    } }
    return $count
}
function Restart-Explorer {
    Stop-Process -Name explorer -Force
    for ($i = 0; $i -lt 20 -and -not (Get-Process -Name explorer -ErrorAction SilentlyContinue); $i++) { Start-Sleep 1 }
    if (-not (Get-Process -Name explorer -ErrorAction SilentlyContinue)) { Start-Process explorer.exe }
    Start-Sleep 15
}
# Really pins these shortcuts, the way a company gives its PCs a taskbar. Only on GitHub, it replaces what was there.
function Set-Pins($Files) {
    $layout = Join-Path $env:TEMP 'race-mode-pins.xml'
    $list = (@($Files) | ForEach-Object { "<taskbar:DesktopApp DesktopApplicationLinkPath=`"$_`"/>" }) -join ''
    Set-Content -LiteralPath $layout -Encoding UTF8 -Value "<?xml version=`"1.0`" encoding=`"utf-8`"?><LayoutModificationTemplate xmlns=`"http://schemas.microsoft.com/Start/2014/LayoutModification`" xmlns:defaultlayout=`"http://schemas.microsoft.com/Start/2014/FullDefaultLayout`" xmlns:start=`"http://schemas.microsoft.com/Start/2014/StartLayout`" xmlns:taskbar=`"http://schemas.microsoft.com/Start/2014/TaskbarLayout`" Version=`"1`"><CustomTaskbarLayoutCollection PinListPlacement=`"Replace`"><defaultlayout:TaskbarLayout><taskbar:TaskbarPinList>$list</taskbar:TaskbarPinList></defaultlayout:TaskbarLayout></CustomTaskbarLayoutCollection></LayoutModificationTemplate>"
    $keys = 'HKCU:\Software\Policies\Microsoft\Windows\Explorer', 'HKLM:\Software\Policies\Microsoft\Windows\Explorer'
    foreach ($key in $keys) { [void](New-Item $key -Force); Set-ItemProperty $key StartLayoutFile $layout -Type ExpandString; Set-ItemProperty $key LockedStartLayout 1 -Type DWord }
    Restart-Explorer
    foreach ($key in $keys) { Remove-ItemProperty $key StartLayoutFile, LockedStartLayout -ErrorAction SilentlyContinue }
}
function Get-App { Get-Process -Name 'RaceMode' -ErrorAction SilentlyContinue }
function Wait-Window([int]$Not = 0) {
    for ($i = 0; $i -lt 240; $i++) {
        $app = Get-App | Where-Object { $_.Id -ne $Not -and $_.MainWindowHandle -ne 0 -and $_.MainWindowTitle -eq 'Race Mode' } | Select-Object -First 1
        if ($app) { return $app }
        Start-Sleep -Milliseconds 500
    }
    throw "No Race Mode window appeared. Running: $((Get-App | ForEach-Object { "$($_.Id) '$($_.MainWindowTitle)'" }) -join ', ')"
}
# Waits for this one program only. Start-Process -Wait would also wait for whatever it opens.
function Start-AndWait([string]$File, [string]$Told, [int]$Seconds = 180) {
    $run = Start-Process -FilePath $File -ArgumentList $Told -PassThru
    $keep = $run.Handle          # without this the exit code is lost
    if (-not $run.WaitForExit($Seconds * 1000)) { Save-Screen 'stuck'; $run.Kill(); throw "$(Split-Path -Leaf $File) was still busy after $Seconds seconds ($keep)" }
    return $run.ExitCode
}
function Install([string]$Extra) {
    $code = Start-AndWait $script:setup "/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /DIR=`"$home1`" /LOG=`"$(Join-Path $results 'install-log.txt')`" $Extra"
    Check ($code -eq 0) "The installer ended with code $code"
}

$base = Join-Path ([System.IO.Path]::GetTempPath()) "RaceMode App Test [1]"
Remove-Item -LiteralPath $base -Recurse -Force -ErrorAction SilentlyContinue
$home1 = Join-Path $base 'Race Mode'
[void][System.IO.Directory]::CreateDirectory($base)
$desk = [Environment]::GetFolderPath('Desktop')
$mine = @{}

Step 'RaceMode.exe and the installer build' {
    & (Join-Path $source 'app\build.ps1')
    $script:setup = (Get-ChildItem -LiteralPath (Join-Path $source 'app\out') -Filter 'RaceMode-Setup-*.exe' | Select-Object -First 1).FullName
    Check $script:setup 'No installer'
    Say "      $(Split-Path -Leaf $script:setup), $([math]::Round((Get-Item -LiteralPath $script:setup).Length / 1MB, 1)) MB"
}
Step 'Windows Defender finds nothing in them' {
    $scan = Join-Path $env:ProgramFiles 'Windows Defender\MpCmdRun.exe'
    if (-not (Test-Path -LiteralPath $scan)) { Say '      (Defender is not on this PC, so this was skipped)'; return }
    foreach ($file in (Join-Path $source 'app\out\RaceMode.exe'), $script:setup) {
        $said = & $scan -Scan -ScanType 3 -File $file -DisableRemediation 2>&1 | Out-String
        Say "      $(Split-Path -Leaf $file): code $LASTEXITCODE, $(($said -split '\r?\n' | Where-Object { $_.Trim() } | Select-Object -Last 1))"
        Check ($said -notmatch 'found [1-9]\d* threats|Threat  ') "Defender: $said"
    }
}
Step 'It installs over the version from before, without an administrator, and your settings stay' {
    Expand-Archive -LiteralPath $OldZip -DestinationPath (Join-Path $base 'zip') -Force
    Move-Item -LiteralPath (Join-Path $base 'zip\RaceMode') -Destination $home1
    [void][System.IO.Directory]::CreateDirectory((Join-Path $home1 'Settings'))
    $mine['settings.json'] = '{ "version": 3, "modes": { "VR": { "screen": "", "sim": "iRacing" }, "Monitor": { "screen": "", "sim": "LMU" } }, "apps": [ { "key": "my_note", "label": "My app", "path": "C:\\Windows\\notepad2.exe", "custom": true, "vr": true, "monitor": false, "closeOnSwitch": false, "closeAll": false } ], "checkUpdates": false }'
    $mine['style.txt'] = 'Carbon'
    foreach ($name in $mine.Keys) { [System.IO.File]::WriteAllText((Join-Path $home1 "Settings\$name"), $mine[$name]) }
    # The shortcuts the old version made.
    $shell = New-Object -ComObject WScript.Shell
    foreach ($pair in @('Race Mode', ''), @('VR Gaming', ' -Run VR')) {
        $link = $shell.CreateShortcut((Join-Path $desk "$($pair[0]).lnk"))
        $link.TargetPath = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
        $link.Arguments = "-NoProfile -ExecutionPolicy Bypass -STA -WindowStyle Hidden -File `"$home1\RaceMode.ps1`"$($pair[1])"
        $link.WindowStyle = 7
        $link.Save()
    }
    Install ''
    foreach ($file in 'RaceMode.exe', 'RaceMode.ps1', 'README.txt', 'LICENSE', 'Race Mode.bat', 'Styles\Minimalist\style.ps1', 'unins000.exe') { Check (Test-Path -LiteralPath (Join-Path $home1 $file)) "$file is missing" }
    foreach ($name in $mine.Keys) { Check ([System.IO.File]::ReadAllText((Join-Path $home1 "Settings\$name")) -ceq $mine[$name]) "$name was changed" }
    Check (-not (Get-App)) 'A silent install opened Race Mode by itself'
    foreach ($file in Get-ChildItem -LiteralPath $home1 -Recurse -File) {
        Check (-not (Get-Item -LiteralPath $file.FullName -Stream 'Zone.Identifier' -ErrorAction SilentlyContinue)) "$($file.Name) is marked as coming from the internet"
    }
    $here = [System.IO.File]::ReadAllBytes((Join-Path $source 'RaceMode.ps1'))
    $there = [System.IO.File]::ReadAllBytes((Join-Path $home1 'RaceMode.ps1'))
    Check ([BitConverter]::ToString($here) -eq [BitConverter]::ToString($there)) 'The installed app is not this version'
}
$note = Join-Path $base 'error.txt'
Step 'The program loads the app without an error' {
    foreach ($style in 'Minimalist', 'Tachometer') {
        $code = Start-AndWait (Join-Path $home1 'RaceMode.exe') "-NoShow -StyleName `"$style`" -ErrorFile `"$note`""
        Check ($code -eq 0 -and -not (Test-Path -LiteralPath $note)) "$style, code ${code}: $(Get-Content -LiteralPath $note -Raw -ErrorAction SilentlyContinue)"
    }
}
$first = $null
Step 'It opens in the style from before, as a program of its own' {
    $before = @(Get-Process -Name 'powershell' -ErrorAction SilentlyContinue | ForEach-Object { $_.Id })
    $watch = [System.Diagnostics.Stopwatch]::StartNew()
    Start-Process -FilePath (Join-Path $home1 'RaceMode.exe') -ArgumentList "-ErrorFile `"$note`""
    $script:first = Wait-Window
    Say "      Window after $([math]::Round($watch.Elapsed.TotalSeconds, 1)) seconds"
    Start-Sleep -Seconds 12
    Save-Screen 'installed'
    $extra = @(Get-Process -Name 'powershell' -ErrorAction SilentlyContinue | Where-Object { $before -notcontains $_.Id })
    Check (-not $extra.Count) 'A PowerShell window was started beside it'
    $script:first.Refresh()
    Check (-not $script:first.HasExited) "It closed by itself: $(Get-Content -LiteralPath $note -Raw -ErrorAction SilentlyContinue)"
    $log = Get-Content -LiteralPath (Join-Path $home1 'Settings\last-run-log.txt') -Raw
    Say "      Log: $(($log -split '\r?\n' | Where-Object { $_ }) -join ' / ')"
}
Step 'The old shortcuts now open the program' {
    $shell = New-Object -ComObject WScript.Shell
    foreach ($pair in @('Race Mode', ''), @('VR Gaming', '-Run VR')) {
        $link = $shell.CreateShortcut((Join-Path $desk "$($pair[0]).lnk"))
        Check ($link.TargetPath -eq (Join-Path $home1 'RaceMode.exe') -and $link.Arguments -ceq $pair[1]) "$($pair[0]): $($link.TargetPath) $($link.Arguments)"
        Check ($link.IconLocation -like '*Carbon*.ico,0') "$($pair[0]) icon: $($link.IconLocation)"
        Check ($link.WindowStyle -eq 1) "$($pair[0]) would open minimized"
    }
}
Step 'It opens at least as fast as the version from before, and so does one click on a mode' {
    [void]$script:first.CloseMainWindow()
    for ($i = 0; $i -lt 40 -and (Get-App); $i++) { Start-Sleep -Milliseconds 500 }
    $was = Join-Path $base 'before'
    # The last released version, so that no version is slower than the one before it.
    Expand-Archive -LiteralPath $(if ($LastZip) { $LastZip } else { $OldZip }) -DestinationPath $was -Force
    $was = Join-Path $was 'RaceMode'
    [void][System.IO.Directory]::CreateDirectory((Join-Path $was 'Settings'))
    $plain = '{ "version": 3, "modes": { "VR": { "screen": "" }, "Monitor": { "screen": "" } }, "apps": [], "checkUpdates": false }'
    $power = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
    $ways = [ordered]@{
        Before = @{ Folder = $was; File = $power; Told = "-NoProfile -ExecutionPolicy Bypass -STA -WindowStyle Hidden -File `"$was\RaceMode.ps1`""; Look = 'Hidden' }
        Now    = @{ Folder = $home1; File = (Join-Path $home1 'RaceMode.exe'); Told = '-ErrorFile "none"'; Look = 'Normal' }
    }
    $kept = [System.IO.File]::ReadAllText((Join-Path $home1 'Settings\settings.json'))
    $took = @{ Before = @(); Now = @(); BeforeClick = @(); NowClick = @() }
    try {
        foreach ($round in 0..3) {
            foreach ($name in @($ways.Keys)) {
                $way = $ways[$name]
                [System.IO.File]::WriteAllText((Join-Path $way.Folder 'Settings\settings.json'), $plain)
                Remove-Item -LiteralPath (Join-Path $way.Folder 'Settings\lastmode.txt') -Force -ErrorAction SilentlyContinue
                # Just opening it.
                $watch = [System.Diagnostics.Stopwatch]::StartNew()
                $run = Start-Process -FilePath $way.File -ArgumentList $way.Told -WindowStyle $way.Look -PassThru
                while ($watch.Elapsed.TotalSeconds -lt 60) { $run.Refresh(); if ($run.HasExited -or $run.MainWindowTitle -eq 'Race Mode') { break }; Start-Sleep -Milliseconds 30 }
                $open = $watch.Elapsed.TotalSeconds
                Start-Sleep -Seconds 6
                [void]$run.CloseMainWindow()
                if (-not $run.WaitForExit(15000)) { $run.Kill() }
                # One click: into a mode, and closed again by itself.
                $watch = [System.Diagnostics.Stopwatch]::StartNew()
                $run = Start-Process -FilePath $way.File -ArgumentList "$($way.Told) -Run VR" -WindowStyle $way.Look -PassThru
                if (-not $run.WaitForExit(60000)) { Save-Screen "click-$name"; $run.Kill(); throw "$name : one click did not close by itself" }
                $mode = "$(Get-Content -LiteralPath (Join-Path $way.Folder 'Settings\lastmode.txt') -ErrorAction SilentlyContinue)".Trim()
                Check ($mode -eq 'VR') "$name : one click ended in mode '$mode'"
                # The first round only warms up the PC.
                if ($round) { $took[$name] += $open; $took["${name}Click"] += $watch.Elapsed.TotalSeconds }
            }
        }
    } finally { [System.IO.File]::WriteAllText((Join-Path $home1 'Settings\settings.json'), $kept) }
    $mid = { param($list) [math]::Round(($list | Sort-Object)[[int][math]::Floor($list.Count / 2)], 1) }
    Say "      Opening: $(& $mid $took.Before) s before, $(& $mid $took.Now) s now"
    Say "      One click on a mode, until it has closed itself: $(& $mid $took.BeforeClick) s before, $(& $mid $took.NowClick) s now"
    Check ((& $mid $took.Now) -le (& $mid $took.Before) + 0.3) 'It opens slower than before'
    Check ((& $mid $took.NowClick) -le (& $mid $took.BeforeClick) + 0.5) 'One click takes longer than before'
    Start-Process -FilePath (Join-Path $home1 'RaceMode.exe') -ArgumentList "-ErrorFile `"$note`""
    $script:first = Wait-Window
    Start-Sleep -Seconds 6
}
Step 'Updating while it is open closes it, installs, and opens it again' {
    $old = $script:first.Id
    Install '/REOPEN=1'
    $again = Wait-Window $old
    Check (-not (Get-Process -Id $old -ErrorAction SilentlyContinue)) 'The old window is still running'
    Start-Sleep -Seconds 8
    Save-Screen 'updated'
    $again.Refresh()
    Check (-not $again.HasExited) 'It closed by itself after the update'
    foreach ($name in $mine.Keys) { Check ([System.IO.File]::ReadAllText((Join-Path $home1 "Settings\$name")) -ceq $mine[$name]) "$name was changed by the update" }
    $script:first = $again
}
Step 'Closing it leaves nothing running' {
    [void]$script:first.CloseMainWindow()
    for ($i = 0; $i -lt 20 -and (Get-App); $i++) { Start-Sleep -Milliseconds 500 }
    Check (-not (Get-App)) 'Race Mode is still running after its window was closed'
}
Step 'The very first start: it finds your apps, SteamVR too, and Save keeps them' {
    Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes
    Move-Item -LiteralPath (Join-Path $home1 'Settings') -Destination (Join-Path $base 'settings kept')
    # Pretend Steam and SteamVR, where Steam really installs.
    $steam = Join-Path ${env:ProgramFiles(x86)} 'Steam'
    Check (-not (Test-Path -LiteralPath $steam)) 'This PC has a real Steam, so this is not tried'
    [void][System.IO.Directory]::CreateDirectory((Join-Path $steam 'steamapps'))
    Copy-Item -LiteralPath (Join-Path $env:SystemRoot 'System32\where.exe') -Destination (Join-Path $steam 'steam.exe')
    Set-Content -LiteralPath (Join-Path $steam 'steamapps\appmanifest_250820.acf') -Value 'pretend'
    try {
        Start-Process -FilePath (Join-Path $home1 'RaceMode.exe') -ArgumentList "-ErrorFile `"$note`""
        $app = Wait-Window
        $save = $null
        for ($i = 0; $i -lt 120 -and -not $save; $i++) {
            Start-Sleep -Milliseconds 500
            $app.Refresh()
            $window = [System.Windows.Automation.AutomationElement]::FromHandle($app.MainWindowHandle)
            $wanted = New-Object System.Windows.Automation.PropertyCondition([System.Windows.Automation.AutomationElement]::NameProperty, 'Save')
            $save = $window.FindFirst([System.Windows.Automation.TreeScope]::Descendants, $wanted)
            if ($save -and ($save.Current.IsOffscreen -or -not $save.Current.IsEnabled)) { $save = $null }
        }
        Save-Screen 'first-start'
        Check $save 'Setup did not open'
        Start-Sleep -Seconds 2
        $save.GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern).Invoke()
        $file = Join-Path $home1 'Settings\settings.json'
        for ($i = 0; $i -lt 40 -and -not (Test-Path -LiteralPath $file); $i++) { Start-Sleep -Milliseconds 500 }
        Check (Test-Path -LiteralPath $file) 'Save saved nothing'
        Start-Sleep -Seconds 1
        $keys = @((Get-Content -LiteralPath $file -Raw -Encoding UTF8 | ConvertFrom-Json).apps | ForEach-Object { $_.key })
        Say "      Found: $($keys -join ', ')"
        Check ($keys -contains 'Steam' -and $keys -contains 'SteamVR') 'Steam or SteamVR was not found'
        $log = Get-Content -LiteralPath (Join-Path $home1 'Settings\last-run-log.txt') -Raw
        Check ($log -notmatch 'Could not|went wrong') "Log: $log"
        [void]$app.CloseMainWindow()
        Check ($app.WaitForExit(15000)) 'It did not close'
    } finally {
        Get-App | Stop-Process -Force -ErrorAction SilentlyContinue
        Start-Sleep -Seconds 1
        Remove-Item -LiteralPath $steam, (Join-Path $home1 'Settings') -Recurse -Force -ErrorAction SilentlyContinue
        Move-Item -LiteralPath (Join-Path $base 'settings kept') -Destination (Join-Path $home1 'Settings')
    }
}
Step 'Every desktop icon does its own thing through the program' {
    $kept = [System.IO.File]::ReadAllText((Join-Path $home1 'Settings\settings.json'))
    [System.IO.File]::WriteAllText((Join-Path $home1 'Settings\settings.json'), '{ "version": 4, "modeOrder": ["VR", "Monitor"], "modes": { "VR": { "name": "VR Gaming", "headset": true }, "Monitor": { "name": "Monitor Gaming" } }, "apps": [], "checkUpdates": false }')
    try {
        foreach ($pair in @('Monitor', '--- Monitor Gaming ---'), @('Screen', '--- Back to normal screen ---'), @('Close', '--- Close all apps ---'), @('Quiet', ''), @('InVR', '')) {
            Remove-Item -LiteralPath $note -Force -ErrorAction SilentlyContinue
            $run = Start-Process -FilePath (Join-Path $home1 'RaceMode.exe') -ArgumentList "-Run $($pair[0]) -ErrorFile `"$note`"" -PassThru
            $done = $run.WaitForExit(12000)
            $log = Get-Content -LiteralPath (Join-Path $home1 'Settings\last-run-log.txt') -Raw
            Check (-not (Test-Path -LiteralPath $note)) "$($pair[0]): $(Get-Content -LiteralPath $note -Raw -ErrorAction SilentlyContinue)"
            Check ("$log".Contains($pair[1])) "$($pair[0]) did not do it. Log: $log"
            if (-not $done) { [void]$run.CloseMainWindow(); Check ($run.WaitForExit(15000)) "$($pair[0]): the window did not close" }
            Say "      $($pair[0]): $(if ($done) { 'closed by itself' } else { 'stayed open' })"
        }
    } finally {
        Get-App | Stop-Process -Force -ErrorAction SilentlyContinue
        [System.IO.File]::WriteAllText((Join-Path $home1 'Settings\settings.json'), $kept)
    }
}
Step 'A real screen change: the Start menu is restarted and comes back, and both logs are kept' {
    $settings = Join-Path $home1 'Settings\settings.json'
    $kept = [System.IO.File]::ReadAllText($settings)
    # Which screen settings this PC has, asked of the app itself.
    $ask = Join-Path $base 'ask.ps1'
    Set-Content -LiteralPath $ask -Encoding UTF8 -Value "param([string]`$App) . `$App -NoShow; 'now ' + (Get-CurrentScreen); [RaceDisplay]::Modes() | ForEach-Object { 'mode ' + `$_ }"
    $said = @(& powershell -NoProfile -ExecutionPolicy Bypass -STA -File $ask -App (Join-Path $home1 'RaceMode.ps1'))
    $now = @($said | Where-Object { $_ -like 'now *' })[0] -replace '^now ', ''
    $modes = @($said | Where-Object { $_ -like 'mode *' } | ForEach-Object { $_ -replace '^mode ', '' })
    $other = @($modes | Where-Object { [int]$_.Split(',')[0] -ge 1024 -and $_.Split(',')[0] -ne $now.Split(',')[0] })[0]
    Say "      Now $now, $($modes.Count) to choose from, other: $other"
    Check ($now -and $other) "No other screen setting to try: $($said -join ' / ')"
    function Get-Menu { @(Get-Process -Name 'StartMenuExperienceHost' -ErrorAction SilentlyContinue) }
    function Open-StartMenu { [System.Windows.Forms.SendKeys]::SendWait('^{ESC}'); Start-Sleep -Seconds 4 }
    if (-not (Get-Menu).Count) { Open-StartMenu; [System.Windows.Forms.SendKeys]::SendWait('{ESC}') }
    $hasMenu = (Get-Menu).Count -gt 0
    Say "      Start menu running before: $hasMenu"
    [System.IO.File]::WriteAllText($settings, ('{ "version": 4, "modeOrder": ["VR", "Monitor"], "modes": { "VR": { "name": "VR Gaming", "headset": true, "screen": "' + $other + '" }, "Monitor": { "name": "Monitor Gaming", "screen": "' + $now + '" } }, "apps": [], "checkUpdates": false, "closeAi": false, "closeVr": false }'))
    try {
        foreach ($pair in @('VR', $other), @('Monitor', $now)) {
            $before = @(Get-Menu | ForEach-Object { $_.Id })
            $run = Start-Process -FilePath (Join-Path $home1 'RaceMode.exe') -ArgumentList "-Run $($pair[0]) -ErrorFile `"$note`"" -PassThru
            Check ($run.WaitForExit(60000)) "$($pair[0]): the window stayed open. Log: $(Get-Content -LiteralPath (Join-Path $home1 'Settings\last-run-log.txt') -Raw)"
            $log = Get-Content -LiteralPath (Join-Path $home1 'Settings\last-run-log.txt') -Raw
            Say "      $($pair[0]): $(($log -split '\r?\n' | Where-Object { $_ }) -join ' / ')"
            Check ($log -match '(?m)^\d{4}-\d\d-\d\d \d\d:\d\d:\d\d  Screen: set to ') "$($pair[0]): the screen was not changed"
            if (-not $hasMenu) { continue }
            Check ($log -match 'Start menu: restarted') "$($pair[0]): the Start menu was not restarted"
            Check (-not @(Get-Menu | Where-Object { $before -contains $_.Id }).Count) "$($pair[0]): the old Start menu is still there"
            for ($i = 0; $i -lt 20 -and -not (Get-Menu).Count; $i++) { Start-Sleep -Milliseconds 500 }
            Say "      Start menu back by itself: $((Get-Menu).Count -gt 0)"
            Open-StartMenu
            Save-Screen "start-menu-$($pair[0])"
            [System.Windows.Forms.SendKeys]::SendWait('{ESC}')
            Check ((Get-Menu).Count -gt 0) "$($pair[0]): the Start menu did not come back"
            Start-Sleep -Seconds 1
        }
        $earlier = @(Get-ChildItem -LiteralPath (Join-Path $home1 'Settings\Earlier logs') -File)
        Say "      Kept: $($earlier.Name -join ', ')"
        Check (@($earlier | Where-Object { (Get-Content -LiteralPath $_.FullName -Raw) -like '*--- VR Gaming ---*' }).Count) 'The log of the switch before was not kept'
        Check ($earlier.Count -le 10) "$($earlier.Count) logs were kept"
    } finally {
        Get-App | Stop-Process -Force -ErrorAction SilentlyContinue
        [System.IO.File]::WriteAllText($settings, $kept)
    }
}
Step 'A missing file is explained' {
    $script = Join-Path $home1 'RaceMode.ps1'
    Move-Item -LiteralPath $script -Destination "$script.away"
    try {
        $code = Start-AndWait (Join-Path $home1 'RaceMode.exe') "-ErrorFile `"$note`""
        Check ($code -eq 1 -and (Get-Content -LiteralPath $note -Raw) -like '*Install Race Mode again*') "Code $code"
    } finally { Move-Item -LiteralPath "$script.away" -Destination $script }
}
Step 'Uninstalling removes the app and keeps your settings' {
    # With its window still open.
    Start-Process -FilePath (Join-Path $home1 'RaceMode.exe') -ArgumentList "-ErrorFile `"$note`""
    [void](Wait-Window)
    Start-Sleep -Seconds 6
    # With Quiet PC still on: it has to end first.
    $quiet = Join-Path $home1 'Settings\quiet.json'
    Set-Content -LiteralPath $quiet -Encoding UTF8 -Value ('{ "when": "' + [datetime]::UtcNow.Ticks + '", "notify": false, "apps": [] }')
    # And with triples still in LMU.
    $lmu = Join-Path $base 'lmu\UserData\Config_DX11.ini'
    [void][System.IO.Directory]::CreateDirectory((Split-Path -Parent $lmu))
    $one = "VideoResW=2560`r`nVideoResH=1440`r`nWindowedMode=0`r`nBorderless=1`r`nSubViews=0`r`nViewParams=(0.540, 0.340, 0.600, 15.000, 0.037)`r`nLeftView=(0.540, 0.340, 0.600, 15.000, 0.037)`r`nRightView=(0.540, 0.340, 0.600, 15.000, 0.037)`r`nCustomVidRes=(0, 0)`r`n"
    [System.IO.File]::WriteAllText($lmu, $one.Replace('=2560', '=7680').Replace('SubViews=0', 'SubViews=2'))
    $lines = [ordered]@{}
    foreach ($line in ($one -split '\r\n')) { if ($line) { $lines[$line.Split('=')[0]] = $line.Split('=')[1] } }
    Set-Content -LiteralPath (Join-Path $home1 'Settings\triples.json') -Encoding UTF8 -Value '{ "allow": true, "size": 27, "distance": 60, "angle": 55, "gap": 1 }'
    Set-Content -LiteralPath (Join-Path $home1 'Settings\triples-state.json') -Encoding UTF8 -Value (ConvertTo-Json ([ordered]@{ inPlace = 'triples'; file = $lmu; for = '7680|1440|apart|27|60|55|1'; single = $lines }))
    $code = Start-AndWait (Join-Path $home1 'unins000.exe') '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART'
    # It removes itself last. In the moment Windows is deleting it, looking at it says "Access is denied": then it is still there.
    $there = $true
    for ($i = 0; $i -lt 60 -and $there; $i++) {
        try { $there = Test-Path -LiteralPath (Join-Path $home1 'unins000.exe') -ErrorAction Stop } catch { $there = $true }
        if ($there) { Start-Sleep -Milliseconds 500 }
    }
    Check ($code -eq 0) "Code $code"
    Check (-not (Test-Path -LiteralPath $quiet)) 'Quiet PC was left on'
    Check ([System.IO.File]::ReadAllText($lmu) -ceq $one) 'LMU was left on three screens'
    Check (-not (Get-App)) 'Its window is still open'
    Check (-not (Test-Path -LiteralPath (Join-Path $desk 'VR Gaming.lnk'))) 'Its desktop icons were left behind'
    $left = @(Get-ChildItem -LiteralPath $home1 -Recurse -File | ForEach-Object { $_.FullName.Substring($home1.Length + 1) })
    Check (-not @($left | Where-Object { $_ -notlike 'Settings\*' -and $_ -notlike 'Styles\*5.*' }).Count) "Left behind: $($left -join ', ')"
    foreach ($name in $mine.Keys) { Check (Test-Path -LiteralPath (Join-Path $home1 "Settings\$name")) "$name was deleted" }
}
# What people really do: the released version is open, its button says there is a new one, and they press it.
# On this PC only, github.com is a small web server of our own, which has the new installer as the latest release.
if ($OldSetup) { Step 'The released version sees the update, and its button installs it' {
    Get-App | Stop-Process -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath $note -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath $home1 -Recurse -Force -ErrorAction SilentlyContinue
    $new = $script:setup
    $version = (Split-Path -Leaf $new) -replace '^RaceMode-Setup-|\.exe$', ''
    $script:setup = $OldSetup
    try { Install '' } finally { $script:setup = $new }
    $was = [regex]::Match([System.IO.File]::ReadAllText((Join-Path $home1 'RaceMode.ps1')), "AppVersion = '([^']+)'").Groups[1].Value
    Check ($was -and $was -ne $version) "Installed $was"
    [void][System.IO.Directory]::CreateDirectory((Join-Path $home1 'Settings'))
    $settings = Join-Path $home1 'Settings\settings.json'
    $text = '{ "version": 4, "modeOrder": ["VR", "Monitor", "m12345"], "modes": { "VR": { "name": "VR Gaming", "headset": true, "sim": "iRacing" }, "Monitor": { "name": "Monitor Gaming" }, "m12345": { "name": "League Night", "icon": "flag" } }, "apps": [], "normalMode": "", "checkUpdates": true, "closeAi": false }'
    [System.IO.File]::WriteAllText($settings, $text)
    $shell = New-Object -ComObject WScript.Shell
    $link = $shell.CreateShortcut((Join-Path $desk 'League Night.lnk'))
    $link.TargetPath = Join-Path $home1 'RaceMode.exe'
    $link.Arguments = '-Run m12345'
    $link.WorkingDirectory = $home1
    $link.Save()
    # Pinned to the taskbar and to Start, where Windows made a copy, with the pictures of the old version.
    $pins = [System.IO.Path]::Combine($env:APPDATA, 'Microsoft\Internet Explorer\Quick Launch\User Pinned\TaskBar')
    $picture = @{ 'VR Gaming' = 'Mode headset'; 'Monitor Gaming' = 'Mode monitor'; 'Close All Apps' = 'Close All Apps' }
    # Outside GitHub only the last one, so your own icons are left alone.
    $runs = $(if ($env:GITHUB_ACTIONS) { @{ 'VR Gaming' = 'VR'; 'Monitor Gaming' = 'Monitor'; 'Close All Apps' = 'Close' } } else { @{ 'Close All Apps' = 'Close' } })
    $copies = @()
    foreach ($folder in [Environment]::GetFolderPath('Programs'), $pins) {
        [void][System.IO.Directory]::CreateDirectory($folder)
        foreach ($name in $runs.Keys) {
            $copies += Join-Path $folder "$name.lnk"
            if ($folder -eq $pins -and $env:GITHUB_ACTIONS) { continue }
            $link = $shell.CreateShortcut((Join-Path $folder "$name.lnk"))
            $link.TargetPath = Join-Path $home1 'RaceMode.exe'
            $link.Arguments = "-Run $($runs[$name])"
            $link.WorkingDirectory = $home1
            $link.IconLocation = "$(Join-Path $home1 "Styles\Minimalist\Icons\$($picture[$name]) Minimalist $was.ico"),0"
            $link.Save()
        }
    }
    if ($env:GITHUB_ACTIONS) {
        Set-Pins @($copies | Where-Object { $_ -notlike "$pins\*" })
        foreach ($copy in $copies) { Check (Test-Path -LiteralPath $copy) "Not pinned: $copy" }
        $barBefore = Get-Taskbar '0-before'
    }
    $hosts = Join-Path $env:SystemRoot 'System32\drivers\etc\hosts'
    $hostsKept = [System.IO.File]::ReadAllText($hosts)
    $cert = New-SelfSignedCertificate -DnsName 'github.com', 'api.github.com' -CertStoreLocation 'Cert:\LocalMachine\My'
    $root = New-Object System.Security.Cryptography.X509Certificates.X509Store('Root', 'LocalMachine')
    $root.Open('ReadWrite')
    $root.Add($cert)
    & netsh http add sslcert ipport=0.0.0.0:443 "certhash=$($cert.Thumbprint)" 'appid={6E1F6B0B-6B5C-4E0B-9B37-524143453000}' | Out-Null
    $page = @{ tag_name = "v$version"; draft = $false; prerelease = $false; assets = @(@{
        name = (Split-Path -Leaf $new); size = (Get-Item -LiteralPath $new).Length; digest = "sha256:$((Get-FileHash -LiteralPath $new -Algorithm SHA256).Hash.ToLower())"
        browser_download_url = "https://github.com/mrdduder/race-mode/releases/download/v$version/$(Split-Path -Leaf $new)" }) } | ConvertTo-Json -Depth 4
    $pageFile = Join-Path $base 'latest.json'
    [System.IO.File]::WriteAllText($pageFile, $page)
    $server = Start-Job -ArgumentList $pageFile, $new -ScriptBlock {
        param($pageFile, $file)
        $listener = New-Object System.Net.HttpListener
        $listener.Prefixes.Add('https://+:443/')
        $listener.Start()
        'ready'
        while ($true) {
            $call = $listener.GetContext()
            $asked = "$($call.Request.Url.Host)$($call.Request.Url.AbsolutePath)"
            $asked
            $bytes = [byte[]]@()
            if ($asked -eq 'api.github.com/repos/mrdduder/race-mode/releases/latest') { $bytes = [System.IO.File]::ReadAllBytes($pageFile) }
            elseif ($asked -like 'github.com/mrdduder/race-mode/releases/download/*.exe') { $bytes = [System.IO.File]::ReadAllBytes($file) }
            else { $call.Response.StatusCode = 404 }
            $call.Response.ContentLength64 = $bytes.Length
            try { $call.Response.OutputStream.Write($bytes, 0, $bytes.Length) } catch { }
            $call.Response.Close()
        }
    }
    try {
        for ($i = 0; $i -lt 60 -and @(Receive-Job $server -Keep) -notcontains 'ready'; $i++) { Start-Sleep -Milliseconds 500 }
        [System.IO.File]::AppendAllText($hosts, "`r`n127.0.0.1 github.com`r`n127.0.0.1 api.github.com`r`n")
        & ipconfig /flushdns | Out-Null
        Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes
        Start-Process -FilePath (Join-Path $home1 'RaceMode.exe') -ArgumentList "-ErrorFile `"$note`""
        $app = Wait-Window
        $button = $null
        for ($i = 0; $i -lt 80 -and -not $button; $i++) {
            Start-Sleep -Milliseconds 500
            $app.Refresh()
            $window = [System.Windows.Automation.AutomationElement]::FromHandle($app.MainWindowHandle)
            $button = $window.FindFirst([System.Windows.Automation.TreeScope]::Descendants, (New-Object System.Windows.Automation.PropertyCondition([System.Windows.Automation.AutomationElement]::NameProperty, "Update to $version")))
        }
        Save-Screen 'update-1-seen'
        Check $button "$was did not show the update. Asked: $(@(Receive-Job $server -Keep) -join ', ')"
        $button.GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern).Invoke()
        Start-Sleep -Seconds 2
        Save-Screen 'update-2-pressed'
        $again = Wait-Window $app.Id
        Start-Sleep -Seconds 8
        Save-Screen 'update-3-done'
        $again.Refresh()
        Check (-not $again.HasExited) 'The new version closed by itself'
        Check (-not (Get-Process -Id $app.Id -ErrorAction SilentlyContinue)) 'The old version is still running'
        Check ([System.IO.File]::ReadAllText((Join-Path $home1 'RaceMode.ps1')).Contains("AppVersion = '$version'")) 'The new version was not installed'
        Check ([System.IO.File]::ReadAllText($settings) -ceq $text) 'The settings changed'
        $old = @(Get-ChildItem -LiteralPath (Join-Path $home1 'Styles') -Recurse -File | Where-Object { $_.Name -match " $([regex]::Escape($was))\.(ico|png)$" })
        Check (-not $old.Count) "Icons of $was were left: $($old.Name -join ', ')"
        $icon = ($shell.CreateShortcut((Join-Path $desk 'League Night.lnk')).IconLocation -split ',')[0]
        Check ($icon -like "* $version.ico" -and (Test-Path -LiteralPath $icon)) "The desktop icon has the picture $icon"
        foreach ($copy in $copies) {
            $icon = ($shell.CreateShortcut($copy).IconLocation -split ',')[0]
            Check ($icon -like "*\$($picture[[System.IO.Path]::GetFileNameWithoutExtension($copy)]) Minimalist $version.ico" -and (Test-Path -LiteralPath $icon)) "$copy has the picture $icon"
        }
        $log = Get-Content -LiteralPath (Join-Path $home1 'Settings\last-run-log.txt') -Raw
        Check ($log -like "Race Mode $version,*" -and $log -notmatch 'Could not|went wrong') "Log: $log"
        Check (-not (Test-Path -LiteralPath $note)) "$(Get-Content -LiteralPath $note -Raw -ErrorAction SilentlyContinue)"
        Say "      $was showed the update, and one press made it $version with the same settings"
        [void]$again.CloseMainWindow()
        Check ($again.WaitForExit(15000)) 'It did not close'
        # One click on a mode, a minute after a release that this PC has never heard of: it asks before it starts anything.
        $logFile = Join-Path $home1 'Settings\last-run-log.txt'
        foreach ($name in 'update-known.json', 'update-seen.txt') { Remove-Item -LiteralPath (Join-Path $home1 "Settings\$name") -Force -ErrorAction SilentlyContinue }
        $took = @{}
        foreach ($try in 'nothing new', 'first click', 'second click') {
            [System.IO.File]::WriteAllText($pageFile, "{ `"tag_name`": `"$(if ($try -eq 'nothing new') { "v$version" } else { 'v99.0' })`", `"draft`": false, `"prerelease`": false, `"assets`": [] }")
            Remove-Item -LiteralPath $logFile, (Join-Path $home1 'Settings\lastmode.txt') -Force -ErrorAction SilentlyContinue
            $clock = [System.Diagnostics.Stopwatch]::StartNew()
            $run = Start-Process -FilePath (Join-Path $home1 'RaceMode.exe') -ArgumentList "-Run Monitor -ErrorFile `"$note`"" -PassThru
            $keep = $run.Handle
            $log = ''
            if ($try -ne 'nothing new') {
                while ($clock.Elapsed.TotalSeconds -lt 40 -and $log -notlike '*Race Mode 99.0 is available*' -and $log -notlike '*--- Monitor Gaming ---*') { Start-Sleep -Milliseconds 200; $log = "$(Get-Content -LiteralPath $logFile -Raw -ErrorAction SilentlyContinue)" }
                Start-Sleep -Seconds 3
                Save-Screen "update-$try"
                $log = "$(Get-Content -LiteralPath $logFile -Raw -ErrorAction SilentlyContinue)"
                Check ($log.Contains('Race Mode 99.0 is available') -and -not $log.Contains('--- Monitor Gaming ---')) "${try}: it did not ask before it started. Log: $log"
            }
            Check ($run.WaitForExit(60000)) "${try}: it did not close"
            $took[$try] = $clock.Elapsed.TotalSeconds
            $log = "$(Get-Content -LiteralPath $logFile -Raw)"
            Check ($log.Contains('--- Monitor Gaming ---') -and $log.Contains('READY TO RACE')) "${try}: the mode did not start. Log: $log"
            if ($try -ne 'nothing new') { Check ($took[$try] -gt 14) "${try}: it only waited $([int]$took[$try]) seconds for an answer" }
        }
        Check (-not (Test-Path -LiteralPath $note)) "$(Get-Content -LiteralPath $note -Raw -ErrorAction SilentlyContinue)"
        Say "      After a release: the first click asked before it started, and so did the second. With nothing new one click took $([math]::Round($took['nothing new'], 1)) s"
        Remove-Item -LiteralPath (Join-Path $home1 'Settings\update-known.json') -Force -ErrorAction SilentlyContinue
        [System.IO.File]::WriteAllText($pageFile, $page)
        # The program has the icon of this version, at the size of the desktop.
        $bytes = [System.IO.File]::ReadAllBytes((Join-Path $home1 "Styles\Minimalist\Icons\Race Mode Minimalist $version.ico"))
        $wanted = $null
        for ($n = 0; $n -lt [BitConverter]::ToUInt16($bytes, 4); $n++) {
            if ($bytes[6 + 16 * $n] -ne 32) { continue }
            $memory = New-Object System.IO.MemoryStream(, [byte[]]$bytes[([BitConverter]::ToInt32($bytes, 18 + 16 * $n))..([BitConverter]::ToInt32($bytes, 18 + 16 * $n) + [BitConverter]::ToInt32($bytes, 14 + 16 * $n) - 1)])
            $wanted = New-Object System.Drawing.Bitmap($memory)
        }
        $shown = [System.Drawing.Icon]::ExtractAssociatedIcon((Join-Path $home1 'RaceMode.exe')).ToBitmap()
        $shown.Save((Join-Path $results 'program-icon.png'))
        $wrong = 0
        for ($x = 0; $x -lt 32; $x++) { for ($y = 0; $y -lt 32; $y++) {
            $a = $wanted.GetPixel($x, $y); $b = $shown.GetPixel($x, $y)
            if ($a.A -eq 255 -and ([math]::Abs($a.R - $b.R) + [math]::Abs($a.G - $b.G) + [math]::Abs($a.B - $b.B)) -gt 24) { $wrong++ }
        } }
        Check ($wrong -eq 0) "RaceMode.exe has another icon ($wrong dots differ)"
        # What you see on the taskbar: right after the update, and after every change of style, without a restart.
        if ($env:GITHUB_ACTIONS) {
            Start-Sleep -Seconds 4
            $bar = Get-Taskbar '1-updated'
            $white = Get-Difference $barBefore $bar
            $said = @("updated $white")
            Check ($white -lt 150) "After the update the taskbar shows something else ($white)"          # the icons of this style are the same, so not a white page
            $number = 1
            foreach ($style in 'Neon Night', 'Lap Data', 'Minimalist', 'Timing Tower', 'Telemetry', 'Carbon') {
                $number++
                [System.IO.File]::WriteAllText((Join-Path $home1 'Settings\style.txt'), $style)
                Start-Process -FilePath (Join-Path $home1 'RaceMode.exe') -ArgumentList "-ErrorFile `"$note`""
                $app = Wait-Window
                Start-Sleep -Seconds 8
                [void]$app.CloseMainWindow()
                Check ($app.WaitForExit(15000)) "It did not close in $style"
                Start-Sleep -Seconds 4
                $next = Get-Taskbar "$number-$style"
                $changed = Get-Difference $bar $next
                $said += "$style $changed"
                Check ($changed -gt 600) "The taskbar did not follow the style $style ($($said -join ', '))"
                $bar = $next
            }
            Restart-Explorer
            $after = Get-Difference $bar (Get-Taskbar '8-explorer-restarted')
            Check ($after -lt 150) "After restarting Explorer the taskbar shows something else ($after)"
            Say "      Dots changed on the taskbar: $($said -join ', '), restarted $after"
        }
    } finally {
        [System.IO.File]::WriteAllText($hosts, $hostsKept)
        & ipconfig /flushdns | Out-Null
        Stop-Job $server -ErrorAction SilentlyContinue
        & netsh http delete sslcert ipport=0.0.0.0:443 | Out-Null
        $root.Remove($cert)
        $root.Close()
        Remove-Item -LiteralPath (@($copies) + (Join-Path $desk 'League Night.lnk')) -Force -ErrorAction SilentlyContinue
    }
} }
Get-App | Stop-Process -Force -ErrorAction SilentlyContinue
foreach ($name in 'Race Mode', 'VR Gaming') { Remove-Item -LiteralPath (Join-Path $desk "$name.lnk") -Force -ErrorAction SilentlyContinue }
Copy-Item -LiteralPath $script:setup -Destination $results -ErrorAction SilentlyContinue
Remove-Item -LiteralPath $base -Recurse -Force -ErrorAction SilentlyContinue
Say ''
Say "$(@($lines | Where-Object { $_ -like 'PASS*' }).Count) passed, $($script:failed) failed"
Set-Content -LiteralPath (Join-Path $results 'report.txt') -Value $lines -Encoding UTF8
exit $script:failed
