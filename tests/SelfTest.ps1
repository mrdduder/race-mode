# Race Mode self-test. Run it on Windows with "Run self test.bat".
# It does NOT change your screen, close your apps, or touch your saved settings or shortcuts.
# It loads the app, clicks through it using a temporary settings folder, and opens and
# closes a harmless dummy program that it builds itself.
# Results and pictures of the app are saved in the "results" folder next to this file.

$ErrorActionPreference = 'Stop'
$stApp = Join-Path (Split-Path -Parent $PSScriptRoot) 'RaceMode.ps1'
$stResults = Join-Path $PSScriptRoot 'results'
$stTemp = Join-Path ([System.IO.Path]::GetTempPath()) ('RaceModeSelfTest_' + [guid]::NewGuid().ToString('N'))
$stDummy = Join-Path $stTemp 'dummy\RaceModeDummy.exe'
[void](New-Item -ItemType Directory -Path $stResults -Force)
[void](New-Item -ItemType Directory -Path (Split-Path -Parent $stDummy) -Force)

$stLines = New-Object System.Collections.Generic.List[string]
$stNotes = New-Object System.Collections.Generic.List[string]
$script:stPass = 0
$script:stFail = 0

function Write-Report([string]$Line, [string]$Color = 'Gray') {
    $stLines.Add($Line)
    Write-Host $Line -ForegroundColor $Color
}

function Invoke-Case([string]$Title, $Body) {
    $stNotes.Clear()
    try {
        & $Body
        if ($stNotes.Count) { throw "The app showed a message: $($stNotes -join ' | ')" }
        $script:stPass++
        Write-Report "PASS  $Title" 'Green'
    } catch {
        $script:stFail++
        Write-Report "FAIL  $Title" 'Red'
        Write-Report "      $($_.Exception.Message)" 'Red'
        Write-Report "      $($_.InvocationInfo.PositionMessage -replace '\r?\n', ' ')" 'DarkGray'
    }
}

function Assert-That($Condition, [string]$Why) { if (-not $Condition) { throw $Why } }

Write-Report "Race Mode self-test   $(Get-Date -Format 'yyyy-MM-dd HH:mm')"
Write-Report "Windows $([Environment]::OSVersion.Version)   PowerShell $($PSVersionTable.PSVersion)"
Write-Report ''

$stLoaded = $false
try {
    $stTokens = $null
    $stErrors = $null
    [void][System.Management.Automation.Language.Parser]::ParseFile($stApp, [ref]$stTokens, [ref]$stErrors)
    if ($stErrors) { throw (($stErrors | ForEach-Object { "line $($_.Extent.StartLineNumber): $($_.Message)" }) -join '; ') }
    $script:stPass++
    Write-Report 'PASS  No syntax errors' 'Green'

    # Dot-sourced here, at the top level, so the app's functions can be called below.
    . $stApp -NoShow
    $stLoaded = $true
    $script:stPass++
    Write-Report 'PASS  App loads (screen code compiles, window layout is valid)' 'Green'
} catch {
    $script:stFail++
    Write-Report 'FAIL  The app could not load' 'Red'
    Write-Report "      $($_.Exception.Message)" 'Red'
    Write-Report "      $($_.InvocationInfo.PositionMessage -replace '\r?\n', ' ')" 'DarkGray'
}

