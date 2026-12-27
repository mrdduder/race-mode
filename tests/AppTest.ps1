# Tests the real app on Windows: builds it, installs it over an older version, opens it, updates it while
# it is open, and removes it again. Meant for GitHub. It uses folders of its own and never your Race Mode.
param([Parameter(Mandatory)][string]$OldZip)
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
Step 'A missing file is explained' {
    $script = Join-Path $home1 'RaceMode.ps1'
    Move-Item -LiteralPath $script -Destination "$script.away"
    try {
        $code = Start-AndWait (Join-Path $home1 'RaceMode.exe') "-ErrorFile `"$note`""
        Check ($code -eq 1 -and (Get-Content -LiteralPath $note -Raw) -like '*Install Race Mode again*') "Code $code"
    } finally { Move-Item -LiteralPath "$script.away" -Destination $script }
}
Step 'Uninstalling removes the app and keeps your settings' {
    $code = Start-AndWait (Join-Path $home1 'unins000.exe') '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART'
    for ($i = 0; $i -lt 60 -and (Test-Path -LiteralPath (Join-Path $home1 'unins000.exe')); $i++)      # it removes itself last
        { Start-Sleep -Milliseconds 500 }
    Check ($code -eq 0) "Code $code"
    $left = @(Get-ChildItem -LiteralPath $home1 -Recurse -File | ForEach-Object { $_.FullName.Substring($home1.Length + 1) })
    Check (-not @($left | Where-Object { $_ -notlike 'Settings\*' -and $_ -notlike 'Styles\*4.8*' }).Count) "Left behind: $($left -join ', ')"
    foreach ($name in $mine.Keys) { Check (Test-Path -LiteralPath (Join-Path $home1 "Settings\$name")) "$name was deleted" }
}
Get-App | Stop-Process -Force -ErrorAction SilentlyContinue
foreach ($name in 'Race Mode', 'VR Gaming') { Remove-Item -LiteralPath (Join-Path $desk "$name.lnk") -Force -ErrorAction SilentlyContinue }
Copy-Item -LiteralPath $script:setup -Destination $results -ErrorAction SilentlyContinue
Remove-Item -LiteralPath $base -Recurse -Force -ErrorAction SilentlyContinue
Say ''
Say "$(@($lines | Where-Object { $_ -like 'PASS*' }).Count) passed, $($script:failed) failed"
Set-Content -LiteralPath (Join-Path $results 'report.txt') -Value $lines -Encoding UTF8
exit $script:failed