if ($stLoaded) {
    # Everything from here uses a temporary settings folder, never your real one.
    $SettingsDir = Join-Path $stTemp 'settings'
    $SettingsFile = Join-Path $SettingsDir 'settings.json'
    $StateFile = Join-Path $SettingsDir 'lastmode.txt'

    # Message boxes would stop the test, so they are collected instead.
    function Show-Note([string]$Text) { $stNotes.Add($Text) }

    function Invoke-Click($Button) {
        $Button.RaiseEvent((New-Object System.Windows.RoutedEventArgs([System.Windows.Controls.Primitives.ButtonBase]::ClickEvent)))
        Update-Ui
    }

    function Get-DummyId {
        $found = @(Get-Process -Name 'RaceModeDummy' -ErrorAction SilentlyContinue)
        if ($found.Count -eq 1) { return $found[0].Id }
        return $null
    }

    function Reset-Screens {
        foreach ($mode in $ModeNames) { $Screens[$mode] = @{ Screen = ''; Scale = ''; Chief = '' } }
    }

    function Select-NoScreenChange {
        foreach ($box in 'VrScreen', 'VrScale', 'MonitorScreen', 'MonitorScale') { $script:Ui[$box].SelectedIndex = 0 }
    }

    function Save-Picture([string]$File) {
        $script:Window.UpdateLayout()
        Wait-Seconds 1
        $visual = $script:Window.Content
        $bitmap = [System.Windows.Media.Imaging.RenderTargetBitmap]::new([int]$visual.ActualWidth, [int]$visual.ActualHeight, 96, 96, [System.Windows.Media.PixelFormats]::Pbgra32)
        $bitmap.Render($visual)
        $png = New-Object System.Windows.Media.Imaging.PngBitmapEncoder
        $png.Frames.Add([System.Windows.Media.Imaging.BitmapFrame]::Create($bitmap))
        $stream = [System.IO.File]::Create($File)
        try { $png.Save($stream) } finally { $stream.Dispose() }
    }

    try {
        Invoke-Case 'Every control and icon is there' {
            $missing = @($script:Ui.Keys | Where-Object { $null -eq $script:Ui[$_] })
            Assert-That ($missing.Count -eq 0) "Missing controls: $($missing -join ', ')"
            foreach ($image in 'VrImage', 'MonitorImage', 'CloseImage') { Assert-That $script:Ui[$image].Source "$image has no picture" }
        }

        Invoke-Case 'Screen settings can be read' {
            $now = Get-CurrentScreen
            Assert-That ($now -match '^\d+,\d+,\d+$') "Unexpected value: $now"
            $list = @([RaceDisplay]::Modes())
            Assert-That ($list.Count -gt 0) 'Windows listed no screen modes'
            $scale = Get-CurrentScale
            Write-Report "      now $(Format-Screen $now), $($list.Count) modes listed"
            if ($scale) { Write-Report "      scaling $scale%" }
            else { Write-Report 'WARN  Scaling could not be read on this PC' 'Yellow' }
        }

        Invoke-Case 'Name matching and safety rules' {
            Assert-That (Test-NameMatch 'GOFast.App' @('GOFast*')) 'A wildcard name did not match'
            Assert-That (-not (Test-NameMatch 'chrome' @('Discord', $null))) 'A wrong name matched'
            Assert-That ((Get-OwnFolder 'Steam' 'D:\Games\Steam\bin\x.exe') -eq 'D:\Games\Steam') 'App folder is wrong'
            Assert-That ($null -eq (Get-OwnFolder 'Steam' 'D:\Games\x.exe')) 'App folder should be empty'
            Assert-That (Get-PickProblem "$env:SystemRoot\System32\notepad.exe") 'A Windows program was allowed'
            Assert-That (Get-PickProblem 'C:\Apps\Update.exe') 'An updater was allowed'
            Assert-That (Get-PickProblem 'C:\Apps\unins000.exe') 'An uninstaller was allowed'
            Assert-That (Get-PickProblem 'C:\Apps\acs.exe') 'A game was allowed'
            Assert-That (Get-PickProblem 'C:\Apps\notes.txt') 'A non-program was allowed'
            Assert-That (-not (Get-PickProblem 'C:\Apps\MyTool.exe')) 'A normal app was refused'
        }

        Invoke-Case 'Updated apps are followed to their new folder' {
            $folder = Join-Path $stTemp 'updating'
            foreach ($version in 'app-1.0', 'app-2.0') {
                [void](New-Item -ItemType Directory -Path (Join-Path $folder $version) -Force)
                Set-Content -LiteralPath (Join-Path $folder "$version\Tool.exe") -Value 'x'
                Start-Sleep -Milliseconds 300
            }
            $found = Resolve-AppPath (Join-Path $folder 'app-1.0\Tool.exe')
            Assert-That ($found -like '*app-2.0*') "Got: $found"
            $found = Find-ExeIn $folder @('Tool.exe')
            Assert-That ($found -like '*app-2.0*') "Search got: $found"
        }

        Invoke-Case 'The app list is safe' {
            foreach ($key in $Catalog.Keys) {
                $known = $Catalog[$key]
                Assert-That $known.Label "$key has no name"
                Assert-That (@($known.Processes).Count -gt 0) "$key has no process name"
                Assert-That (@($known.Start).Count -eq 4) "$key has no starting switches"
                foreach ($name in @($known.Processes) + @($known.CloseAlso)) {
                    if (-not $name) { continue }
                    Assert-That ($name.Replace('*', '').Length -ge 3) "$key would match too much: $name"
                    $bad = @($GameProcesses + $BlockedNames | Where-Object { $_ -like $name })
                    Assert-That ($bad.Count -eq 0) "$key could close $($bad -join ', ')"
                }
                foreach ($file in $known.Exe) { Assert-That ($file -notmatch $HelperNames) "$key can never be found: $file" }
            }
            Write-Report "      $($Catalog.Count) known apps checked"
        }

        Invoke-Case 'Apps are found through shortcuts and the installed list, on any folder' {
            $base = Join-Path $stTemp 'anywhere'
            $made = @{}
            foreach ($file in 'Moza\MOZA Pit House.exe', 'Other\pithouse-host.exe', 'Other\launcher.exe', 'Tuner\sc-tuner.exe',
                              'Philips\SmartControl.exe', 'Heusinkveld\SmartControl.exe') {
                $full = Join-Path $base $file
                [void](New-Item -ItemType Directory -Path (Split-Path -Parent $full) -Force)
                Set-Content -LiteralPath $full -Value 'x'
                $made[$file] = $full
            }
            function New-Link($Name, $Target) { New-Object PSObject -Property @{ Name = $Name; Target = $Target } }
            try {
                $script:ShortcutList = @(New-Link 'Anything' $made['Moza\MOZA Pit House.exe'])
                Assert-That ((Find-Shortcut 'Moza') -eq $made['Moza\MOZA Pit House.exe']) 'Not found by file name'
                $script:ShortcutList = @(New-Link 'MOZA Pit House' $made['Other\pithouse-host.exe'])
                Assert-That ((Find-Shortcut 'Moza') -eq $made['Other\pithouse-host.exe']) 'Not found by shortcut title'
                $script:ShortcutList = @((New-Link 'MOZA Pit House' $made['Other\launcher.exe']),
                                         (New-Link 'Uninstall MOZA Pit House' $made['Other\pithouse-host.exe']),
                                         (New-Link 'MOZA Pit House' "$env:SystemRoot\System32\notepad.exe"))
                Assert-That ($null -eq (Find-Shortcut 'Moza')) 'A wrong shortcut was accepted'
                $script:InstallRecords = @(New-Object PSObject -Property @{ Name = 'Simucube Tuner 3.0'; Folder = (Join-Path $base 'Tuner'); Icon = '' })
                Assert-That ((Find-Registered 'Simucube') -like '*\Tuner\sc-tuner.exe') 'Not found in the installed list'
                Assert-That (-not (Test-Candidate 'Heusinkveld' $made['Philips\SmartControl.exe'])) 'Another maker''s app was accepted'
                Assert-That (Test-Candidate 'Heusinkveld' $made['Heusinkveld\SmartControl.exe']) 'The right app was refused'
                $script:PortableRoots = @($base)
                Assert-That ((Find-Portable 'Heusinkveld') -like '*\Heusinkveld\SmartControl.exe') 'An unzipped app was not found'
                Assert-That ($null -eq (Find-Portable 'Moza')) 'An installed app was searched for as unzipped'
            } finally { Reset-Search }
        }

        Invoke-Case 'Looking for installed apps' {
            Reset-Search
            $clock = [System.Diagnostics.Stopwatch]::StartNew()
            foreach ($key in $Catalog.Keys) {
                if ($Catalog[$key].Manual) { continue }
                $entry = Find-KnownApp $key
                if ($entry) { Write-Report "      found      $($entry.Label)   $($entry.Path)" }
                else { Write-Report "      not found  $($Catalog[$key].Label)" }
            }
            $seconds = [math]::Round($clock.Elapsed.TotalSeconds, 1)
            Write-Report "      searched this PC in $seconds seconds"
            if ($seconds -gt 20) { Write-Report 'WARN  Searching for apps is slow on this PC' 'Yellow' }
        }

        Invoke-Case 'Closing never includes Windows, games or itself (dry run, nothing is closed)' {
            $Apps.Clear()
            foreach ($key in $Catalog.Keys) {
                $entry = Find-KnownApp $key
                if (-not $entry) { $entry = New-AppEntry $key '' }
                $Apps[$key] = $entry
            }
            $script:Closing = @($Apps.Keys)
            $would = @(Get-RigProcesses)
            foreach ($proc in $would) {
                $file = $proc.Path
                Assert-That ($proc.Id -ne $PID) 'The list includes Race Mode itself'
                Assert-That (-not ($file -and $file.StartsWith("$env:SystemRoot\", [StringComparison]::OrdinalIgnoreCase))) "The list includes a Windows program: $file"
                Assert-That ($GameProcesses -notcontains $proc.ProcessName) "The list includes a game: $($proc.ProcessName)"
            }
            if ($would.Count) { Write-Report "      with every known app listed it would close: $(($would.ProcessName | Sort-Object -Unique) -join ', ')" }
            $Apps.Clear()
        }

        Invoke-Case 'Dummy program builds' {
            Add-Type -TypeDefinition 'public static class RaceModeDummy { public static void Main() { System.Threading.Thread.Sleep(180000); } }' -OutputAssembly $stDummy -OutputType WindowsApplication
            Assert-That (Test-Path -LiteralPath $stDummy) 'No program was created'
        }

        Invoke-Case 'Window opens' {
            $script:Started = $true          # the first-run steps are tested one by one below
            $script:Window.Show()
            Update-Ui
            Assert-That $script:Window.IsVisible 'The window is not visible'
        }

        Invoke-Case 'First run suggests apps, opens Setup and saves nothing' {
            Import-Settings
            Update-Cards
            Assert-That (-not $script:Configured) 'It should not count as set up yet'
            Invoke-Click $script:Ui.VrCard
            Assert-That ($script:Ui.SetupPage.Visibility -eq 'Visible') 'A mode button did not open Setup'
            Assert-That ($script:Ui.AppList.Children.Count -eq $script:AppOrder.Count) 'The rows do not match the apps'
            Invoke-Click $script:Ui.CancelButton
            Assert-That ($script:Ui.HomePage.Visibility -eq 'Visible') 'Cancel did not go back'
            Assert-That (-not (Test-Path -LiteralPath $SettingsFile)) 'Settings were saved too early'
        }

        Invoke-Case 'The "Can''t find one?" screen lists, searches and goes back' {
            foreach ($key in @($Catalog.Keys | Where-Object { $Catalog[$_].Exe })) {
                Assert-That (Get-UsualPlace $key) "$key has no usual place"
                Assert-That (Get-BrowseFolder $key) "$key has no folder to browse"
            }
            Clear-Settings
            Open-Setup
            Invoke-Click $script:Ui.HelpButton
            Assert-That ($script:Ui.FindPage.Visibility -eq 'Visible') 'The screen did not open'
            $all = @($Catalog.Keys | Where-Object { $Catalog[$_].Exe }).Count
            Assert-That ($script:Ui.FindList.Children.Count -eq $all) 'Apps are missing from the screen'
            $script:Ui.SearchBox.Text = 'moza'
            Update-Ui
            $shown = @($script:Ui.FindList.Children | Where-Object { $_.Visibility -eq 'Visible' })
            Assert-That ($shown.Count -eq 1) "Search showed $($shown.Count) apps"
            $script:Ui.SearchBox.Text = ''
            Update-Ui
            Save-Picture (Join-Path $stResults 'find.png')
            Invoke-Click $script:Ui.BackButton
            Assert-That ($script:Ui.SetupPage.Visibility -eq 'Visible') 'Back did not return to Setup'
            Invoke-Click $script:Ui.CancelButton
        }

        Invoke-Case 'Saving with an empty app list' {
            Invoke-Click $script:Ui.SetupButton
            $script:Ui.AppList.Children.Clear()
            Select-NoScreenChange
            Invoke-Click $script:Ui.SaveButton
            Assert-That (Test-Path -LiteralPath $SettingsFile) 'No settings file'
            Assert-That $script:Configured 'Not set up after saving'
            Assert-That ($script:AppOrder.Count -eq 0) "Expected no apps, got $($script:AppOrder.Count)"
        }

        Invoke-Case 'Saving and reloading apps and choices' {
            Invoke-Click $script:Ui.SetupButton
            Add-AppRow 'my_dummy' (New-CustomEntry 'Dummy' $stDummy)
            Add-AppRow 'SteamVR' (New-AppEntry 'SteamVR' '')
            Select-NoScreenChange
            $script:Ui.VrChief.SelectedIndex = 1
            $script:Ui.AppList.Children[0].FindName('Monitor').IsChecked = $false
            Invoke-Click $script:Ui.SaveButton
            Assert-That (($script:AppOrder -join ',') -eq 'my_dummy,SteamVR') "Apps: $($script:AppOrder -join ',')"
            Assert-That ($Screens['VR'].Chief -eq 'IRACING') "CrewChief choice: $($Screens['VR'].Chief)"
            Assert-That ($Screens['VR'].Screen -eq '') 'Screen choice changed'
            Assert-That ($Apps['my_dummy'].Path -eq $stDummy) 'The path changed'
            Assert-That ($Apps['my_dummy'].Label -eq 'Dummy') 'The name changed'
            Assert-That ($Apps['my_dummy'].OnVR -and -not $Apps['my_dummy'].OnMonitor) 'Switches were not kept'
        }

        Invoke-Case 'Remove and Cancel' {
            Invoke-Click $script:Ui.SetupButton
            Invoke-Click ($script:Ui.AppList.Children[0].FindName('Remove'))
            Assert-That ($script:Ui.AppList.Children.Count -eq 1) 'Remove did not remove the row'
            Invoke-Click $script:Ui.CancelButton
            Assert-That ($script:AppOrder.Count -eq 2) 'Cancel still changed the list'
        }

        Invoke-Case 'A damaged settings file is handled' {
            foreach ($content in '{ not json', '{}', '') {
                Set-Content -LiteralPath $SettingsFile -Value $content
                Import-Settings
                Assert-That (-not $script:Configured) "Accepted a damaged file: '$content'"
            }
            Remove-Item -LiteralPath $SettingsFile -Force
        }

        if (Get-Process -Name $GameProcesses -ErrorAction SilentlyContinue) {
            Write-Report 'WARN  A game is running, so the open and close test was skipped' 'Yellow'
        } else {
            Invoke-Case 'Buttons open, close and reopen the dummy program' {
                $Apps.Clear()
                $Apps['my_dummy'] = New-CustomEntry 'Dummy' $stDummy
                $script:AppOrder = @('my_dummy')
                Reset-Screens
                $script:Configured = $true
                Set-LastMode ''
                $script:Closing = @('my_dummy')
                $others = @(Get-RigProcesses | Where-Object { $_.ProcessName -ne 'RaceModeDummy' })
                Assert-That ($others.Count -eq 0) 'Stopped for safety: other programs matched the dummy'

                Invoke-Click $script:Ui.VrCard
                $first = Get-DummyId
                Assert-That $first 'VR Gaming did not open it'
                Assert-That ($script:Problems -eq 0) 'VR Gaming reported a problem'
                Assert-That ((Get-LastMode) -eq 'VR') 'VR was not remembered'
                Assert-That ($script:Ui.VrBadge.Visibility -eq 'Visible') 'VR badge is missing'

                Invoke-Click $script:Ui.VrCard
                Assert-That ((Get-DummyId) -eq $first) 'Pressing the same mode restarted it'

                Invoke-Click $script:Ui.MonitorCard
                $second = Get-DummyId
                Assert-That $second 'Monitor Gaming did not reopen it'
                Assert-That ($second -ne $first) 'Monitor Gaming did not close it first'

                Stop-Process -Id $second -Force
                Wait-Seconds 1
                Invoke-Click $script:Ui.MonitorCard
                Assert-That (Get-DummyId) 'A missing app was not reopened'

                Invoke-Click $script:Ui.CloseCard
                Assert-That (-not (Get-Process -Name 'RaceModeDummy' -ErrorAction SilentlyContinue)) 'Close All Apps did not close it'

                Invoke-Click $script:Ui.CheckButton
                Assert-That ($script:Ui.LogBox.Text -cnotmatch 'ERROR:') 'The app log shows an error'
            }
        }

        Write-Report ''
        Write-Report 'App log:'
        foreach ($line in ($script:Ui.LogBox.Text -split '\r?\n')) { if ($line) { Write-Report "      $line" 'DarkGray' } }
        Write-Report ''

        Invoke-Case 'Pictures of both screens' {
            $Apps.Clear()
            $script:AppOrder = @('Steam', 'SteamVR', 'SimHub', 'Chief', 'RaceLab', 'Paints', 'Discord', 'Chrome')
            foreach ($key in $script:AppOrder) {
                $file = $stDummy
                if ($key -eq 'SteamVR') { $file = '' }
                $Apps[$key] = New-AppEntry $key $file
            }
            Reset-Screens
            $Screens['Monitor'].Screen = Get-CurrentScreen
            $script:Configured = $true
            Set-LastMode 'VR'
            $script:Ui.LogBox.Clear()
            $script:Ui.StatusText.Text = 'Pick a mode'
            Update-Cards
            Save-Picture (Join-Path $stResults 'main.png')
            Open-Setup
            Save-Picture (Join-Path $stResults 'setup.png')
            Close-Setup
        }
    } finally {
        Get-Process -Name 'RaceModeDummy' -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
        $script:Busy = $false
        try { $script:Window.Close() } catch { }
        Start-Sleep -Milliseconds 500
        Remove-Item -LiteralPath $stTemp -Recurse -Force -ErrorAction SilentlyContinue
    }
}

Write-Report ''
$stColor = 'Green'
if ($script:stFail) { $stColor = 'Red' }
Write-Report "$($script:stPass) passed, $($script:stFail) failed" $stColor
Set-Content -LiteralPath (Join-Path $stResults 'report.txt') -Value $stLines -Encoding UTF8
exit $script:stFail
