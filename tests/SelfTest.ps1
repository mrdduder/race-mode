# Race Mode self-test. Run it on Windows with "Run self test.bat".
# It does NOT change your screen, close your apps, or touch your saved settings or shortcuts.
# It loads the app, clicks through it using a temporary settings folder, and opens and
# closes a harmless dummy program that it builds itself.
# Results and pictures of the app are saved in the "results" folder next to this file.

param([string]$StyleName = 'Minimalist')     # which style to test

$ErrorActionPreference = 'Stop'
$stStyle = $StyleName
$stApp = Join-Path (Split-Path -Parent $PSScriptRoot) 'RaceMode.ps1'
$stResults = Join-Path $PSScriptRoot "results\$stStyle"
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

# On GitHub two PCs share one style: 'clicks' does the random clicks only, with what they need.
$stPart = "$env:RACEMODE_PART"
$stOnly = "$env:RACEMODE_ONLY"        # only the cases whose title matches this, to look into one of them quickly
function Invoke-Case([string]$Title, $Body) {
    if ($stOnly -and $Title -notmatch $stOnly) { return }
    if ($stPart -eq 'clicks' -and $Title -notmatch '^(No syntax|The app loads|Every control|Dummy program|Window opens|Random clicks)') { return }
    $stNotes.Clear()
    $script:stCrashes = @()
    try {
        & $Body
        if ($stNotes.Count) { throw "The app showed a message: $($stNotes -join ' | ')" }
        if ($script:stCrashes.Count) { throw "The app hit an error: $($script:stCrashes -join ' | ')" }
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

Write-Report "Race Mode self-test, $stStyle style   $(Get-Date -Format 'yyyy-MM-dd HH:mm')"
Write-Report "Windows $([Environment]::OSVersion.Version)   PowerShell $($PSVersionTable.PSVersion)"
Write-Report ''

$stLoaded = $false
try {
    $stTokens = $null
    $stErrors = $null
    $stFiles = @($stApp) + @(Get-ChildItem -LiteralPath (Join-Path (Split-Path -Parent $stApp) 'Styles') -Recurse -Filter 'style.ps1' | ForEach-Object { $_.FullName })
    foreach ($stFile in $stFiles) {
        [void][System.Management.Automation.Language.Parser]::ParseFile($stFile, [ref]$stTokens, [ref]$stErrors)
        if ($stErrors) { throw (($stErrors | ForEach-Object { "$stFile line $($_.Extent.StartLineNumber): $($_.Message)" }) -join '; ') }
    }
    $script:stPass++
    Write-Report 'PASS  No syntax errors' 'Green'

    # Dot-sourced here, at the top level, so the app's functions can be called below.
    . $stApp -NoShow -StyleName $stStyle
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
    # The test must never close the AI apps on the PC it runs on, so the real closer is put
    # aside and replaced by one that only counts. The AI test below uses the real one on stand-ins.
    $stRealStopAi = ${function:Stop-AiApps}
    $script:stAiCalls = 0
    function Stop-AiApps { $script:stAiCalls++ }
    # The question Close All asks would stop the test, so it is answered from here.
    $script:stAsked = 0
    $script:stChoice = 'Close'
    $stRealChoice = ${function:Read-CloseChoice}
    function Read-CloseChoice { $script:stAsked++; return $script:stChoice }
    $stRealStopVr = ${function:Stop-VrApps}
    $script:stVrCalls = New-Object System.Collections.Generic.List[string]
    function Stop-VrApps([string]$Column, $Open) { $script:stVrCalls.Add($Column) }

    # Everything from here uses a temporary settings folder, never your real one.
    $stDefaultDir = $SettingsDir
    $OtherSettingsDirs = @((Join-Path $stTemp 'old-documents'), (Join-Path $stTemp 'old-appdata'))
    $SettingsDir = Join-Path $stTemp 'settings'
    $SettingsFile = Join-Path $SettingsDir 'settings.json'
    $StateFile = Join-Path $SettingsDir 'lastmode.txt'

    # Your own desktop, taskbar and notifications are never touched: stand-ins take their place.
    $stDesk = Join-Path $stTemp 'my desk'
    $stPins = Join-Path $stTemp 'my pins'
    [void](New-Item -ItemType Directory -Path $stDesk, $stPins -Force)
    $stStart = Join-Path $stTemp 'my start'
    [void](New-Item -ItemType Directory -Path $stStart -Force)
    Set-Item function:Get-RealPlaces ${function:Get-ShortcutPlaces}
    function Get-ShortcutPlaces { $stDesk; $stPins; $stStart }
    $script:stDnd = $QuietOff
    function Get-DoNotDisturb { return $script:stDnd }
    function Set-DoNotDisturb([string]$Id) { $script:stDnd = $Id; return $true }
    $QuietRunOnce = "HKCU:\Software\RaceModeTest-$PID"
    # Nor is your Start menu.
    $stRealStartMenu = ${function:Get-StartMenu}
    function Get-StartMenu { return @() }

    # Nor are your speakers, your sims and their files.
    $stSoundAll = @(@{ Part = 'Out'; Id = 'spk'; Name = 'Desk speakers' }, @{ Part = 'Out'; Id = 'spk2'; Name = 'Other speakers' }, @{ Part = 'Out'; Id = 'hmd'; Name = 'Headset speakers' }, @{ Part = 'In'; Id = 'mic'; Name = 'Desk microphone' }, @{ Part = 'In'; Id = 'hmdmic'; Name = 'Headset microphone' })
    $script:stSoundList = $stSoundAll
    $script:stSoundNow = @{ Out = @('spk', 'spk', 'spk'); In = @('mic', 'mic', 'mic') }
    $script:stSoundSet = New-Object System.Collections.Generic.List[string]
    $stRealSound = @{}
    foreach ($name in 'Read-SoundDevices', 'Read-SoundRole') { $stRealSound[$name] = (Get-Item "function:$name").ScriptBlock }
    function Read-SoundDevices([string]$Part) { return @($script:stSoundList | Where-Object { $_.Part -eq $Part } | ForEach-Object { "$($_.Id)`t$($_.Name)" }) }
    function Read-SoundRole([string]$Part, [int]$Role) { return $script:stSoundNow[$Part][$Role] }
    function Write-SoundRole([string]$Id, [int]$Role) { $script:stSoundSet.Add("$Id $Role"); $script:stSoundNow[$(if ($Id -like '*mic') { 'In' } else { 'Out' })][$Role] = $Id; return 0 }
    $script:stSimSent = @()
    function Open-SimTarget([string]$Target) { $script:stSimSent += $Target }
    function Get-SimGfxDocuments { return (Join-Path $stTemp 'my documents') }
    # Windows' own boxes for files and questions would stop the test.
    $script:stPlace = ''
    $script:stYes = $false
    function Read-SavePlace([string]$Title, [string]$Name) { return $script:stPlace }
    function Read-OpenPlace { return $script:stPlace }
    function Read-YesNo([string]$Text) { return $script:stYes }
    function Read-ShareChoice { return $script:DraftOrder[0] }
    function Read-LmuIniPlace { return $script:stPlace }
    function Read-IrIniPlace { return $script:stIrPlace }
    $script:stIrPlace = ''
    # An iRacing window that is open on this PC is left alone.
    function Get-IrWindow { return @($script:stIrWindow) }
    $script:stIrWindow = @()
    $script:stHelped = 0
    function Show-TriplesHelp { $script:stHelped++ }
    # The guide opens nothing, no screen is moved, and an LMU that is open on this PC is left alone.
    $script:stGuided = @()
    function Show-TriplesGuide([string]$Tab = 'Choose') { $script:stGuided += $Tab }
    function Show-AskBox { $script:stGuided += 'Ask' }
    $script:stCopied = ''
    function Copy-HelpText([string]$Text) { $script:stCopied = $Text; return (-not $script:stNoCopy) }
    $script:stNoCopy = $false
    $script:stOpened = @()
    function Open-GuideTarget([string]$Target) { $script:stOpened += $Target }
    $script:stBar = $false
    $stRealBar = (Get-Item 'function:Test-BarHidden').ScriptBlock
    function Test-BarHidden { return $script:stBar }
    function Set-BarHidden([bool]$Hide) { $script:stBar = $Hide }
    $script:stKeep = $true
    function Read-KeepScreens { return $script:stKeep }
    $script:stUpdateNow = $false
    $script:stUpdateAsked = @()
    function Read-UpdateAsk($Info, [string]$Mode) { $script:stUpdateAsked += "$($Info.Version) $Mode"; return $script:stUpdateNow }
    function Show-FovBox { $script:stGuided += 'Fov' }
    $stRealAlign = (Get-Item 'function:Show-Alignment').ScriptBlock
    function Show-Alignment { return '' }
    $script:stWizard = $false
    function Read-Wizard { return $script:stWizard }
    function Read-TriplesCheck { return '' }
    $script:stLineUp = $null
    function Read-LineUp($List, $Ids) { if ($script:stLineUp) { return (& $script:stLineUp $Ids) }; return @{ Ids = $Ids; Go = $false; Keep = $true } }
    $script:stPlaced = @()
    function Set-ScreenPlaces($Places) { $script:stPlaced += , @($Places); return 0 }
    $script:stSwitchedOn = @()
    function Switch-LineUpScreens([string[]]$On, [string[]]$Off = @()) { $script:stSwitchedOn += "on $($On -join ' ') off $($Off -join ' ')"; return @(Get-ScreenList) }
    $stRealLmu = @{}
    foreach ($name in 'Get-LmuProcess', 'Get-LmuWindow', 'Remove-LmuFrame', 'Move-LmuWindow') { $stRealLmu[$name] = (Get-Item "function:$name").ScriptBlock }
    function Get-LmuProcess { return @($script:stLmuOpen) }
    $stRealLmu['Get-LmuAge'] = ${function:Get-LmuAge}
    $script:stLmuAge = 1000
    function Get-LmuAge { if (@(Get-LmuProcess).Count) { return $script:stLmuAge } }
    # A pretend window of LMU, given by what is inside its edges. A border adds 8 on the sides and 31 on top.
    function New-FakeLmu([int]$X, [int]$Y, [int]$Width, [int]$Height, [bool]$Framed = $true) {
        $edge, $bar = $(if ($Framed) { 8, 31 } else { 0, 0 })
        return @{ Window = 5; X = $X - $edge; Y = $Y - $bar; Width = $Width + 2 * $edge; Height = $Height + $bar + $edge; Framed = $Framed; In = @{ X = $X; Y = $Y; Width = $Width; Height = $Height } }
    }
    $script:stLmuOpen = @()
    # Nor are your other sims.
    foreach ($name in 'Get-StretchProcess', 'Get-StretchWindow', 'Test-GameFullScreen') { $stRealLmu[$name] = (Get-Item "function:$name").ScriptBlock }
    $script:stSimOpen = @()
    function Get-StretchProcess([string]$Id) { $names = @(Get-StretchSims $Id | ForEach-Object { Get-SimGames $_ }); return @($script:stSimOpen | Where-Object { $names -contains $_.ProcessName }) }
    $script:stFull = $false
    function Test-GameFullScreen { return $script:stFull }
    # Your own LMU and iRacing are never looked for or changed.
    $script:LmuFolderOverride = Join-Path $stTemp 'no lmu'
    $script:IrFolderOverride = Join-Path $stTemp 'no iracing'

    # Message boxes would stop the test, so they are collected instead.
    function Show-Note([string]$Text) { $stNotes.Add($Text) }
    # The app catches its own errors and only logs them, so they are noted here for Invoke-Case.
    $stRealProblem = ${function:Write-Problem}
    function Write-Problem([string]$Text) {
        if ($Text -like 'ERROR:*') { $script:stCrashes += $Text }
        & $stRealProblem $Text
    }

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
        $Screens.Clear()
        $script:ModeNames = @('VR', 'Monitor')
        $Screens['VR'] = New-Mode 'VR Gaming' 'headset'
        $Screens['Monitor'] = New-Mode 'Monitor Gaming' 'monitor'
        $script:NormalMode = ''
        $script:ScreenControl = $false      # so no test ever switches a real screen
        $script:ScreenOrder = @()
    }

    # Pretend screens, to try the choices without switching anything.
    function New-FakeScreens([int]$Count) {
        foreach ($n in 1..$Count) {
            $label = "Screen $n"
            if ($n -eq 1) { $label = 'Main' }
            New-Object PSObject -Property @{ Id = "test-screen-$n"; Name = "Test $n"; Number = $n; Label = $label; Active = $true
                Main = ($n -eq 1); Shared = $false; X = 0; Y = 0; Width = 1920; Height = 1080 }
        }
    }

    # Three screens side by side, the main one in the middle.
    function New-FakeRow([bool]$SidesOn = $true) {
        foreach ($n in 1..3) {
            $on = ($n -eq 1 -or $SidesOn)
            New-Object PSObject -Property @{ Id = "test-screen-$n"; Name = "Test $n"; Number = $n; Label = $(if ($n -eq 1) { 'Main' } else { "Screen $n" }); Active = $on
                Main = ($n -eq 1); Shared = $false; X = $(if ($on) { (0, -2560, 2560)[$n - 1] } else { 0 }); Y = 0; Width = $(if ($on) { 2560 } else { 0 }); Height = $(if ($on) { 1440 } else { 0 }) }
        }
    }

    function Select-NoScreenChange {
        foreach ($id in $script:DraftOrder) { $script:Drafts[$id].Screen = ''; $script:Drafts[$id].Scale = '' }
        foreach ($box in 'ModeScreen', 'ModeScale') { $script:Ui[$box].SelectedIndex = 0 }
    }

    # The button of a mode on the main screen.
    function Get-ModeCard([string]$Id) {
        Build-ModeList
        return @($script:Ui.ModeList.Children | Where-Object { $_.Uid -eq $Id })[0]
    }

    # Ends a test program and waits until it is really gone, which can take a while on a busy PC.
    function Stop-Dummy([string]$Name) {
        for ($i = 0; $i -lt 60; $i++) {
            $left = @(Get-Process -Name $Name -ErrorAction SilentlyContinue)
            if (-not $left.Count) { break }
            $left | Stop-Process -Force -ErrorAction SilentlyContinue
            Start-Sleep -Milliseconds 250
        }
        Start-Sleep -Milliseconds 250
    }

    # Words that do not fit where they are shown: ended with dots, or cut by the edge of their space.
    function Get-CutText($Element) {
        if ($Element -is [System.Windows.UIElement] -and $Element.Visibility -ne 'Visible') { return }
        # A button whose style draws its shape in code, missed out there.
        if ($Element -is [System.Windows.Controls.Button] -and $Element.Template -and $Element.ActualHeight -gt 24) {
            $face = $Element.Template.FindName('Face', $Element)
            if ($face -is [System.Windows.Shapes.Path] -and -not $face.Data) { "button '$(if ($Element.Name) { $Element.Name } else { $Element.Content })' has no shape" }
            $root = $Element.Template.FindName('Root', $Element)
            if ((Get-Command Enable-Round -ErrorAction SilentlyContinue) -and $root -is [System.Windows.Controls.Border] -and $root.CornerRadius.TopLeft -gt 6 -and
                $root.CornerRadius.TopLeft -lt $root.ActualHeight / 2 - 1) { "button '$(if ($Element.Name) { $Element.Name } else { $Element.Content })' is not round" }
        }
        if ($Element -is [System.Windows.Controls.TextBlock]) {
            if (-not $Element.Text -or $Element.ActualWidth -lt 1) { return }
            $copy = New-Object System.Windows.Controls.TextBlock
            foreach ($name in 'FontFamily', 'FontSize', 'FontWeight', 'FontStyle', 'FontStretch', 'LineHeight', 'Padding', 'TextWrapping', 'Text') { $copy.$name = $Element.$name }
            [System.Windows.Media.TextOptions]::SetTextFormattingMode($copy, [System.Windows.Media.TextOptions]::GetTextFormattingMode($Element))
            $wide = [double]::PositiveInfinity
            if ("$($Element.TextWrapping)" -ne 'NoWrap') { $wide = $Element.ActualWidth + 0.5 }
            $copy.Measure((New-Object System.Windows.Size($wide, [double]::PositiveInfinity)))
            $need = $copy.DesiredSize
            $spare = $(if ("$($Element.TextTrimming)" -eq 'None') { 2.5 } else { 1 })      # with dots, one pixel short already shows them
            if ($need.Width -gt $Element.ActualWidth + $spare -or $need.Height -gt $Element.ActualHeight + 1.5 -or
                $null -ne [System.Windows.Controls.Primitives.LayoutInformation]::GetLayoutClip($Element)) {
                "'$($Element.Text)' needs $([math]::Ceiling($need.Width)) x $([math]::Ceiling($need.Height)), has $([math]::Floor($Element.ActualWidth)) x $([math]::Floor($Element.ActualHeight))"
            }
            return
        }
        for ($i = 0; $i -lt [System.Windows.Media.VisualTreeHelper]::GetChildrenCount($Element); $i++) {
            Get-CutText ([System.Windows.Media.VisualTreeHelper]::GetChild($Element, $i))
        }
    }

    function Save-Picture([string]$File) {
        $script:Window.UpdateLayout()
        Wait-Seconds 1
        foreach ($cut in @(Get-CutText $script:Window.Content | Select-Object -Unique)) { Write-Report "CUT   $(Split-Path -Leaf $File) : $cut" 'Yellow' }
        $visual = $script:Window.Content
        $bitmap = [System.Windows.Media.Imaging.RenderTargetBitmap]::new([int]$visual.ActualWidth, [int]$visual.ActualHeight, 96, 96, [System.Windows.Media.PixelFormats]::Pbgra32)
        $bitmap.Render($visual)
        $png = New-Object System.Windows.Media.Imaging.PngBitmapEncoder
        $png.Frames.Add([System.Windows.Media.Imaging.BitmapFrame]::Create($bitmap))
        $stream = [System.IO.File]::Create($File)
        try { $png.Save($stream) } finally { $stream.Dispose() }
    }

    # The room a closed drop-down has for its words, beside the arrow.
    function Get-TextRoom($Element) {
        for ($i = 0; $i -lt [System.Windows.Media.VisualTreeHelper]::GetChildrenCount($Element); $i++) {
            $child = [System.Windows.Media.VisualTreeHelper]::GetChild($Element, $i)
            if ($child -is [System.Windows.Controls.ContentPresenter] -and -not $child.IsHitTestVisible) {
                return $Element.ActualWidth - $child.Margin.Left - $child.Margin.Right
            }
            $found = Get-TextRoom $child
            if ($null -ne $found) { return $found }
        }
        return $null
    }

    function Get-TextWidth($Like, [string]$Words) {
        $text = New-Object System.Windows.Controls.TextBlock
        $text.FontFamily = $Like.FontFamily
        $text.FontSize = $Like.FontSize
        $text.FontWeight = $Like.FontWeight
        $text.Text = $Words
        $text.Measure((New-Object System.Windows.Size([double]::PositiveInfinity, [double]::PositiveInfinity)))
        return $text.DesiredSize.Width
    }

    try {
        Invoke-Case 'Every control and icon is there' {
            $missing = @($script:Ui.Keys | Where-Object { $null -eq $script:Ui[$_] })
            Assert-That ($missing.Count -eq 0) "Missing controls: $($missing -join ', ')"
            foreach ($icon in @('Race Mode', 'Quiet PC', 'Back to normal screen', 'Close All Apps') + @($ModeIcons | ForEach-Object { "Mode $_" })) {
                Assert-That (Test-Path -LiteralPath (Join-Path $StyleDir "Icons\$icon $IconTag.ico")) "The $icon desktop icon is missing"
            }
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

        Invoke-Case 'Activity is also written to a file' {
            [void][System.IO.Directory]::CreateDirectory($SettingsDir)
            $file = [System.IO.Path]::Combine($SettingsDir, 'last-run-log.txt')
            Write-Log 'log file test line'
            Assert-That ((Get-Content -LiteralPath $file -Raw) -match '(?m)^\d{4}-\d\d-\d\d \d\d:\d\d:\d\d  log file test line') 'The log file did not get the line with its time'
            Remove-Item -LiteralPath $file -Force -ErrorAction SilentlyContinue
        }

        Invoke-Case 'The ten logs before this one are kept, and empty ones are not' {
            $file = [System.IO.Path]::Combine($SettingsDir, 'last-run-log.txt')
            $folder = [System.IO.Path]::Combine($SettingsDir, $EarlierLogs)
            try {
                Remove-Item -LiteralPath $file, $folder -Recurse -Force -ErrorAction SilentlyContinue
                Start-Log
                Assert-That (@(Get-Content -LiteralPath $file).Count -eq 1) 'A new log has more than its first line'
                # Said at every start while an update waits, or without a settings folder of its own.
                Show-Update @{ Version = '99.0'; Link = "https://github.com/$AppRepo/releases/latest"; Setup = $null }
                Write-Log 'Race Mode cannot save inside its own folder, so settings are kept in C:\Somewhere'
                Assert-That (@(Get-Content -LiteralPath $file).Count -eq 3) "The log: $(Get-Content -LiteralPath $file -Raw)"
                Start-Log
                Assert-That (-not (Test-Path -LiteralPath $folder)) 'A log in which nothing was done was kept'
                foreach ($number in 1..13) {
                    Write-Log "switch number $number"
                    (Get-Item -LiteralPath $file).LastWriteTime = [datetime]'2026-12-27 22:00:00' + [TimeSpan]::FromMinutes($number)
                    Start-Log
                }
                $kept = @(Get-EarlierLogs)
                Assert-That ($kept.Count -eq 10) "$($kept.Count) logs are kept"
                Assert-That ($kept[0].Name -ceq '2026-12-27 22-13-00.txt' -and $kept[9].Name -ceq '2026-12-27 22-04-00.txt') "Kept: $($kept.Name -join ', ')"
                Assert-That ((Get-Content -LiteralPath $kept[0].FullName -Raw) -like "Race Mode $AppVersion, 2*switch number 13*") 'The newest one is not whole'
                # A file of your own in that folder is left alone.
                Set-Content -LiteralPath (Join-Path $folder 'my notes.txt') -Value 'mine'
                Write-Log 'one more'
                Start-Log
                Assert-That (Test-Path -LiteralPath (Join-Path $folder 'my notes.txt')) 'A file of your own was deleted'
                # Said while the settings folder is still being looked for: in the new log, not the old one.
                Write-Log 'from before'
                $script:LogHeld = @()
                Write-Log 'said early'
                Assert-That ((Get-Content -LiteralPath $file -Raw) -notlike '*said early*') 'An early line went to the old log'
                Start-Log
                $now = Get-Content -LiteralPath $file -Raw
                Assert-That ($now -like 'Race Mode*said early*' -and $now -notlike '*from before*') "The new log: $now"
                # Another window has the log open: nothing is lost.
                Write-Log 'other window'
                $open = [System.IO.File]::Open($file, 'Open', 'Read', 'ReadWrite')
                try { Start-Log } finally { $open.Dispose() }
                $now = Get-Content -LiteralPath $file -Raw
                Assert-That ($now -like '*other window*Race Mode*') "With the log open elsewhere: $now"
            } finally {
                $script:LogHeld = $null
                $script:Update = $null
                $script:Ui.UpdateButton.Visibility = 'Collapsed'
                Remove-Item -LiteralPath $file, $folder -Recurse -Force -ErrorAction SilentlyContinue
            }
        }

        Invoke-Case 'The Start menu is restarted once after a screen change, and only then' {
            $script:stKilled = 0
            $stand = New-Object psobject
            $stand | Add-Member ScriptMethod Kill { $script:stKilled++ }
            $stand | Add-Member ScriptMethod WaitForExit { param($Wait) return $true }
            function Get-StartMenu { return $stand }
            $script:ScreenChanged = $false
            try {
                # Nothing to change: it is left alone.
                foreach ($want in @{ Screen = ''; Scale = '' }, @{ Screen = (Get-CurrentScreen); Scale = '' }) {
                    Assert-That ((Set-RigDisplay $want) -eq $true) 'It says the screen is not right'
                }
                Assert-That ($script:stKilled -eq 0) 'It was restarted without a screen change'
                # A side screen was switched before: once, and the answer stays the same.
                $script:ScreenChanged = $true
                $said = @(Set-RigDisplay @{ Screen = ''; Scale = '' })
                Assert-That ($said.Count -eq 1 -and $said[0] -eq $true) "Set-RigDisplay answered: $($said -join ', ')"
                [void](Set-RigDisplay @{ Screen = ''; Scale = '' })
                Assert-That ($script:stKilled -eq 1) "Restarted $($script:stKilled) time(s)"
                # Also when the main screen could not be set.
                $script:ScreenChanged = $true
                $script:Problems = 0
                Assert-That ((Set-RigDisplay @{ Screen = '1,1,1'; Scale = '' }) -eq $false) 'An impossible screen was accepted'
                Assert-That ($script:stKilled -eq 2) 'It was not restarted after a problem'
                # Windows says no: that is no reason to stop.
                $stand | Add-Member ScriptMethod Kill { throw 'Access is denied' } -Force
                $script:ScreenChanged = $true
                $script:Problems = 0
                Assert-That ((Set-RigDisplay @{ Screen = ''; Scale = '' }) -eq $true -and $script:Problems -eq 0) 'A Start menu that stays open counted as a problem'
                # No Start menu at all, and the real way to find it.
                function Get-StartMenu { return @() }
                $script:ScreenChanged = $true
                Assert-That ((Set-RigDisplay @{ Screen = ''; Scale = '' }) -eq $true) 'Without a Start menu it went wrong'
                foreach ($proc in @(& $stRealStartMenu)) { Assert-That ($proc.ProcessName -eq 'StartMenuExperienceHost') "Found $($proc.ProcessName)" }
            } finally { $script:ScreenChanged = $false; $script:Problems = 0 }
        }

        Invoke-Case 'Connected screens can be listed (nothing is switched)' {
            $found = $null
            try { $found = @([RaceScreens]::List()) }
            catch { Write-Report "WARN  Screens could not be listed here: $($_.Exception.Message)" 'Yellow' }
            if ($found) {
                $on = @($found | Where-Object { $_.Active })
                if ($on.Count) { Assert-That (@($on | Where-Object { $_.Main }).Count -ge 1) 'No main screen was found' }
                else { Write-Report 'WARN  No screen was reported as on' 'Yellow' }
                foreach ($screen in $found) {
                    Write-Report "      $($screen.Name) on=$($screen.Active) main=$($screen.Main) $($screen.Width)x$($screen.Height) at $($screen.X),$($screen.Y)" 'DarkGray'
                }
            }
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

        Invoke-Case 'Spotify from the Microsoft Store is found and can be added' {
            try {
                Reset-Search
                Write-Report "      $(@(Get-StartAppIds).Count) Start menu apps listed"
                $id = 'SpotifyAB.SpotifyMusic_zpdnekdrzrea0!Spotify'
                $script:StartAppIds = @('Some.Other_abc!App', $id)
                $path = Find-StoreApp 'Spotify'
                Assert-That ($path -eq "shell:AppsFolder\$id") "Found: $path"
                Assert-That ($null -eq (Find-StoreApp 'Discord')) 'Another app was matched'
                $entry = New-AppEntry 'Spotify' $path
                Assert-That ((@($entry.Processes) -join ',') -eq 'Spotify') "Processes: $(@($entry.Processes) -join ',')"
                Assert-That ((Resolve-AppPath $path) -eq $path) 'The Store app was reported missing'
                $script:Ui.AppList.Children.Clear()
                Add-AppRow 'Spotify' $entry
                $tip = $script:Ui.AppList.Children[0].FindName('AppName').ToolTip
                Assert-That ($tip -eq 'Microsoft Store app') "The row says: $tip"
                $script:Ui.AppList.Children.Clear()
                $script:StartAppIds = @('Some.Other_abc!App')
                Assert-That ($null -eq (Resolve-AppPath $path)) 'A removed Store app was reported present'
                Assert-That (Get-PickProblem 'C:\Program Files\WindowsApps\Some.App\Spotify.exe') 'A Store file was allowed'
                Assert-That (-not (Get-PickProblem 'C:\Users\a\AppData\Local\Microsoft\WindowsApps\Tool.exe')) 'A Windows app shortcut was refused'
            } finally { Reset-Search }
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
                              'Philips\SmartControl.exe', 'Heusinkveld\SmartControl.exe',
                              'Other\PlatformManager.exe', 'Next Level Racing\PlatformManager.exe', 'Lab\RaceDirector.exe') {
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
                Assert-That (-not (Test-Candidate 'NextLevel' $made['Other\PlatformManager.exe'])) 'Another maker''s Platform Manager was accepted'
                Assert-That (Test-Candidate 'NextLevel' $made['Next Level Racing\PlatformManager.exe']) 'Platform Manager was refused'
                $script:ShortcutList = @(New-Link 'RaceDirector' $made['Lab\RaceDirector.exe'])
                Assert-That ((Find-Shortcut 'SimLab') -eq $made['Lab\RaceDirector.exe']) 'RaceDirector was not found'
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

        Invoke-Case 'No function is there twice, and SteamVR is found while it is not running' {
            $tokens = $null
            $wrong = $null
            $tree = [System.Management.Automation.Language.Parser]::ParseFile($stApp, [ref]$tokens, [ref]$wrong)
            $names = @($tree.FindAll({ param($part) $part -is [System.Management.Automation.Language.FunctionDefinitionAst] }, $false) | ForEach-Object { $_.Name })
            $twice = @($names | Group-Object | Where-Object { $_.Count -gt 1 } | ForEach-Object { $_.Name })
            Assert-That ($names.Count -gt 200 -and -not $twice.Count) "There twice: $($twice -join ', ')"
            $steam = Join-Path $stTemp 'fake steam'
            [void](New-Item -ItemType Directory -Path (Join-Path $steam 'steamapps') -Force)
            function Find-Installed([string]$Key) { if ($Key -eq 'Steam') { Join-Path $steam 'steam.exe' } }
            Assert-That (-not (Find-KnownApp 'SteamVR')) 'Found without being installed'
            Set-Content -LiteralPath (Join-Path $steam 'steamapps\appmanifest_250820.acf') -Value 'test'
            Assert-That ((Find-KnownApp 'SteamVR').Label -eq 'SteamVR') 'SteamVR is installed but was not found'
        }

        Invoke-Case 'Dummy program builds' {
            # It writes down what it was started with, then waits.
            $code = 'public static class RaceModeDummy { public static void Main(string[] args) { try { System.IO.File.WriteAllLines(System.Reflection.Assembly.GetExecutingAssembly().Location + ".args", args); } catch { } System.Threading.Thread.Sleep(180000); } }'
            Add-Type -TypeDefinition $code -OutputAssembly $stDummy -OutputType WindowsApplication
            Assert-That (Test-Path -LiteralPath $stDummy) 'No program was created'
        }

        Invoke-Case 'Window opens' {
            $script:Started = $true          # the first-run steps are tested one by one below
            Update-Cards
            $script:Window.Show()
            # Windows keeps a window no larger than the screen, and the test PC has a small one. Without
            # that limit the sizes for large screens can be tested there too.
            Add-Type -ReferencedAssemblies 'WindowsBase', 'PresentationCore' -TypeDefinition @'
using System; using System.Runtime.InteropServices; using System.Windows.Interop;
public static class RaceTestSize {
    delegate IntPtr Proc(IntPtr w, int m, IntPtr a, IntPtr b);
    [DllImport("user32.dll", EntryPoint = "SetWindowLongPtrW")] static extern IntPtr SetLong(IntPtr w, int i, IntPtr v);
    [DllImport("user32.dll", EntryPoint = "CallWindowProcW")] static extern IntPtr Call(IntPtr p, IntPtr w, int m, IntPtr a, IntPtr b);
    static Proc mine; static IntPtr old;
    public static void Free(IntPtr window) {
        mine = delegate(IntPtr w, int m, IntPtr a, IntPtr b) {
            // Before, because the window remembers what it is told here, and after, for Windows itself.
            if (m == 0x24) { Marshal.WriteInt32(b, 32, 12000); Marshal.WriteInt32(b, 36, 12000); }
            IntPtr done = Call(old, w, m, a, b);
            if (m == 0x24) { Marshal.WriteInt32(b, 32, 12000); Marshal.WriteInt32(b, 36, 12000); }
            return done;
        };
        old = SetLong(window, -4, Marshal.GetFunctionPointerForDelegate(mine));
    }
}
'@
            [RaceTestSize]::Free((Get-WindowHandle))
            Update-Ui
            Assert-That $script:Window.IsVisible 'The window is not visible'
            foreach ($name in 'NewCard', 'QuietCard', 'SwitchCard', 'CloseCard', 'SetupButton', 'CheckButton') {
                $part = $script:Ui[$name].Template.FindName('Root', $script:Ui[$name])
                Assert-That $part "$name has no outline"
            }
            Assert-That (@($script:Ui.ModeList.Children).Count -eq @($ModeNames).Count) 'There is not one button for each mode'
        }

        Invoke-Case 'The window stays in front while a mode is being set up' {
            $script:stTop = $null
            Invoke-Locked { $script:stTop = $script:Window.Topmost } 'Testing...'
            Assert-That $script:stTop 'The window was not kept in front while working'
            Assert-That (-not $script:Window.Topmost) 'The window stayed in front afterwards'
        }

        Invoke-Case 'Screen choices are saved, reloaded and kept' {
            function Get-ScreenList { New-FakeScreens 4 }
            try {
                Remove-Item -LiteralPath $SettingsFile -Force -ErrorAction SilentlyContinue
                Clear-Settings
                Open-Setup
                Assert-That ($script:Ui.ModeScreens.Children.Count -eq 4) 'There are not four screen buttons'
                Assert-That ($script:Ui.NumbersButton.Visibility -eq 'Visible') 'Show screen numbers is missing'
                Show-ScreenNumbers
                Update-Ui
                Assert-That (@($script:NumberWindows).Count -eq 4) 'The screen numbers did not appear'
                Close-ScreenNumbers
                Add-AppRow 'my_dummy' (New-CustomEntry 'Dummy' $stDummy)
                Select-NoScreenChange
                Save-Setup
                Assert-That (-not $script:ScreenControl) 'Untouched screens should be left alone'

                Open-Setup
                Assert-That ($script:SetupMode -eq 'VR') "Setup opened on $($script:SetupMode)"
                Invoke-Click $script:Ui.ModeScreens.Children[0].Children[0]
                Assert-That $script:Ui.ModeScreens.Children[0].Tag.On 'The main screen was switched off'
                Invoke-Click $script:Ui.ModeScreens.Children[1].Children[0]
                Invoke-Click $script:Ui.ModeScreens.Children[3].Children[0]
                Invoke-Click $script:Ui.ModeTabs.Children[1]
                Assert-That ($script:SetupMode -eq 'Monitor' -and $script:Ui.ModeScreens.Children[1].Tag.On) 'The screens of one mode changed those of another'
                Invoke-Click $script:Ui.ModeTabs.Children[0]
                Assert-That (-not $script:Ui.ModeScreens.Children[1].Tag.On) 'The screens were forgotten when another mode was looked at'
                $script:Ui.AppList.Children[0].FindName('OpensOn').SelectedIndex = 3
                Save-Setup
                Assert-That $script:ScreenControl 'The screen choice was not kept'
                Assert-That (($Screens['VR'].Off -join '|') -eq 'test-screen-2|test-screen-4') "VR: $($Screens['VR'].Off -join '|')"
                Assert-That (@($Screens['Monitor'].Off).Count -eq 0) 'Monitor should keep every screen on'
                Assert-That ($Apps['my_dummy'].Screen -eq 'test-screen-3') "Opens on: $($Apps['my_dummy'].Screen)"
                $change = Get-ScreenChange @(New-FakeScreens 4) 'VR'
                Assert-That (($change.Off -join '|') -eq 'test-screen-2|test-screen-4' -and $change.On.Count -eq 0) 'The wrong screens would change'

                # With only one screen plugged in, the choices are hidden but not lost.
                function Get-ScreenList { New-FakeScreens 1 }
                Open-Setup
                Assert-That ($script:Ui.NumbersButton.Visibility -eq 'Collapsed') 'One screen needs no screen numbers'
                Assert-That ($script:Ui.AppList.Children[0].FindName('OpensOn').Visibility -eq 'Collapsed') 'Opens on should be hidden'
                Save-Setup
                Assert-That (($Screens['VR'].Off -join '|') -eq 'test-screen-2|test-screen-4') 'Screen choices were lost'
                Assert-That ($Apps['my_dummy'].Screen -eq 'test-screen-3') 'Opens on was lost'
            } finally {
                Remove-Item -LiteralPath $SettingsFile -Force -ErrorAction SilentlyContinue
                Clear-Settings
                Close-Setup
            }
        }

        Invoke-Case 'The pinning steps show under the log and go when something new is logged' {
            Set-HomeView 'Log'
            Write-Log 'Five desktop shortcuts created. Keep the Race Mode folder where it is.'
            Set-PinHelp $true
            Assert-That ($script:Ui.PinHelp.Visibility -eq 'Visible') 'The steps did not show'
            Save-Picture (Join-Path $stResults 'pinhelp.png')
            Assert-That ($script:Ui.PinHelp.ActualHeight -gt 100) 'The steps have no room'
            $bottom = $script:Ui.PinHelp.TranslatePoint((New-Object System.Windows.Point(0, $script:Ui.PinHelp.ActualHeight)), $script:Ui.LogCard).Y
            Assert-That ($bottom -le $script:Ui.LogCard.ActualHeight) 'The steps are cut off'
            Write-Log 'Something else.'
            Assert-That ($script:Ui.PinHelp.Visibility -eq 'Collapsed') 'The steps stayed'
            Set-HomeView 'Apps'
            Assert-That ($script:Ui.LogCard.Visibility -eq 'Collapsed') 'The log panel stayed over the apps'
        }

        Invoke-Case 'This style is the one loaded, and all its pictures can be read' {
            Assert-That ($StyleName -ceq $stStyle) "Loaded $StyleName instead of $stStyle"
            # A style with its own heading font must really be using it, not silently falling back.
            if (Select-String -LiteralPath (Join-Path $StyleDir 'style.ps1') -SimpleMatch "Resources['HeadFont']" -Quiet) {
                $title = @([System.Windows.LogicalTreeHelper]::GetChildren($script:Ui.TitleBar))
                $queue = New-Object System.Collections.Queue
                $title | ForEach-Object { $queue.Enqueue($_) }
                $used = $false
                while ($queue.Count) {
                    $part = $queue.Dequeue()
                    if ($part -isnot [System.Windows.DependencyObject]) { continue }
                    if ($part -is [System.Windows.Controls.TextBlock] -and $part.FontFamily.Source -like './#*' -and $part.FontFamily.BaseUri) { $used = $true }
                    foreach ($child in [System.Windows.LogicalTreeHelper]::GetChildren($part)) { $queue.Enqueue($child) }
                }
                Assert-That $used 'The heading font was not applied'
            }
            Assert-That (Get-Picture "Race Mode $IconTag.png") 'The picture of the window could not be read'
            $sizes = @($script:Window.Icon.Decoder.Frames | ForEach-Object { $_.PixelWidth })
            foreach ($size in 16, 20, 24, 32, 40, 48, 256) { Assert-That ($sizes -contains $size) "The icon of the window has no drawing of $size dots: $($sizes -join ', ')" }
            foreach ($icon in $ModeIcons) {
                foreach ($part in $ModePictures[$icon]) { if ($part) { Assert-That ([System.Windows.Media.Geometry]::Parse($part)) "The picture $icon cannot be drawn" } }
            }
        }

        Invoke-Case 'Styles are listed with a picture each, the current one is marked, and a choice is remembered' {
            $names = @(Get-StyleNames)
            Assert-That ($names.Count -ge 10 -and $names[0] -eq 'Minimalist' -and $names[9] -eq 'Neon Night') "Styles: $($names -join ', ')"
            Assert-That ("$($script:Ui.StylePick.Content)" -ceq $StyleName) 'The Style button shows the wrong style'
            Open-StylePage
            $script:Window.UpdateLayout()
            Update-Ui
            $items = @($script:Ui.StyleGrid.Children)
            Assert-That ($items.Count -eq $names.Count) 'The style screen does not show every style'
            foreach ($item in $items) { Assert-That ($item.FindName('Picture').Source) "$($item.Uid) has no preview picture" }
            $marked = @($items | Where-Object { $_.Tag -eq 'On' })
            Assert-That ($marked.Count -eq 1 -and $marked[0].Uid -ceq $StyleName) 'The current style is not marked'
            $last = $items[$items.Count - 1]
            $box = $last.TransformToAncestor($script:Window).TransformBounds((New-Object System.Windows.Rect(0, 0, $last.ActualWidth, $last.ActualHeight)))
            Assert-That ($box.Right -le ($script:Window.ActualWidth + 2) -and $box.Bottom -le ($script:Window.ActualHeight + 2)) "The style screen is cut off ($box)"
            Save-Picture (Join-Path $stResults 'styles.png')
            Select-Style $StyleName
            Assert-That ($script:Ui.HomePage.Visibility -eq 'Visible' -and $script:Ui.StylePage.Visibility -eq 'Collapsed') 'Picking the current style did not go back'
            foreach ($name in $names) {
                Save-StyleChoice $name
                Assert-That ((Read-StyleChoice) -ceq $name) "The choice of $name was not remembered"
            }
            Remove-Item -LiteralPath (Join-Path $SettingsDir 'style.txt') -Force
        }

        if ($stStyle -eq 'Minimalist') {
            Invoke-Case 'The Minimalist style: rounded buttons and font' {
                foreach ($name in 'SetupButton', 'CheckButton', 'AppsTab') {
                    $part = $script:Ui[$name].Template.FindName('Root', $script:Ui[$name])
                    Assert-That ($part.CornerRadius.TopLeft -gt 10) "$name does not have round ends"
                }
                $faces = @([System.Windows.Media.Fonts]::GetFontFamilies((Join-Path $StyleDir 'Fonts\')))
                Assert-That ($faces.Count -gt 0) 'The Roboto font files could not be read'
                Write-Report "      font families found: $(($faces | ForEach-Object { $_.Source }) -join ', ')"
            }
        }

        if ($stStyle -eq '80s Dash') {
            Invoke-Case 'The 80s Dash style: rev lights follow the refresh rate' {
                Reset-Screens
                $script:Configured = $true
                foreach ($case in @(@(0, 0), @(60, 6), @(120, 11), @(240, 22), @(360, 22))) {
                    $Screens['VR'].Screen = $(if ($case[0]) { "1920,1080,$($case[0])" } else { '' })
                    Set-HomeLook 'VR'
                    $lit = @($script:Window.FindName('HomeBars').Children | Where-Object { $_.Opacity -eq 1 }).Count
                    Assert-That ($lit -eq $case[1]) "$($case[0]) Hz lit $lit bars, expected $($case[1])"
                }
            }
        }

        if ($stStyle -eq 'Carbon') {
            Invoke-Case 'The Carbon style: cut corners' {
                Update-Cards
                $script:Window.UpdateLayout()
                Update-Ui
                foreach ($button in (Get-ModeCard 'VR'), $script:Ui.SetupButton, $script:Ui.AppsTab) {
                    $part = $button.Template.FindName('Root', $button)
                    Assert-That $part.Tag.Face.Data "$($button.Name)$($button.Uid) was not given its shape"
                }
            }
        }

        Invoke-Case 'First run suggests apps, opens Setup and saves nothing' {
            Import-Settings
            Update-Cards
            Assert-That (-not $script:Configured) 'It should not count as set up yet'
            Invoke-Click (Get-ModeCard 'VR')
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
            $script:Ui.ModeSim.SelectedIndex = 1
            Invoke-Click $script:Ui.ModeTabs.Children[1]
            $script:Ui.AppList.Children[0].FindName('Open').IsChecked = $false
            Invoke-Click $script:Ui.SaveButton
            Assert-That (($script:AppOrder -join ',') -eq 'my_dummy,SteamVR') "Apps: $($script:AppOrder -join ',')"
            Assert-That ($Screens['VR'].Sim -eq 'iRacing') "Sim choice: $($Screens['VR'].Sim)"
            Assert-That ($Screens['Monitor'].Sim -eq '') 'Monitor got a sim it was not given'
            Assert-That ($Screens['VR'].Screen -eq '') 'Screen choice changed'
            Assert-That ($Apps['my_dummy'].Path -eq $stDummy) 'The path changed'
            Assert-That ($Apps['my_dummy'].Label -eq 'Dummy') 'The name changed'
            Assert-That ($Apps['my_dummy'].On['VR'] -and -not $Apps['my_dummy'].On['Monitor']) 'Switches were not kept'
        }

        Invoke-Case 'Remove and Cancel' {
            Invoke-Click $script:Ui.SetupButton
            Invoke-Click ($script:Ui.AppList.Children[0].FindName('Remove'))
            Assert-That ($script:Ui.AppList.Children.Count -eq 1) 'Remove did not remove the row'
            Invoke-Click $script:Ui.CancelButton
            Assert-That ($script:AppOrder.Count -eq 2) 'Cancel still changed the list'
        }

        Invoke-Case 'Each sim tells CrewChief and SimHub the right thing' {
            $official = 'ACC','AMS','AMS2','ASSETTO_64BIT','ASSETTO_EVO','DIRT_2','F1_2023','IRACING','LMU','PCARS2','PMR','RACE_ROOM','RBR','RF1','RF2'
            foreach ($id in $Sims.Keys) {
                $sim = $Sims[$id]
                Assert-That ($sim.Name -and @($sim.Hub).Count) "$id is incomplete"
                Assert-That (-not $sim.Chief -or $official -ccontains $sim.Chief) "$id has an unknown CrewChief value: $($sim.Chief)"
            }
            Reset-Screens
            $Screens['VR'].Sim = 'iRacing'
            $Screens['Monitor'].Sim = 'LMU'
            Assert-That ((Get-StartChoices 'Chief' 'VR' $stDummy).Start -join ' ') 'CrewChief got nothing'
            Assert-That (((Get-StartChoices 'Chief' 'VR' $stDummy).Start -join ' ') -ceq '-game IRACING') 'Wrong CrewChief value for VR'
            Assert-That (((Get-StartChoices 'Chief' 'Monitor' $stDummy).Start -join ' ') -ceq '-game LMU') 'Wrong CrewChief value for Monitor'
            $hub = Get-StartChoices 'SimHub' 'VR' $stDummy
            Assert-That (($hub.Start -join ' ') -ceq '-switchgame IRacing') "SimHub got: $($hub.Start -join ' ')"
            Assert-That (($hub.Live -join ' ') -ceq '-switchgame IRacing') 'SimHub cannot be switched while running'
            Assert-That ((Get-StartChoices 'Discord' 'VR' $stDummy).Start.Count -eq 0) 'Another app was given a sim'
            $Screens['VR'].Sim = 'ACRally'
            $chief = Get-StartChoices 'Chief' 'VR' $stDummy
            Assert-That ($chief.Start.Count -eq 0 -and $chief.Notes.Count -eq 1) 'CrewChief was given an unconfirmed value'
            $folder = Join-Path $stTemp 'hub'
            [void](New-Item -ItemType Directory -Path $folder -Force)
            $fake = Join-Path $folder 'SimHubWPF.exe'
            $hub = Get-StartChoices 'SimHub' 'VR' $fake
            Assert-That ($hub.Start.Count -eq 0 -and $hub.Notes.Count -eq 1) 'An unchecked SimHub code was sent'
            [void](New-Item -ItemType Directory -Path (Join-Path $folder 'PluginsData\AssettoCorsaRally') -Force)
            $hub = Get-StartChoices 'SimHub' 'VR' $fake
            Assert-That (($hub.Start -join ' ') -ceq '-switchgame AssettoCorsaRally') 'A confirmed SimHub code was not sent'
            Reset-Screens
            Assert-That ((Get-StartChoices 'SimHub' 'VR' $stDummy).Start.Count -eq 0) '"Leave as it is" still sent something'
        }

        Invoke-Case 'Profile entries are cleaned and put on the command line safely' {
            Assert-That ((Format-ProfileValue 'ObsProfile' ' My "Stream"\ ') -ceq 'My Stream') 'Quotes or slashes were kept'
            Assert-That ((Format-ProfileValue 'ObsProfile' '   ') -ceq '') 'Blank was kept'
            Assert-That ((Format-ProfileValue 'FanConfig' 'VR') -ceq 'VR.json') 'The file ending was not added'
            Assert-That ((Format-ProfileValue 'FanConfig' 'VR.JSON') -ceq 'VR.JSON') 'The file ending was doubled'
            Assert-That ((Format-ProfileValue 'GpuProfile' '9') -ceq '') 'An impossible profile slot was kept'
            Reset-Screens
            $Screens['VR'].Profiles = @{ ObsProfile = 'VR Stream'; ObsScenes = 'Cockpit'; GpuProfile = '2'; VoiceProfile = 'iRacing VR'; ChiefProfile = 'night' }
            $Screens['VR'].Sim = 'iRacing'
            $got = (Get-StartChoices 'OBS' 'VR' $stDummy).Start -join ' '
            Assert-That ($got -ceq '--profile "VR Stream" --collection "Cockpit"') "OBS got: $got"
            $got = (Get-StartChoices 'Afterburner' 'VR' $stDummy).Start -join ' '
            Assert-That ($got -ceq '-Profile2') "Afterburner got: $got"
            $got = (Get-StartChoices 'VoiceAttack' 'VR' $stDummy).Start -join ' '
            Assert-That ($got -ceq '-profile "iRacing VR"') "VoiceAttack got: $got"
            $got = (Get-StartChoices 'Chief' 'VR' $stDummy).Start -join ' '
            Assert-That ($got -ceq '-game IRACING -profile "night"') "CrewChief got: $got"
            Assert-That ((Get-StartChoices 'OBS' 'Monitor' $stDummy).Start.Count -eq 0) 'Monitor used the VR profile'
            Reset-Screens
        }

        Invoke-Case 'The App profiles screen saves and reloads' {
            Invoke-Click $script:Ui.SetupButton
            $script:Ui.AppList.Children.Clear()
            Update-SetupHints
            Assert-That ($script:Ui.ProfilesButton.Visibility -eq 'Collapsed') 'The button shows with nothing to set'
            foreach ($key in 'VoiceAttack', 'OBS', 'Afterburner') { Add-AppRow $key (New-AppEntry $key $stDummy) }
            Assert-That ($script:Ui.ProfilesButton.Visibility -eq 'Visible') 'The button is missing'
            Select-NoScreenChange
            $script:Ui.ModeSim.SelectedIndex = [Array]::IndexOf([string[]]@($script:Ui.ModeSim.Tag), 'ACRally')
            Update-Ui
            Assert-That ($script:Ui.ModeSimHint.Text -like 'Needs SimHub*') "Hint: $($script:Ui.ModeSimHint.Text)"
            Add-AppRow 'SimHub' (New-AppEntry 'SimHub' $stDummy)
            Assert-That ($script:Ui.ModeSimHint.Text -like 'Sets SimHub*') "Hint: $($script:Ui.ModeSimHint.Text)"
            Invoke-Click $script:Ui.ProfilesButton
            Assert-That ($script:Ui.ProfilePage.Visibility -eq 'Visible') 'The screen did not open'
            $rows = @($script:Ui.ProfileList.Children)
            Assert-That ($rows.Count -eq 4) "Expected 4 lines, got $($rows.Count)"
            $voice = $rows | Where-Object { $_.Tag -eq 'VoiceProfile' }
            $voice.FindName('ValueText').Text = 'iRacing VR'
            Save-Picture (Join-Path $stResults 'profiles.png')
            Invoke-Click $script:Ui.ProfileDoneButton
            Assert-That ($script:Ui.SetupPage.Visibility -eq 'Visible') 'Done did not return to Setup'
            Invoke-Click $script:Ui.ModeTabs.Children[1]
            Invoke-Click $script:Ui.ProfilesButton
            $rows = @($script:Ui.ProfileList.Children)
            $voice = $rows | Where-Object { $_.Tag -eq 'VoiceProfile' }
            Assert-That ($voice.FindName('ValueText').Text -ceq '') 'One mode shows the profile of another'
            $voice.FindName('ValueText').Text = 'LMU'
            $gpu = $rows | Where-Object { $_.Tag -eq 'GpuProfile' }
            $gpu.FindName('ValuePick').SelectedIndex = 3
            Invoke-Click $script:Ui.ProfileDoneButton
            Invoke-Click $script:Ui.SaveButton
            Import-Settings
            Assert-That ($Screens['VR'].Sim -eq 'ACRally') "Sim: $($Screens['VR'].Sim)"
            Assert-That ($Screens['VR'].Profiles['VoiceProfile'] -ceq 'iRacing VR') 'The VR profile was lost'
            Assert-That ($Screens['Monitor'].Profiles['VoiceProfile'] -ceq 'LMU') 'The Monitor profile was lost'
            Assert-That ($Screens['Monitor'].Profiles['GpuProfile'] -ceq '3') "Slot: $($Screens['Monitor'].Profiles['GpuProfile'])"
            Invoke-Click $script:Ui.SetupButton
            Invoke-Click $script:Ui.ProfilesButton
            $voice = @($script:Ui.ProfileList.Children) | Where-Object { $_.Tag -eq 'VoiceProfile' }
            Assert-That ($voice.FindName('ValueText').Text -ceq 'iRacing VR') 'The entry was not shown again'
            $voice.FindName('ValueText').Text = 'changed'
            Invoke-Click $script:Ui.ProfileDoneButton
            Invoke-Click $script:Ui.CancelButton
            Assert-That ($Screens['VR'].Profiles['VoiceProfile'] -ceq 'iRacing VR') 'Cancel still changed a profile'
        }

        Invoke-Case 'Settings from the first 2.0 release are carried over' {
            $old = '{ "version": 2, "modes": { "VR": { "screen": "", "scale": "", "chief": "IRACING" }, "Monitor": { "screen": "", "scale": "", "chief": "LMU" } }, "apps": [] }'
            Set-Content -LiteralPath $SettingsFile -Value $old -Encoding UTF8
            Import-Settings
            Assert-That $script:Configured 'Old settings were refused'
            Assert-That ($Screens['VR'].Sim -eq 'iRacing') "VR sim: $($Screens['VR'].Sim)"
            Assert-That ($Screens['Monitor'].Sim -eq 'LMU') "Monitor sim: $($Screens['Monitor'].Sim)"
            Assert-That ($Screens['VR'].Profiles.Count -eq 0) 'Profiles appeared from nowhere'
        }

        Invoke-Case 'Settings live next to the app and older ones are moved there' {
            $expected = Join-Path (Split-Path -Parent $stApp) 'Settings'
            Assert-That ($stDefaultDir -eq $expected) "Default folder: $stDefaultDir"
            $keep = $SettingsDir
            $documents = $OtherSettingsDirs[0]
            $appData = $OtherSettingsDirs[1]
            function Set-OldFile($Folder, $Name, $Text, $DaysAgo) {
                [void][System.IO.Directory]::CreateDirectory($Folder)
                $file = Join-Path $Folder $Name
                Set-Content -LiteralPath $file -Value $Text
                (Get-Item -LiteralPath $file).LastWriteTime = (Get-Date).AddDays(-$DaysAgo)
            }
            try {
                $new = Join-Path $stTemp 'app [1]\Settings'
                Set-SettingsFolder $new
                Set-OldFile $appData 'settings.json' 'oldest' 3
                Set-OldFile $documents 'settings.json' 'earlier' 2
                Set-OldFile $documents 'lastmode.txt' 'VR' 2
                Set-OldFile $documents 'lmu-graphics.json' 'graphics' 2
                Set-OldFile $documents 'window-size.txt' '0.8' 2
                Set-OldFile $documents 'window-height.txt' 'Setup 100' 2
                Set-OldFile $documents 'x-quits.txt' 'Chief' 2
                Set-OldFile (Join-Path $documents 'LMU backups') 'Settings-1.JSON' 'copy' 2
                Assert-That ((Read-WindowScale) -eq 0.8) "Size before the folder is known: $(Read-WindowScale)"
                Assert-That ((Read-WindowHeights).Setup -eq 100) 'The height was not read before the folder is known'
                Initialize-SettingsFolder
                foreach ($name in $SavedFiles | Where-Object { $_ -like 'lmu*' -or $_ -like 'window*' -or $_ -like 'x-*' }) {
                    Assert-That (Test-Path -LiteralPath (Join-Path $new $name)) "$name was not moved"
                }
                Assert-That (Test-Path -LiteralPath (Join-Path $new 'LMU backups\Settings-1.JSON')) 'The LMU backups were not moved'
                Assert-That (Test-XQuits 'Chief') 'The app where X quits was forgotten'
                Assert-That ($SettingsDir -eq $new) "Folder in use: $SettingsDir"
                Assert-That ((Get-Content -LiteralPath $SettingsFile -TotalCount 1) -eq 'earlier') 'The newest settings were not moved'
                Assert-That ((Get-LastMode) -eq 'VR') 'The last mode was not moved'
                Assert-That (-not (Test-Path -LiteralPath $documents)) 'The old Documents folder was left behind'
                Assert-That (-not (Test-Path -LiteralPath $appData)) 'The old AppData folder was left behind'
                Initialize-SettingsFolder
                Assert-That ((Get-Content -LiteralPath $SettingsFile -TotalCount 1) -eq 'earlier') 'A second start changed them'
                Assert-That (-not (Test-Path -LiteralPath $documents)) 'A fallback folder was made for no reason'

                # A folder that cannot be made: a file is in the way.
                $blocker = Join-Path $stTemp 'blocker'
                Set-Content -LiteralPath $blocker -Value 'x'
                Set-SettingsFolder (Join-Path $blocker 'Settings')
                Initialize-SettingsFolder
                Assert-That ($SettingsDir -eq $documents) "Wrong fallback: $SettingsDir"
                Assert-That (-not (Test-Path -LiteralPath $appData)) 'AppData was used when it was not needed'
                Set-LastMode 'Monitor'
                Assert-That ((Get-LastMode) -eq 'Monitor') 'The fallback folder cannot be used'

                # The next start looks in the usual folder first, and still opens as it was left.
                $look = $script:Look
                Save-WindowScale 0.75
                Set-Content -LiteralPath $SettingsFile -Encoding UTF8 -Value '{ "look": { "light": true } }'
                Set-SettingsFolder (Join-Path $blocker 'Settings')
                Read-Look
                $light = $script:Look.Light
                $script:Look = $look
                Assert-That $light 'The color choice was not found in the fallback folder'
                Assert-That ((Read-WindowScale) -eq 0.75) "The window size was not found in the fallback folder: $(Read-WindowScale)"
            } finally {
                Set-SettingsFolder $keep
                foreach ($folder in $documents, $appData) { Remove-Item -LiteralPath $folder -Recurse -Force -ErrorAction SilentlyContinue }
            }
        }

        Invoke-Case 'The Windows "run as administrator" setting is cleaned correctly' {
            foreach ($pair in @(@('~ RUNASADMIN', ''), @('RUNASADMIN', ''), @('$ RUNASADMIN', ''),
                                @('~ RUNASADMIN HIGHDPIAWARE', '~ HIGHDPIAWARE'), @('~ WIN8RTM RUNASHIGHEST', '~ WIN8RTM'))) {
                $got = Get-FlagsWithoutAdmin $pair[0]
                Assert-That ($got -ceq $pair[1]) "'$($pair[0])' became '$got'"
            }
        }

        Invoke-Case 'Fix it for me turns that setting off' {
            # Only ever touches an entry for the test's own dummy program, and removes it afterwards.
            $store = [Microsoft.Win32.Registry]::CurrentUser.CreateSubKey($CompatLayers)
            try {
                $store.SetValue($stDummy, '~ RUNASADMIN HIGHDPIAWARE')
                $flags = @(Get-AdminFlags $stDummy)
                Assert-That ($flags.Count -eq 1) "Found $($flags.Count) settings"
                Remove-AdminFlag $flags[0]
                Assert-That ($store.GetValue($stDummy) -ceq '~ HIGHDPIAWARE') "Left: $($store.GetValue($stDummy))"
                $store.SetValue($stDummy, '~ RUNASADMIN')
                $Apps.Clear()
                $Apps['my_admin'] = New-CustomEntry 'Dummy' $stDummy
                $script:AdminBlocked = @('my_admin')
                Open-AdminPage
                Assert-That ($script:Ui.AdminFixButton.Visibility -eq 'Visible') 'The fix button is missing'
                Invoke-Click $script:Ui.AdminFixButton
                Assert-That ($null -eq $store.GetValue($stDummy)) 'The setting is still there'
                Assert-That ($script:Ui.AdminFixNote.Text -like 'Done*') "Note: $($script:Ui.AdminFixNote.Text)"
                Invoke-Click $script:Ui.AdminCloseButton
                Assert-That ($script:Ui.HomePage.Visibility -eq 'Visible') 'Back did not go back'
            } finally {
                $store.DeleteValue($stDummy, $false)
                $store.Close()
                $script:AdminBlocked = @()
            }
        }

        Invoke-Case 'An app running as administrator opens the help box, and can be left as it is' {
            $Apps.Clear()
            $Apps['my_admin'] = New-CustomEntry 'Dummy' $stDummy
            $script:AppOrder = @('my_admin')
            Reset-Screens
            $script:Configured = $true
            Clear-LeftAdmin
            # Stand-ins that behave like a program Windows will not let us close.
            function Get-RigProcesses { New-Object PSObject -Property @{ ProcessName = 'RaceModeDummy'; Id = 999999 } }
            function Get-ProcessFile($Process) { return $null }
            function Stop-Process { }
            function Test-Ready { return $true }
            try {
                Invoke-Locked { Invoke-CloseAll } 'Closing apps...'
                Assert-That ($script:Problems -eq 1) "Problems: $($script:Problems)"
                Assert-That ($script:Ui.AdminPage.Visibility -eq 'Visible') 'The box did not open'
                Assert-That ($script:Ui.AdminTitle.Text -eq 'Dummy is running as administrator') "Title: $($script:Ui.AdminTitle.Text)"
                Assert-That ($script:Ui.AdminFixButton.Visibility -eq 'Collapsed') 'A fix was offered with nothing to fix'
                Save-Picture (Join-Path $stResults 'admin.png')
                Invoke-Click $script:Ui.AdminLeaveButton
                Assert-That ($script:Ui.HomePage.Visibility -eq 'Visible') 'The box did not close'
                Assert-That (@(Get-LeftAdmin) -contains 'my_admin') 'The choice was not remembered'
                Invoke-Locked { Invoke-CloseAll } 'Closing apps...'
                Assert-That ($script:Problems -eq 0) 'It still counted as a problem'
                Assert-That ($script:Ui.AdminPage.Visibility -eq 'Collapsed') 'The box opened again'
                Assert-That ($script:Ui.LogBox.Text -match 'close it yourself') 'No reminder in the log'
            } finally {
                Clear-LeftAdmin
                $script:AdminBlocked = @()
                Close-AdminPage
            }
        }

        Invoke-Case 'An app with its own close command is asked to close, even as administrator' {
            Assert-That ((New-AppEntry 'SimHub' '').Quit -ceq '-exit') 'SimHub lost its close command'
            $Apps.Clear()
            $Apps['my_quit'] = New-CustomEntry 'Dummy' $stDummy
            $Apps['my_quit'].Quit = '-exit'
            $script:AppOrder = @('my_quit')
            Clear-LeftAdmin
            $script:AdminBlocked = @()
            $script:stOpen = $true
            $script:stSent = @()
            $script:stForced = 0
            # Stand-ins: an open program with a hidden file, as an administrator one looks to Race Mode.
            function Get-Process { if ($script:stOpen) { New-Object PSObject -Property @{ ProcessName = 'RaceModeDummy'; Id = 999999 } } }
            function Start-Process($FilePath, $WorkingDirectory, $ArgumentList) { $script:stSent += "$FilePath|$ArgumentList"; $script:stOpen = $false }
            function Stop-Process { $script:stForced++ }
            try {
                Stop-Apps 'CloseAll'
                Assert-That (($script:stSent -join ';') -ceq "$stDummy|-exit") "Sent: $($script:stSent -join ';')"
                Assert-That ($script:stForced -eq 0) 'It was force closed anyway'
                Assert-That ($script:AdminBlocked.Count -eq 0) 'The administrator box was asked for'

                $script:stSent = @()
                Stop-Apps 'CloseAll'
                Assert-That ($script:stSent.Count -eq 0) 'A closed program was started just to close it'

                # With Windows' administrator box ticked nothing is sent, so there is no prompt.
                function Get-AdminFlags($Path) { 'ticked' }
                $script:stOpen = $true
                Stop-Apps 'CloseAll'
                Assert-That ($script:stSent.Count -eq 0) 'The command was sent although it would prompt'
                Assert-That ($script:AdminBlocked -contains 'my_quit') 'The administrator box was not asked for'
            } finally {
                $script:AdminBlocked = @()
                $script:Problems = 0
            }
        }

        Invoke-Case 'A damaged settings file is handled' {
            foreach ($content in '{ not json', '{}', '') {
                Set-Content -LiteralPath $SettingsFile -Value $content
                Import-Settings
                Assert-That (-not $script:Configured) "Accepted a damaged file: '$content'"
            }
            Remove-Item -LiteralPath $SettingsFile -Force
        }

        Invoke-Case 'Choices reach a real program, spaces included' {
            $Apps.Clear()
            $Apps['my_args'] = New-CustomEntry 'Dummy' $stDummy
            $file = "$stDummy.args"
            Remove-Item -LiteralPath $file -Force -ErrorAction SilentlyContinue
            function Wait-File { for ($i = 0; $i -lt 100 -and -not (Test-Path -LiteralPath $file); $i++) { Wait-Seconds 1 }; Wait-Seconds 1 }
            try {
                Start-RigApp 'my_args' $stDummy @{ Start = @('-profile "My VR Profile"', '-Profile2'); Live = @(); Names = @('x'); Notes = @() }
                Wait-File
                $got = @(Get-Content -LiteralPath $file) -join '|'
                Assert-That ($got -ceq '-profile|My VR Profile|-Profile2') "The program received: $got"
                Remove-Item -LiteralPath $file -Force
                Start-RigApp 'my_args' $stDummy @{ Start = @('-switchgame LMU'); Live = @('-switchgame LMU'); Names = @('Le Mans Ultimate'); Notes = @() }
                Wait-File
                $got = @(Get-Content -LiteralPath $file) -join '|'
                Assert-That ($got -ceq '-switchgame|LMU') "A running program received: $got"
                Assert-That ($script:Ui.LogBox.Text -match 'already running, switched to Le Mans Ultimate') 'The switch was not reported'
            } finally {
                Stop-Dummy 'RaceModeDummy'
                Wait-Seconds 1
            }
        }

        Invoke-Case 'Start minimized and the update choice are saved and reloaded' {
            Set-Content -LiteralPath $SettingsFile -Encoding UTF8 -Value '{ "version": 3, "modes": { "VR": {}, "Monitor": {} }, "apps": [] }'
            Import-Settings
            Assert-That $script:CheckUpdates 'Earlier settings should check for new versions'
            Open-Setup
            Add-AppRow 'my_dummy' (New-CustomEntry 'Dummy' $stDummy)
            $row = $script:Ui.AppList.Children[0]
            Assert-That ((Get-Choice $row.FindName('Min')) -eq '') 'Start minimized should start off'
            Assert-That ($row.FindName('Min').Items.Count -eq 3) 'No, Taskbar and Tray should be offered'
            $row.FindName('Min').SelectedIndex = 2
            $script:Ui.UpdateBox.IsChecked = $false
            Select-NoScreenChange
            Invoke-Click $script:Ui.SaveButton
            Assert-That $Apps['my_dummy'].Minimized 'Start minimized was lost'
            Assert-That (-not $script:CheckUpdates) 'The update choice was lost'
            Open-Setup
            Assert-That $Apps['my_dummy'].ToTray 'The tray choice was lost'
            Assert-That ((Get-Choice $script:Ui.AppList.Children[0].FindName('Min')) -eq 'tray') 'Tray was not shown'
            Assert-That (-not $script:Ui.UpdateBox.IsChecked) 'The update box was not shown empty'
            $script:Ui.AppList.Children[0].FindName('Min').SelectedIndex = 1
            $script:Ui.UpdateBox.IsChecked = $true
            Select-NoScreenChange
            Invoke-Click $script:Ui.SaveButton
            Assert-That $script:CheckUpdates 'Updates could not be switched on again'
            Assert-That ($Apps['my_dummy'].Minimized -and -not $Apps['my_dummy'].ToTray) 'The taskbar choice was lost'
            Assert-That (-not (Test-ToTray 'my_dummy')) 'Taskbar should not click X'

            # After X turned out to quit an app it shows as Taskbar, and picking Tray tries again.
            Add-XQuits 'my_dummy'
            Add-XQuits 'other'
            $Apps['my_dummy'].ToTray = $true
            foreach ($id in $ModeNames) { $Apps['my_dummy'].Min[$id] = 'tray' }
            Open-Setup
            Assert-That ((Get-Choice $script:Ui.AppList.Children[0].FindName('Min')) -eq 'taskbar') 'An app X quits should show Taskbar'
            $script:Ui.AppList.Children[0].FindName('Min').SelectedIndex = 2
            Select-NoScreenChange
            Invoke-Click $script:Ui.SaveButton
            Assert-That (Test-ToTray 'my_dummy') 'Picking Tray again did not try it again'
            Assert-That (Test-XQuits 'other') 'Another app was forgotten too'
            Remove-Item -LiteralPath (Get-XQuitsFile) -Force

            # SteamVR is never offered the tray.
            Open-Setup
            Add-AppRow 'SteamVR' (New-AppEntry 'SteamVR' $stDummy)
            $last = $script:Ui.AppList.Children[$script:Ui.AppList.Children.Count - 1]
            Assert-That ($last.FindName('Min').Items.Count -eq 2) 'SteamVR was offered the tray'
            Close-Setup

            # Settings saved by an earlier version keep sending known tray apps to the tray.
            $old = @{ version = 3; modes = @{ VR = @{}; Monitor = @{} }; apps = @(@{ key = 'Paints'; path = $stDummy; startMinimized = $true }) }
            Set-Content -LiteralPath $SettingsFile -Encoding UTF8 -Value (ConvertTo-Json -InputObject $old -Depth 5)
            Import-Settings
            Assert-That (Test-ToTray 'Paints') 'Trading Paints stopped going to the tray after the update'
            $script:CheckUpdates = $true
        }

        Invoke-Case 'AI apps: only the real apps are found, and they are closed' {
            # Dry run on this PC: never Windows, a game or Race Mode itself.
            foreach ($proc in @(Get-AiProcesses)) {
                Assert-That ($proc.Id -ne $PID) 'The AI list includes Race Mode itself'
                Assert-That ($GameProcesses -notcontains $proc.ProcessName) "The AI list includes a game: $($proc.ProcessName)"
                $file = $null
                try { $file = $proc.Path } catch { }
                Assert-That (-not ($file -and $file.StartsWith("$env:SystemRoot\", [StringComparison]::OrdinalIgnoreCase))) "The AI list includes a Windows program: $file"
            }
            # Stand-ins in folders like the real apps use. They are the dummy program under other names.
            $aiBase = Join-Path $stTemp 'ai'
            $files = [ordered]@{
                chat    = 'chat\ChatGPT.exe'                                                       # found by its name
                squirrel = 'AnthropicClaude\app-1.0\Claude.exe'                                    # Claude, older installer
                msix    = 'WindowsApps\Claude_1.0.0.0_x64__pzs8sxrjxfjjc\app\ClaudeHelper.exe'     # Claude, Store package (any program in it)
                openai  = 'WindowsApps\OpenAI.Codex_1.0.0.0_x64__2p2nqsd0c76g0\app\AnyName.exe'    # OpenAI, Store package
                copilot = 'WindowsApps\Microsoft.Copilot_1.0.0.0_x64__8wekyb3d8bbwe\Copilot.exe'
                cli     = 'cli\Claude.exe'                                                         # like Claude Code: must NOT be closed
                fake    = 'WindowsApps\Claude_1.0.0.0_x64__someoneelse\app\Fake.exe'               # another publisher: must NOT be closed
                plain   = 'plain\Notes.exe'                                                        # ordinary: must NOT be closed
            }
            $procs = @{}
            try {
                foreach ($name in @($files.Keys)) {
                    $full = Join-Path $aiBase $files[$name]
                    [void](New-Item -ItemType Directory -Path (Split-Path -Parent $full) -Force)
                    Copy-Item -LiteralPath $stDummy -Destination $full
                    $procs[$name] = Start-Process -FilePath $full -PassThru
                }
                Start-Sleep -Milliseconds 1500
                $ids = @($procs.Values | ForEach-Object { $_.Id })
                $got = @(Get-AiProcesses | Where-Object { $ids -contains $_.Id } | ForEach-Object { $_.Id })
                foreach ($name in 'chat', 'squirrel', 'msix', 'openai', 'copilot') {
                    Assert-That ($got -contains $procs[$name].Id) "$name was not found as an AI app"
                }
                foreach ($name in 'cli', 'fake', 'plain') {
                    Assert-That ($got -notcontains $procs[$name].Id) "$name was matched, but is not an AI app"
                }
                Assert-That ((Get-AiLabel $procs['msix']) -eq 'Claude') "Wrong label: $(Get-AiLabel $procs['msix'])"
                Assert-That ((Get-AiLabel $procs['openai']) -eq 'ChatGPT') "Wrong label: $(Get-AiLabel $procs['openai'])"
                Assert-That ((Get-AiLabel $procs['copilot']) -eq 'Copilot') "Wrong label: $(Get-AiLabel $procs['copilot'])"
                # Close them, but only these stand-ins: the search is narrowed to them.
                $mine = @($procs.Values | ForEach-Object { $_.Id })
                $realGet = ${function:Get-AiProcesses}
                & {
                    function Get-AiProcesses { @(& $realGet | Where-Object { $mine -contains $_.Id }) }
                    $script:CloseAi = $false
                    & $stRealStopAi
                    $procs['chat'].Refresh()
                    Assert-That (-not $procs['chat'].HasExited) 'AI apps were closed with the choice switched off'
                    $script:CloseAi = $true
                    & $stRealStopAi
                }
                foreach ($name in @($procs.Keys)) { $procs[$name].Refresh() }
                foreach ($name in 'chat', 'squirrel', 'msix', 'openai', 'copilot') {
                    Assert-That $procs[$name].HasExited "$name was not closed"
                }
                foreach ($name in 'cli', 'fake', 'plain') {
                    Assert-That (-not $procs[$name].HasExited) "$name was closed, but is not an AI app"
                }
            } finally {
                foreach ($name in @($procs.Keys)) { try { Stop-Process -Id $procs[$name].Id -Force -ErrorAction SilentlyContinue } catch { } }
                $script:CloseAi = $true
            }
        }

        Invoke-Case 'The AI apps choice is saved and reloaded' {
            Set-Content -LiteralPath $SettingsFile -Encoding UTF8 -Value '{ "version": 3, "modes": { "VR": {}, "Monitor": {} }, "apps": [] }'
            Import-Settings
            Assert-That $script:CloseAi 'Earlier settings should close AI apps'
            Open-Setup
            Assert-That $script:Ui.AiBox.IsChecked 'The box was not shown ticked'
            $script:Ui.AiBox.IsChecked = $false
            Select-NoScreenChange
            Invoke-Click $script:Ui.SaveButton
            Assert-That (-not $script:CloseAi) 'The choice was lost'
            Open-Setup
            Assert-That (-not $script:Ui.AiBox.IsChecked) 'The box was not shown empty'
            $script:Ui.AiBox.IsChecked = $true
            Select-NoScreenChange
            Invoke-Click $script:Ui.SaveButton
            Assert-That $script:CloseAi 'AI apps could not be switched on again'
        }

        Invoke-Case 'VR headset apps: found by name or folder, closed, and ticked choices respected' {
            foreach ($proc in @(Get-VrProcesses @())) {
                Assert-That ($proc.Id -ne $PID) 'The VR list includes Race Mode itself'
                Assert-That ($GameProcesses -notcontains $proc.ProcessName) "The VR list includes a game: $($proc.ProcessName)"
            }
            # Stand-ins: the dummy program under the real program names.
            $vrBase = Join-Path $stTemp 'vr'
            $files = [ordered]@{
                beyond = 'beyond\BeyondHID.exe'                                              # found by its name
                folder = 'steamapps\common\Bigscreen Beyond Driver\bin\AnyHelper.exe'        # anything in the Beyond folder
                steam  = 'steam\vrmonitor.exe'
                meta   = 'meta\OculusClient.exe'
                pimax  = 'Pimax\Runtime\pi_server.exe'
                other  = 'plain\pi_server.exe'                                               # same name elsewhere: must NOT be closed
                plain  = 'plain\Notes.exe'                                                   # ordinary: must NOT be closed
            }
            $procs = @{}
            try {
                foreach ($name in @($files.Keys)) {
                    $full = Join-Path $vrBase $files[$name]
                    [void](New-Item -ItemType Directory -Path (Split-Path -Parent $full) -Force)
                    Copy-Item -LiteralPath $stDummy -Destination $full
                    $procs[$name] = Start-Process -FilePath $full -PassThru
                }
                Start-Sleep -Milliseconds 1500
                $mine = @($procs.Values | ForEach-Object { $_.Id })
                $got = @(Get-VrProcesses @() | Where-Object { $mine -contains $_.Id } | ForEach-Object { $_.Id })
                foreach ($name in 'beyond', 'folder', 'steam', 'meta', 'pimax') {
                    Assert-That ($got -contains $procs[$name].Id) "$name was not found as a VR app"
                }
                foreach ($name in 'other', 'plain') {
                    Assert-That ($got -notcontains $procs[$name].Id) "$name was matched, but is not a VR app"
                }
                Assert-That ((Get-VrLabel $procs['folder']) -eq 'Bigscreen Beyond') "Wrong label: $(Get-VrLabel $procs['folder'])"

                # An app that stays open keeps its helpers. Leaving Steam open does not keep SteamVR.
                foreach ($vr in $VrApps) { if ($vr.Key) { Assert-That $Catalog.Contains($vr.Key) "Unknown app: $($vr.Key)" } }
                $Apps.Clear()
                foreach ($key in 'Steam', 'SteamVR', 'Pimax', 'Beyond', 'MetaLink') { $Apps[$key] = New-AppEntry $key '' }
                foreach ($try in @(@('Steam', ''), @('SteamVR', 'steam'), @('Pimax', 'pimax'), @('Beyond', 'beyond folder'), @('MetaLink', 'meta'))) {
                    $stays = @($try[1] -split ' ' | Where-Object { $_ })
                    $got = @(Get-VrProcesses @($try[0]) | Where-Object { $mine -contains $_.Id } | ForEach-Object { $_.Id })
                    foreach ($name in 'beyond', 'folder', 'steam', 'meta', 'pimax') {
                        Assert-That (($got -contains $procs[$name].Id) -ne ($stays -contains $name)) "With $($try[0]) left open, $name was handled wrongly"
                    }
                }

                # Meta is on the list here, ticked for Close All but not for a mode switch.
                $Apps.Clear()
                $Apps['my_meta'] = New-CustomEntry 'Meta' (Join-Path $vrBase $files['meta'])
                $Apps['my_meta'].CloseSwitch = $false
                $Apps['my_meta'].CloseAll = $true
                $script:AppOrder = @('my_meta')
                $realGet = ${function:Get-VrProcesses}
                & {
                    function Get-VrProcesses($Keep) { @(& $realGet $Keep | Where-Object { $mine -contains $_.Id }) }
                    $script:CloseVr = $false
                    & $stRealStopVr 'CloseAll' @()
                    $procs['beyond'].Refresh()
                    Assert-That (-not $procs['beyond'].HasExited) 'VR apps were closed with the choice switched off'
                    $script:CloseVr = $true
                    & $stRealStopVr 'CloseSwitch' @()
                    foreach ($name in @($procs.Keys)) { $procs[$name].Refresh() }
                    foreach ($name in 'beyond', 'folder', 'steam', 'pimax') {
                        Assert-That $procs[$name].HasExited "$name was not closed"
                    }
                    Assert-That (-not $procs['meta'].HasExited) 'An app not ticked for a mode switch was closed'
                    & $stRealStopVr 'CloseAll' @()
                    $procs['meta'].Refresh()
                    Assert-That $procs['meta'].HasExited 'Close All did not close the ticked VR app'
                }
                foreach ($name in 'other', 'plain') {
                    $procs[$name].Refresh()
                    Assert-That (-not $procs[$name].HasExited) "$name was closed, but is not a VR app"
                }
                Assert-That ($script:Problems -eq 0) 'Closing VR apps reported a problem'
            } finally {
                foreach ($name in @($procs.Keys)) { try { Stop-Process -Id $procs[$name].Id -Force -ErrorAction SilentlyContinue } catch { } }
                $script:CloseVr = $true
                $script:Problems = 0
                $Apps.Clear()
                $script:AppOrder = @()
            }
        }

        Invoke-Case 'The VR apps choice is saved and reloaded' {
            Set-Content -LiteralPath $SettingsFile -Encoding UTF8 -Value '{ "version": 3, "modes": { "VR": {}, "Monitor": {} }, "apps": [] }'
            Import-Settings
            Assert-That $script:CloseVr 'Earlier settings should close VR apps'
            Open-Setup
            Assert-That $script:Ui.VrBox.IsChecked 'The box was not shown ticked'
            $script:Ui.VrBox.IsChecked = $false
            Select-NoScreenChange
            Invoke-Click $script:Ui.SaveButton
            Assert-That (-not $script:CloseVr) 'The choice was lost'
            Open-Setup
            Assert-That (-not $script:Ui.VrBox.IsChecked) 'The box was not shown empty'
            $script:Ui.VrBox.IsChecked = $true
            Select-NoScreenChange
            Invoke-Click $script:Ui.SaveButton
            Assert-That $script:CloseVr 'VR apps could not be switched on again'
        }

        Invoke-Case 'Close All Apps asks about the screen only in VR' {
            $done = New-Object System.Collections.Generic.List[string]
            try {
                & {
                    function Invoke-CloseAll { $done.Add('close') }
                    function Invoke-SwitchScreen { $done.Add('screen') }
                    function Get-RunningGame { return $null }
                    function Get-LastMode { return $script:stMode }
                    function Test-ScreenOnly { return $script:stOnly }
                    function Get-CurrentScreen { return $script:stNow }
                    function Test-Close([int]$Asks, [string]$Steps, [string]$Why) {
                        $done.Clear(); $script:stAsked = 0
                        [void](Start-CloseAll)
                        Assert-That ($script:stAsked -eq $Asks) "$Why : asked $($script:stAsked) time(s)"
                        Assert-That (($done -join ',') -eq $Steps) "$Why : did '$($done -join ',')'"
                    }
                    Reset-Screens
                    $script:ScreenControl = $false
                    $script:stChoice = 'Switch'
                    $script:stOnly = $false
                    $script:stMode = 'VR'
                    $script:stNow = '800,600,60'
                    Test-Close 0 'close' 'No Monitor screen settings saved'
                    $Screens['VR'].Screen = '800,600,60'
                    $Screens['Monitor'].Screen = '640,480,60'
                    Test-Close 1 'screen' 'In VR, both chosen'
                    $script:stChoice = 'Close'
                    Test-Close 1 'close' 'In VR, just close chosen'
                    $script:stChoice = ''
                    Test-Close 1 '' 'In VR, cancelled'
                    $script:stChoice = 'Switch'
                    $script:stMode = 'Monitor'
                    Test-Close 0 'close' 'In Monitor mode'
                    $script:stMode = 'VR'
                    $script:stOnly = $true
                    Test-Close 0 'close' 'Already switched to the Monitor screen'
                    $script:stOnly = $false
                    $script:stMode = ''
                    Test-Close 1 'screen' 'No mode remembered, screen still set for VR'
                    $script:stNow = '640,480,60'
                    Test-Close 0 'close' 'No mode remembered, screen set for the monitor'
                }
            } finally { Reset-Screens; $script:stChoice = 'Close' }
        }

        Invoke-Case 'Your main monitor: as a mode, its own settings, as it is now, and with the side screens off' {
            $script:stWide = $true
            function Get-ScreenList { New-FakeRow $script:stWide }
            function Get-CurrentScreen { return '2560,1440,240' }
            function Get-CurrentScale { return '200' }
            function Get-NormalBoxes { return "$(Get-Choice $script:Ui.NormalPick)/$(Get-Choice $script:Ui.NormalScreen)/$(Get-Choice $script:Ui.NormalScale)/$([bool]$script:Ui.NormalSides.IsChecked)" }
            function Get-Saved { return (Get-Content -LiteralPath $SettingsFile -Raw -Encoding UTF8 | ConvertFrom-Json) }
            try {
                Set-Content -LiteralPath $SettingsFile -Encoding UTF8 -Value '{ "version": 4, "modeOrder": ["VR", "Monitor", "m1"], "modes": { "VR": { "name": "VR Gaming", "headset": true, "screen": "800,600,60", "scale": "100" }, "Monitor": { "name": "Monitor Gaming", "screen": "1920,1080,120", "scale": "150" }, "m1": { "name": "Triples", "screen": "2560,1440,120" } }, "apps": [] }'
                Import-Settings
                Update-Cards
                Assert-That ((Get-NormalMode) -eq 'Monitor' -and -not $Screens.ContainsKey($OwnScreen)) 'Earlier settings have another main monitor now'
                Assert-That ($script:Ui.SwitchCard.ToolTip -match '^Closes your apps' -and $script:Ui.SwitchCard.ToolTip -match '1920 x 1080  at 120 Hz, scaling 150%, as in Monitor Gaming') "It explains: $($script:Ui.SwitchCard.ToolTip)"

                # The boxes follow what is picked.
                Open-Setup
                Invoke-Click $script:Ui.OptionsButton
                Assert-That ((Get-NormalBoxes) -eq '/1920,1080,120/150/False') "Choose for me: $(Get-NormalBoxes)"
                Assert-That ($script:Ui.NormalSides.Visibility -eq 'Visible') 'The side screens cannot be chosen'
                $script:Ui.NormalPick.SelectedIndex = 3
                Assert-That ((Get-NormalBoxes) -eq 'm1/2560,1440,120//False') "As a mode: $(Get-NormalBoxes)"
                Assert-That ($null -eq $script:NormalOwn) 'Looking at a mode made settings of its own'
                # Changing one makes it your own, and leaves the mode alone.
                $script:Ui.NormalScale.SelectedIndex = [Array]::IndexOf([string[]]@($script:Ui.NormalScale.Tag), '125')
                Assert-That ((Get-NormalBoxes) -eq 'own/2560,1440,120/125/False') "Changed: $(Get-NormalBoxes)"
                Assert-That ($script:Drafts['m1'].Scale -eq '') 'It changed the mode too'
                # Another pick and back: yours is still there.
                $script:Ui.NormalPick.SelectedIndex = 0
                Assert-That ((Get-NormalBoxes) -eq '/1920,1080,120/150/False') "Back to Choose for me: $(Get-NormalBoxes)"
                $script:Ui.NormalPick.SelectedIndex = 4
                Assert-That ((Get-NormalBoxes) -eq 'own/2560,1440,120/125/False') "Yours again: $(Get-NormalBoxes)"
                Invoke-Click $script:Ui.NormalNow
                Assert-That ((Get-NormalBoxes) -eq 'own/2560,1440,240/200/False') "As it is now: $(Get-NormalBoxes)"
                Invoke-Click $script:Ui.OptionsDoneButton
                Invoke-Click $script:Ui.SaveButton
                Assert-That ((Get-NormalMode) -eq 'own' -and $Screens['own'].Screen -eq '2560,1440,240' -and $Screens['own'].Scale -eq '200' -and -not $Screens['own'].Headset) 'It was not saved'
                Assert-That (($ModeNames -join ',') -eq 'VR,Monitor,m1' -and $script:Ui.ModeList.Children.Count -eq 3 -and (Find-Mode 'own') -eq '') 'It became a mode'
                Assert-That (-not $script:ScreenControl) 'Side screens are switched although none has to go off'
                Assert-That ((Get-UsualMode) -eq 'Monitor') "Apps start as in $(Get-UsualMode)"
                Assert-That ($script:Ui.SwitchCard.ToolTip -match '2560 x 1440  at 240 Hz, scaling 200%' -and $script:Ui.SwitchCard.ToolTip -notmatch 'as in') "It explains: $($script:Ui.SwitchCard.ToolTip)"

                # Pressing the button uses it, and a mode with another screen counts as away from it.
                & {
                    $got = New-Object System.Collections.Generic.List[string]
                    function Set-RigDisplay($Want) { $got.Add("$($Want.Screen)/$($Want.Scale)"); return $true }
                    function Set-RigScreens([string]$ModeName) { $got.Add($ModeName); return $true }
                    Set-LastMode 'Monitor'
                    Assert-That (Test-AwayFromNormal) 'Monitor Gaming counts as the main monitor'
                    if (-not (Get-RunningGame)) {
                        Invoke-Click $script:Ui.SwitchCard
                        Assert-That (($got -join ' ') -eq 'own 2560,1440,240/200') "It did: $($got -join ' ')"
                        Assert-That (-not (Test-AwayFromNormal) -and (Get-ModeInEffect) -eq 'own') 'It does not count as back'
                    }
                }

                # Center screen only. The triples mode keeps all three, also when the sides are off right now.
                $script:Problems = 0
                $script:stWide = $false
                Open-Setup
                $script:Drafts['m1'].Triples = $true
                Invoke-Click $script:Ui.OptionsButton
                Assert-That ((Get-NormalBoxes) -eq 'own/2560,1440,240/200/False') "Opened again: $(Get-NormalBoxes)"
                Invoke-Click $script:Ui.NormalNow
                Assert-That $script:Ui.NormalSides.IsChecked 'It did not see that the side screens are off'
                $script:Ui.NormalSides.IsChecked = $false
                Invoke-Click $script:Ui.NormalSides
                Assert-That (-not @($script:NormalOwn.Off).Count) 'The side screens cannot be left on'
                $script:Ui.NormalSides.IsChecked = $true
                Invoke-Click $script:Ui.NormalSides
                Invoke-Click $script:Ui.OptionsDoneButton
                Invoke-Click $script:Ui.SaveButton
                $saved = Get-Saved
                Assert-That ($script:ScreenControl -and (@($Screens['own'].Off) -join ',') -eq 'test-screen-2,test-screen-3') "Off: $(@($Screens['own'].Off) -join ',')"
                Assert-That (-not @($saved.modes.m1.screensOff).Count) 'The triples mode lost its side screens'
                Assert-That ((@((Get-ScreenChange @(New-FakeRow) 'own').Off) -join ',') -eq 'test-screen-2,test-screen-3') 'The side screens would stay on'

                # A backup with nonsense in it, and settings an older version saved again.
                $script:BackupSkipped = @()
                $saved.normalScreen.screen = 'x'
                $clean = ConvertTo-CleanSettings $saved | ConvertFrom-Json
                Assert-That ($clean.normalScreen.screen -eq '' -and $clean.normalScreen.scale -eq '200') 'A damaged backup was not cleaned'
                # Cancel keeps nothing.
                Open-Setup
                Invoke-Click $script:Ui.OptionsButton
                $script:Ui.NormalPick.SelectedIndex = 1
                Invoke-Click $script:Ui.OptionsDoneButton
                Invoke-Click $script:Ui.CancelButton
                Assert-That ((Get-NormalMode) -eq 'own') 'Cancel changed the main monitor'
            } finally {
                $script:BackupSkipped = @()
                $script:Problems = 0
                Remove-Item -LiteralPath $SettingsFile, $StateFile, (Get-ScreenOnlyFile) -Force -ErrorAction SilentlyContinue
                $script:Triples = New-Triples
                $Apps.Clear()
                $script:AppOrder = @()
                Reset-Screens
                Update-Cards
            }
        }

        Invoke-Case 'With triples the main screen is called the center screen, and only then' {
            $was = $script:Triples
            try {
                $row = @(New-FakeRow)
                Assert-That ((Get-MainWord $row) -eq 'Main') 'Without triples it is called the center screen'
                $script:Triples = New-Triples
                $script:Triples.Allow = $true
                Assert-That ((Get-MainWord $row) -eq 'Center' -and (Get-MainWord @(New-FakeRow $false)) -eq 'Center') 'With triples it is not called the center screen'
                Assert-That ((Get-MainWord @(New-FakeScreens 1)) -eq 'Main') 'A single screen is called the center screen'
                $row[0].X = -9000
                Assert-That ((Get-MainWord $row) -eq 'Main') 'A screen on the side is called the center screen'
                $script:Triples.Surround = $true
                Assert-That ((Get-MainWord @(New-FakeRow)) -eq 'Main') 'With Surround it is called the center screen'
            } finally { $script:Triples = $was }
        }

        Invoke-Case 'Set as my main monitor: a tick for each mode, one at a time, the same as in Options' {
            try {
                Set-Content -LiteralPath $SettingsFile -Encoding UTF8 -Value '{ "version": 4, "modeOrder": ["VR", "Monitor", "m1"], "modes": { "VR": { "name": "VR Gaming", "headset": true, "screen": "800,600,60" }, "Monitor": { "name": "Monitor Gaming", "screen": "1920,1080,120", "scale": "150" }, "m1": { "name": "League", "screen": "2560,1440,120", "scale": "200" } }, "apps": [] }'
                Import-Settings
                Set-LastMode ''
                function Get-Ticks { return (@(foreach ($id in $script:DraftOrder) { Select-ModeTab $id; if ($script:Ui.MainTick.IsChecked) { $id } }) -join ',') }
                function Set-Tick([string]$Id, [bool]$On) { Select-ModeTab $Id; $script:Ui.MainTick.IsChecked = $On; Invoke-Click $script:Ui.MainTick }
                Open-Setup
                Assert-That ((Get-Ticks) -eq 'Monitor') "At first: $(Get-Ticks)"
                Select-ModeTab 'VR'
                Assert-That (-not $script:Ui.MainTick.IsEnabled -and $script:Ui.MainNote.Text -match 'VR mode.*now: Monitor Gaming') "A VR mode: $($script:Ui.MainNote.Text)"
                $script:Ui.HeadsetBox.IsChecked = $false
                Invoke-Click $script:Ui.HeadsetBox
                Assert-That $script:Ui.MainTick.IsEnabled 'Without a headset it cannot be ticked'
                $script:Ui.HeadsetBox.IsChecked = $true
                Invoke-Click $script:Ui.HeadsetBox
                Assert-That (-not $script:Ui.MainTick.IsEnabled) 'With a headset it can be ticked'
                # Off without another one to take its place: it stays, and says why.
                Set-Tick 'Monitor' $false
                Assert-That ($script:Ui.MainTick.IsChecked -and $script:Ui.MainNote.Text -match 'always has it') "Taken off: $($script:Ui.MainNote.Text)"
                Set-Tick 'm1' $true
                Assert-That ((Get-Ticks) -eq 'm1') "Ticked another: $(Get-Ticks)"
                Assert-That ($script:Ui.MainNote.Text -match 'closes all apps') "It explains: $($script:Ui.MainNote.Text)"
                # Options says the same, and the other way round.
                Invoke-Click $script:Ui.OptionsButton
                Assert-That ((Get-Choice $script:Ui.NormalPick) -eq 'm1' -and (Get-Choice $script:Ui.NormalScreen) -eq '2560,1440,120') 'Options shows another main monitor'
                $script:Ui.NormalScale.SelectedIndex = 1
                Invoke-Click $script:Ui.OptionsDoneButton
                Assert-That ((Get-Ticks) -eq '') "With its own settings: $(Get-Ticks)"
                Assert-That ($script:Ui.MainTick.ToolTip -match 'now: your own settings') "It says: $($script:Ui.MainTick.ToolTip)"
                Set-Tick 'm1' $true
                Invoke-Click $script:Ui.SaveButton
                Assert-That ((Get-NormalMode) -eq 'm1') "Saved: $(Get-NormalMode)"
                & {
                    $got = New-Object System.Collections.Generic.List[string]
                    function Set-RigDisplay($Want) { $got.Add("$($Want.Screen)/$($Want.Scale)"); return $true }
                    Set-LastMode 'VR'
                    if (-not (Get-RunningGame)) {
                        Invoke-Click $script:Ui.SwitchCard
                        Assert-That (($got -join ' ') -eq '2560,1440,120/200') "It went to: $($got -join ' ')"
                    }
                }
                # The mode with the tick is deleted: back to the usual one.
                Open-Setup
                Assert-That ((Get-Ticks) -eq 'm1') "Opened again: $(Get-Ticks)"
                Select-ModeTab 'm1'
                Invoke-Click $script:Ui.DeleteModeButton
                Assert-That ((Get-Ticks) -eq 'Monitor') "After deleting: $(Get-Ticks)"
                Invoke-Click $script:Ui.CancelButton
                Assert-That ((Get-NormalMode) -eq 'm1') 'Cancel changed the main monitor'
            } finally {
                $script:Problems = 0
                Remove-Item -LiteralPath $SettingsFile, $StateFile, (Get-ScreenOnlyFile) -Force -ErrorAction SilentlyContinue
                Reset-Screens
                Update-Cards
            }
        }

        Invoke-Case 'The Close All question: each button gives its answer, in this style' {
            foreach ($pair in @(@('BothButton', 'Switch'), @('OnlyButton', 'Close'), @('NoButton', ''))) {
                $ask = New-CloseBox
                $ask.Window.Show()
                $ask.Window.UpdateLayout()
                Update-Ui
                $button = $ask.Window.FindName($pair[0])
                Assert-That ($button.ActualWidth -ge 300 -and $button.ActualHeight -ge 30) "$($pair[0]) is squashed"
                if ($pair[0] -eq 'BothButton') {
                    $visual = $ask.Window.Content
                    $bitmap = [System.Windows.Media.Imaging.RenderTargetBitmap]::new([int]$visual.ActualWidth, [int]$visual.ActualHeight, 96, 96, [System.Windows.Media.PixelFormats]::Pbgra32)
                    $bitmap.Render($visual)
                    $png = New-Object System.Windows.Media.Imaging.PngBitmapEncoder
                    $png.Frames.Add([System.Windows.Media.Imaging.BitmapFrame]::Create($bitmap))
                    $stream = [System.IO.File]::Create((Join-Path $stResults 'close-all-question.png'))
                    try { $png.Save($stream) } finally { $stream.Dispose() }
                    # Every button must show as a button: its face has to differ from the box behind it.
                    foreach ($name in 'BothButton', 'OnlyButton') {
                        $part = $ask.Window.FindName($name)
                        $colours = foreach ($y in ($part.ActualHeight / 2), -5) {
                            $at = $part.TranslatePoint((New-Object System.Windows.Point(18, $y)), $visual)
                            $pixel = New-Object byte[] 4
                            $bitmap.CopyPixels((New-Object System.Windows.Int32Rect([int]$at.X, [int]$at.Y, 1, 1)), $pixel, 4, 0)
                            ,$pixel
                        }
                        $apart = 0
                        foreach ($i in 0, 1, 2) { $apart += [math]::Abs([int]$colours[0][$i] - [int]$colours[1][$i]) }
                        $least = $(if ($name -eq 'BothButton') { 60 } else { 6 })
                        Assert-That ($apart -ge $least) "$name cannot be seen (colour difference $apart)"
                    }
                }
                Invoke-Click $button
                Assert-That ($ask.Pick.Value -eq $pair[1]) "$($pair[0]) answered '$($ask.Pick.Value)'"
            }
        }

        # The cases above swap out the question and both closers to test one thing at a time. This one
        # presses the real cards with all three in place. The two searches are only narrowed to
        # stand-ins, so no real app on this PC is ever closed, and no screen is ever switched.
        Invoke-Case 'The real cards: Close All asks, then closes apps, headset apps and AI apps' {
            $realBase = Join-Path $stTemp 'real'
            $files = [ordered]@{
                beyond = 'beyond\BeyondHID.exe'
                folder = 'steamapps\common\Bigscreen Beyond Driver\bin\AnyHelper.exe'
                claude = 'AnthropicClaude\app-1.0\Claude.exe'
            }
            $script:stProcs = @{}
            $script:stMine = @()
            function Start-StandIns {
                foreach ($name in @($files.Keys)) {
                    if ($script:stProcs[$name]) { $script:stProcs[$name].Refresh(); if (-not $script:stProcs[$name].HasExited) { continue } }
                    $full = Join-Path $realBase $files[$name]
                    if (-not (Test-Path -LiteralPath $full)) {
                        [void](New-Item -ItemType Directory -Path (Split-Path -Parent $full) -Force)
                        Copy-Item -LiteralPath $stDummy -Destination $full
                    }
                    $script:stProcs[$name] = Start-Process -FilePath $full -PassThru
                    $script:stMine += $script:stProcs[$name].Id
                }
                Start-Sleep -Milliseconds 1500
            }
            function Assert-StandIns([string[]]$Gone, [string[]]$Left, [string]$Why) {
                foreach ($name in $Gone) { $script:stProcs[$name].Refresh(); Assert-That $script:stProcs[$name].HasExited "$Why : $name was not closed" }
                foreach ($name in $Left) { $script:stProcs[$name].Refresh(); Assert-That (-not $script:stProcs[$name].HasExited) "$Why : $name was closed" }
            }

            $keep = @{}
            foreach ($name in 'Get-VrProcesses', 'Get-AiProcesses', 'Stop-VrApps', 'Stop-AiApps', 'Read-CloseChoice', 'New-CloseBox', 'Set-RigDisplay', 'Set-RigScreens') {
                $keep[$name] = (Get-Item "function:$name").ScriptBlock
            }
            $script:stGetVr = $keep['Get-VrProcesses']
            $script:stGetAi = $keep['Get-AiProcesses']
            $script:stMakeBox = $keep['New-CloseBox']
            $script:stWanted = @()
            $script:stBox = $null
            $script:stPress = ''
            $script:stShown = 0
            $script:stTicks = 0
            $timer = New-Object System.Windows.Threading.DispatcherTimer
            $timer.Interval = [TimeSpan]::FromMilliseconds(300)
            $timer.Add_Tick({
                if (-not $script:stBox -or -not $script:stBox.Window.IsVisible) { return }
                $box = $script:stBox
                $script:stBox = $null
                $script:stShown++
                $box.Window.FindName($script:stPress).RaiseEvent((New-Object System.Windows.RoutedEventArgs([System.Windows.Controls.Primitives.ButtonBase]::ClickEvent)))
                if ($box.Window.IsVisible) { $box.Window.Close() }
            })
            try {
                Set-Item function:script:Get-VrProcesses { param($Keep) @(& $script:stGetVr $Keep | Where-Object { $script:stMine -contains $_.Id }) }
                Set-Item function:script:Get-AiProcesses { @(& $script:stGetAi | Where-Object { $script:stMine -contains $_.Id }) }
                Set-Item function:script:Stop-VrApps $stRealStopVr
                Set-Item function:script:Stop-AiApps $stRealStopAi
                Set-Item function:script:Read-CloseChoice $stRealChoice
                Set-Item function:script:New-CloseBox { $script:stBox = & $script:stMakeBox; return $script:stBox }
                Set-Item function:script:Set-RigDisplay { param($Want) $script:stWanted += [string]$Want.Screen; return $true }
                Set-Item function:script:Set-RigScreens { param($ModeName) return $true }

                $Apps.Clear()
                $Apps['my_dummy'] = New-CustomEntry 'Dummy' $stDummy
                $script:AppOrder = @('my_dummy')
                Reset-Screens
                $Screens['VR'].Screen = '800,600,60'
                $Screens['Monitor'].Screen = '640,480,60'
                $script:Configured = $true
                $script:CloseVr = $true
                $script:CloseAi = $true
                $others = @(Get-RigProcesses | Where-Object { $_.ProcessName -ne 'RaceModeDummy' })
                Assert-That ($others.Count -eq 0) 'Stopped for safety: other programs matched the dummy'
                $timer.Start()

                foreach ($answer in @(
                    @{ Press = 'BothButton'; Closes = $true;  Screen = $true },
                    @{ Press = 'OnlyButton'; Closes = $true;  Screen = $false },
                    @{ Press = 'NoButton';   Closes = $false; Screen = $false })) {
                    $press = $answer.Press
                    Set-LastMode ''
                    Invoke-Click (Get-ModeCard 'VR')
                    Assert-That (Get-DummyId) "$press : VR Gaming did not open the app"
                    Start-StandIns
                    $script:Ui.LogBox.Clear()
                    $script:stWanted = @()
                    $script:stShown = 0
                    $script:stPress = $press
                    $script:Problems = 0
                    Invoke-Click $script:Ui.CloseCard
                    Assert-That ($script:stShown -eq 1) "$press : the question was shown $($script:stShown) time(s)"
                    Assert-That ($script:Problems -eq 0) "$press : a problem was reported: $($script:Ui.LogBox.Text)"
                    if ($answer.Closes) {
                        Assert-StandIns @('beyond', 'folder', 'claude') @() $press
                        Assert-That (-not (Get-DummyId)) "$press : the listed app was not closed"
                        foreach ($line in 'All closed.', 'VR apps closed.', 'AI apps closed.') {
                            Assert-That ($script:Ui.LogBox.Text.Contains($line)) "$press : the log does not say '$line'"
                        }
                    } else {
                        Assert-StandIns @() @('beyond', 'folder', 'claude') $press
                        Assert-That (Get-DummyId) 'Cancel closed the listed app'
                    }
                    $switched = $script:stWanted -contains '640,480,60'
                    Assert-That ($switched -eq $answer.Screen) "$press : screen switched = $switched"
                }

                # Monitor Gaming closes them too.
                Start-StandIns
                $script:Problems = 0
                Invoke-Click (Get-ModeCard 'Monitor')
                Assert-That ($script:Problems -eq 0) "Monitor Gaming reported a problem: $($script:Ui.LogBox.Text)"
                Assert-StandIns @('beyond', 'folder', 'claude') @() 'Monitor Gaming'
            } finally {
                $timer.Stop()
                foreach ($name in @($keep.Keys)) { Set-Item "function:script:$name" $keep[$name] }
                foreach ($id in $script:stMine) { Stop-Process -Id $id -Force -ErrorAction SilentlyContinue }
                Stop-Dummy 'RaceModeDummy'
                Reset-Screens
                Set-LastMode ''
                $script:Problems = 0
                $Apps.Clear()
                $script:AppOrder = @()
            }
        }

        Invoke-Case 'Nothing on the main screen is cut off, with the longest names and the most modes' {
            $cut = New-Object System.Collections.Generic.List[string]
            try {
                Reset-Screens
                $script:Configured = $true
                $script:ModeNames = @(1..$MaxModes | ForEach-Object { "m$_" })
                $Screens.Clear()
                $names = 'WWWWWWWWWWWWWWWWWWWWWW', 'Le Mans 24 hours at night', 'iRacing VR', 'gypsy jumping quickly', 'I', ([string][char]0x00C5 + 'ngstr' + [char]0x00F6 + 'm Q_y & <co>')
                $longest = $Sims.Keys | Sort-Object { $Sims[$_].Name.Length } | Select-Object -Last 1
                $taken = @()
                foreach ($n in 0..($MaxModes - 1)) {
                    $name = Get-FreeName $names[$n % $names.Count] $taken
                    $taken += $name
                    Assert-That ($name.Length -le $MaxModeName) "'$name' is longer than a name may be"
                    $mode = New-Mode $name $ModeIcons[$n % $ModeIcons.Count]
                    $mode.Screen = '7680,2160,240'
                    $mode.Sim = $longest
                    $Screens["m$($n + 1)"] = $mode
                }
                Set-HomeView 'Apps'
                foreach ($last in '', 'm1', 'm2') {
                    Set-LastMode $last
                    if ($last -eq 'm2') { Set-Content -LiteralPath (Get-QuietFile) -Value '{}' }
                    foreach ($text in 'Something needs a look', "$(Get-ModeName 'm1') is ready", "Switching to $(Get-ModeName 'm1')...", 'New version available. See the top of the window.') {
                        Update-Cards
                        $script:Ui.StatusText.Text = $text
                        $script:Window.UpdateLayout()
                        Update-Ui
                        foreach ($word in @(Get-CutText $script:Window.Content)) { $cut.Add("$word (in use: '$last')") }
                    }
                    Save-Picture (Join-Path $stResults "long-names-$(if ($last) { $last } else { 'none' }).png")
                }
            } finally {
                Remove-Item -LiteralPath (Get-QuietFile) -Force -ErrorAction SilentlyContinue
                $script:Ui.StatusText.Text = 'Pick a mode'
                Reset-Screens
                Set-LastMode ''
                Update-Cards
            }
            Assert-That ($cut.Count -eq 0) "Cut off: $(($cut | Select-Object -Unique) -join '; ')"
        }

        Invoke-Case 'LMU graphics: each mode keeps its own, on a pretend LMU folder' {
            $lmu = Join-Path $stTemp 'lmu'
            $file = [System.IO.Path]::Combine($lmu, 'UserData', 'player', 'Settings.JSON')
            $log = [System.IO.Path]::Combine($lmu, 'UserData', 'Log', 'trace.txt')
            [void](New-Item -ItemType Directory -Path (Split-Path -Parent $file), (Split-Path -Parent $log) -Force)
            $start = "{`r`n  `"Other`":{ `"Shadows`":9 },`r`n  `"Graphic Options`":{`r`n    `"Shadows`":3,`r`n    `"Shadows#`":`"0=Off {a} 4=Ultra`",`r`n    `"Motion blur`":1,`r`n    `"HUD`":2`r`n  }`r`n}`r`n"
            function Set-Text([string]$Text) { [System.IO.File]::WriteAllBytes($file, $LmuEncoding.GetBytes($Text)) }
            function Get-Text { return $LmuEncoding.GetString([System.IO.File]::ReadAllBytes($file)) }
            function Set-LmuRan([string]$Flag) {
                Start-Sleep -Milliseconds 100
                Set-Content -LiteralPath $log -Value "start`r`nCommand line: LMU.exe $Flag"
            }
            Set-Text $start
            try {
                $script:LmuFolderOverride = $lmu
                $script:LmuSwap = $false
                Switch-LmuGraphics 'VR'
                Assert-That ((Get-Text) -ceq $start -and -not (Test-Path -LiteralPath (Get-LmuStoreFile))) 'Something happened with the box off'
                $script:LmuSwap = $true
                Switch-LmuGraphics 'Monitor'
                Assert-That ((Get-Text) -ceq $start) 'The first time should change nothing'
                Switch-LmuGraphics 'VR'
                Set-Text ($start.Replace('"Shadows":3', '"Shadows":1'))      # changed in the game, in VR
                Set-LmuRan '+VR'
                Switch-LmuGraphics 'Monitor'
                Assert-That ((Get-Text) -ceq $start) "Monitor did not get its own graphics back: $(Get-Text)"
                Switch-LmuGraphics 'VR'
                Assert-That ((Get-Text) -ceq $start.Replace('"Shadows":3', '"Shadows":1')) 'The VR change was lost, or another part of the file changed'
                Set-LmuRan ''                                               # run on the monitor while VR was in
                Set-Text ($start.Replace('"Shadows":3', '"Shadows":2'))
                Switch-LmuGraphics 'Monitor'
                Switch-LmuGraphics 'VR'
                Assert-That ((Get-Text) -match '"Shadows":1,') 'A monitor run overwrote the VR graphics'
                Assert-That (@(Get-ChildItem -LiteralPath (Join-Path $SettingsDir 'LMU backups')).Count -ge 1) 'No backup was made'
                # Tuned in VR, VR pressed again, then run once on the monitor without switching.
                Set-Text ($start.Replace('"Shadows":3', '"Shadows":0'))
                Set-LmuRan '+VR'
                Switch-LmuGraphics 'VR'
                Set-LmuRan ''
                Switch-LmuGraphics 'Monitor'
                Switch-LmuGraphics 'VR'
                Assert-That ((Get-Text) -match '"Shadows":0,') 'What was tuned in VR was lost'
                Set-Text '{ "nothing": 1 }'
                $before = $script:Problems
                Switch-LmuGraphics 'Monitor'
                Assert-That ((Get-Text) -ceq '{ "nothing": 1 }' -and $script:Problems -gt $before) 'A file without graphics was changed or not reported'
                $script:Problems = $before
                $stNotes.Clear()
            } finally {
                $script:LmuSwap = $false
                $script:LmuFolderOverride = Join-Path $stTemp 'no lmu'
                Remove-Item -LiteralPath (Get-LmuStoreFile) -Force -ErrorAction SilentlyContinue
            }
        }

        $stIni = "//[[gMa1.002f (c)2016    ]] [[            ]]`r`n[COMPONENTS]`r`nVideoGUID=00002684-0000`r`nVideoDriver=0`r`nVideoResW=2560`r`nVideoResH=1440`r`nVideoRefreshRate=240`r`nVideoMode=42`r`nVideoRefresh=0`r`nWindowedMode=0`r`nBorderless=1`r`nMSAA=4`r`nSubViews=0`r`nUseSubViewParams=1`r`nWorkaroundFlags=0`r`nViewParams=(0.540, 0.340, 0.600, 15.000, 0.037) // screen width (m), screen height (m), eye distance (m), side angle (deg), bezel gap (m)`r`nLeftView=(0.540, 0.340, 0.600, 15.000, 0.037)`r`nRightView=(0.540, 0.340, 0.600, 15.000, 0.037)`r`nPreferredGPU=-1`r`nCustomVidRes=(0, 0)`r`nMinimumVidRes=(800, 600)`r`n`r`n[INSTALL]`r`nInstallFrom=`r`n"

        # The layout of a real one.
        $stIrMonitor = "[AutoCfg]`nVersion=1                                       `t; Version of this file`n`n[Display]`nwindowedYPos=50                                 `t; Window top left corner in windowed mode`nwindowedXPos=100                                `t; Window top left corner in windowed mode`nwindowedWidth=2560                              `t; windowed mode width`nwindowedMaximized=0                             `t; Window is maximized in windowed mode`nwindowedHeight=1440                             `t; windowed mode height`nwindowedAlignment=1                             `t; windowed mode alignment: 0 - none, 1 - center, 2 - top left`nRefreshRate=75.000                              `t; Refresh Rate`nfullScreenWidth=2560                            `t; full screen Window's width`nfullScreenHeight=1440                           `t; full screen Window's height`nfullScreen=1                                    `t; fullscreen?`ndeviceIdx=0                                     `t; which adapter`nborder=1                                        `t; window border?`n`n[MonitorSetup]`nBezelProtectionPct=7                            `t; 0-10: % of screen width`nMonitorType=0                                   `t; 0=flat or 1=curved`nNumMonitors=1                                   `t; 1 or 3`nEnableSMPSurround=0                             `t; 0=off 1=Enable Simultaneous Multi-Projection via GPU`nRenderViewPerMonitor=0                          `t; 0=off 1=separate view on each monitor`nViewingDist=700                                 `t; (mm) Distance from eyes to center of monitor`nMonitorWidth=610                                `t; (mm) total width of each monitor (screen + bezels)`nScreenWidth=597                                 `t; (mm) usable width of each screen (no bezels)`nScreenAngles=0                                  `t; (deg) side monitor angle, 10=slight, 65=max`n`n[Replay Graphics]`nMSAASamples=4                                   `t; samples`n"
        $stIrApp = "[Graphics DX11]`nbrowserIsMaximized=0                            `t; x`n`n[View]`ncockpitLookAngle=65.000000                      `t; Angle`ndrivingCamFOV=58.000000                         `t; driving camera field of view`nvirtualMirrorFOV=120.000000                     `t; virtual mirror field of view`n"
        Invoke-Case 'LMU triples: three screens in, one screen back, on a pretend LMU folder' {
            function Get-ScreenList { return @($script:stRow) }
            $lmu = Join-Path $stTemp "lmu [3] $([char]0xE9)"
            $file = [System.IO.Path]::Combine($lmu, 'UserData', 'Config_DX11.ini')
            [void][System.IO.Directory]::CreateDirectory((Split-Path -Parent $file))
            function Set-Text([string]$Text) { [System.IO.File]::WriteAllBytes($file, $LmuEncoding.GetBytes($Text)) }
            function Get-Text { return $LmuEncoding.GetString([System.IO.File]::ReadAllBytes($file)) }
            function Test-Problem([string]$Say, [string]$Why) {
                $before = $script:Problems
                $was = Get-Text
                $script:Ui.LogBox.Clear()
                Switch-LmuScreens 'm1'
                Assert-That ($script:Problems -eq $before + 1 -and $script:Ui.LogBox.Text -match $Say) "${Why}: '$($script:Ui.LogBox.Text)'"
                Assert-That ((Get-Text) -ceq $was) "${Why}: the file was changed"
                $script:Problems = $before
                $stNotes.Clear()
            }
            $culture = [System.Threading.Thread]::CurrentThread.CurrentCulture
            $script:stRow = @(New-FakeRow)
            try {
                Reset-Screens
                $script:ModeNames = @('VR', 'Monitor', 'm1')
                $Screens['m1'] = New-Mode 'Triples'
                $Screens['m1'].Triples = $true
                Set-Text $stIni
                $script:LmuFolderOverride = $lmu
                $script:Triples = New-Triples
                Switch-LmuScreens 'm1'
                Assert-That ((Get-Text) -ceq $stIni -and -not (Test-Path -LiteralPath (Get-TriplesStoreFile))) 'Something happened without permission'
                # Some countries write a comma in numbers. LMU does not.
                [System.Threading.Thread]::CurrentThread.CurrentCulture = [System.Globalization.CultureInfo]::GetCultureInfo('nl-NL')
                $script:Triples = ConvertTo-Triples (ConvertFrom-Json '{ "allow": true, "size": 27, "distance": 60, "angle": 55.5, "gap": 1 }')
                Assert-That $script:Triples.Allow 'The permission was not read'
                Switch-LmuScreens 'Monitor'
                Assert-That ((Get-Text) -ceq $stIni) 'A mode for one screen changed the file while nothing was set'
                Switch-LmuScreens 'm1'
                $five = '(0.598, 0.336, 0.600, 55.500, 0.010)'
                $three = $stIni.Replace('VideoResW=2560', 'VideoResW=7680').Replace('VideoRefreshRate=240', 'VideoRefreshRate=0').Replace('WindowedMode=0', 'WindowedMode=1').Replace('Borderless=1', 'Borderless=0').Replace('SubViews=0', 'SubViews=2').Replace('(0.540, 0.340, 0.600, 15.000, 0.037)', $five).Replace('CustomVidRes=(0, 0)', 'CustomVidRes=(7680, 1440)')
                Assert-That ((Get-Text) -ceq $three) "Triples are not right: $(Get-Text)"
                Assert-That ([System.IO.File]::ReadAllText("${file}_old") -ceq $stIni) 'The original was not kept'
                Assert-That (@(Get-ChildItem -LiteralPath (Join-Path $SettingsDir $LmuBackups) -Filter 'Config_DX11-*.ini').Count -ge 1) 'No backup was made'
                Switch-LmuScreens 'm1'
                Assert-That ((Get-Text) -ceq $three) 'A second time changed something'
                # Fine-tuned in LMU, and another setting changed there.
                $tuned = $three.Replace('55.500', '57.250').Replace('VideoMode=42', 'VideoMode=73').Replace('MSAA=4', 'MSAA=8')
                Set-Text $tuned
                Switch-LmuScreens 'Monitor'
                Assert-That ((Get-Text) -ceq $stIni.Replace('MSAA=4', 'MSAA=8')) "One screen did not come back: $(Get-Text)"
                Switch-LmuScreens 'm1'
                Assert-That ((Get-Text) -ceq $tuned) 'What was fine-tuned in LMU was lost'
                Switch-LmuScreens 'VR'
                Assert-That ((Get-Text) -ceq $stIni.Replace('MSAA=4', 'MSAA=8')) 'A VR mode did not get one screen back'
                # Changed for one screen in LMU: that is what comes back the next time.
                Set-Text $stIni.Replace('VideoResW=2560', 'VideoResW=1920')
                Switch-LmuScreens 'm1'
                Switch-LmuScreens 'Monitor'
                Assert-That ((Get-Text) -match 'VideoResW=1920') 'A change for one screen was lost'
                # Other numbers in Setup win from what was fine-tuned.
                $script:Triples.Angle = 40.0
                Switch-LmuScreens 'm1'
                Assert-That ((Get-Text) -match '0\.600, 40\.000, 0\.010') 'New numbers were not used'
                # LMU turned it off by itself.
                Set-Text (Get-Text).Replace('SubViews=2', 'SubViews=0').Replace('VideoResW=7680', 'VideoResW=1176')
                Switch-LmuScreens 'm1'
                Assert-That ((Get-Text) -match 'SubViews=2' -and (Get-Text) -match 'VideoResW=7680') 'It was not set again'
                Assert-That ([System.IO.File]::ReadAllText("${file}_old") -ceq $stIni) 'The original was written over'
                Switch-LmuScreens 'Monitor'
                Assert-That (-not (Test-Path -LiteralPath "$file.racemode") -and (Read-TriplesStore).InPlace -eq '') 'Something was left behind'

                $script:stRow = @(New-FakeRow $false)
                Test-Problem 'three screens that are on' 'Side screens off'
                $script:stRow = @(New-FakeRow)
                $script:stRow[2].Width = 1920
                Test-Problem 'same resolution' 'Another size'
                $script:stRow = @(New-FakeRow)
                $script:stRow[2].X = 0
                $script:stRow[2].Y = -1440
                Test-Problem 'side by side' 'One above the other'
                $script:stRow = @(New-FakeRow | Select-Object -First 1)
                $script:stRow[0].Width = 7680
                Test-Problem 'Surround' 'Surround is on'
                # With Surround: one wide screen, borderless, and the bezels already behind the picture or not.
                Set-Text $stIni
                $script:Triples.Surround = $true
                $script:Triples.Angle = 55.5
                Switch-LmuScreens 'm1'
                $joined = $stIni.Replace('VideoResW=2560', 'VideoResW=7680').Replace('SubViews=0', 'SubViews=2').Replace('(0.540, 0.340, 0.600, 15.000, 0.037)', $five)
                Assert-That ((Get-Text) -ceq $joined) "With Surround: $(Get-Text)"
                $script:stRow[0].Width = 7768
                Switch-LmuScreens 'm1'
                Assert-That ((Get-Text) -match 'VideoResW=7768' -and (Get-Text) -match '\(0\.605, 0\.336, 0\.600, 55\.500, 0\.000\)') "Bezel corrected: $(Get-Text)"
                Set-Text (Get-Text).Replace('55.500', '54.000').Replace('Borderless=1', 'Borderless=0')
                $kept = Get-Text
                Switch-LmuScreens 'Monitor'
                Assert-That ((Get-Text) -ceq $stIni) "One screen did not come back after Surround: $(Get-Text)"
                Switch-LmuScreens 'm1'
                Assert-That ((Get-Text) -ceq $kept) 'What was fine-tuned with Surround was lost'
                Switch-LmuScreens 'Monitor'
                $script:stRow = @(New-FakeRow)
                Test-Problem 'is not on' 'Surround is off'
                $script:Triples.Surround = $false
                Remove-Item -LiteralPath (Get-TriplesStoreFile) -Force
                foreach ($pair in @(7680, 1440, 2560), @(5840, 1080, 1920), @(10320, 1440, 3440), @(11520, 2160, 3840), @(15360, 1440, 5120)) {
                    Assert-That ((Get-JoinedOne $pair[0] $pair[1]) -eq $pair[2]) "$($pair[0]) x $($pair[1]) is not three of $($pair[2])"
                }
                $script:stRow = @(New-FakeRow)
                Set-ItemProperty -LiteralPath $file -Name IsReadOnly -Value $true
                Test-Problem 'read-only' 'A read-only file'
                Set-ItemProperty -LiteralPath $file -Name IsReadOnly -Value $false
                Assert-That ((Read-TriplesStore).InPlace -eq '') 'It thinks triples are in'
                $lock = [System.IO.File]::Open($file, 'Open', 'Read', 'Read')
                try { Test-Problem 'was not changed' 'A file in use' } finally { $lock.Dispose() }
                foreach ($bad in '', 'nothing', $stIni.Replace('SubViews=0', 'SubViews=maybe'), ($stIni + "SubViews=2`r`n"), $stIni.Replace('LeftView', 'Left')) {
                    Set-Text $bad
                    Test-Problem 'was not changed' 'A file it does not know'
                }
                Set-Text $stIni
                Remove-Item -LiteralPath "${file}_old" -Force
                Switch-LmuScreens 'm1'
                Set-Text ((Get-Text).Replace('MSAA=4', 'MSAA=2'))
                Restore-LmuOriginal $file
                Assert-That ((Get-Text) -ceq $stIni -and -not (Test-Path -LiteralPath "${file}_old") -and -not $script:Triples.Allow) 'The original did not come back'
                Import-Triples
                Assert-That (-not $script:Triples.Allow -and $script:Triples.Size -eq 27) 'That was not remembered'
                Switch-LmuScreens 'm1'
                Assert-That ((Get-Text) -ceq $stIni) 'It was edited again without the tick'
                # Set for triples by hand before Race Mode.
                Set-Text $three
                $script:Triples.Allow = $true
                Switch-LmuScreens 'm1'
                Switch-LmuScreens 'Monitor'
                Assert-That ((Get-Text) -match 'VideoResW=2560\r' -and (Get-Text) -match 'SubViews=0\r' -and (Get-Text) -match 'Borderless=1\r') "No single screen for someone with triples: $(Get-Text)"
                # Set by hand after Race Mode had it on one screen: your own one screen comes back, not a made-up one.
                Set-Text $stIni
                Switch-LmuScreens 'm1'
                Switch-LmuScreens 'Monitor'
                Set-Text $three
                Switch-LmuScreens 'm1'
                Switch-LmuScreens 'Monitor'
                Assert-That ((Get-Text) -ceq $stIni) "Set by hand in between, your one screen was lost: $(Get-Text)"
                # Without its original next to it, triples are never kept as the original.
                Switch-LmuScreens 'm1'
                Remove-Item -LiteralPath "${file}_old" -Force -ErrorAction SilentlyContinue
                $script:Triples.Distance += 1
                Switch-LmuScreens 'm1'
                Assert-That (-not (Test-Path -LiteralPath "${file}_old")) 'Triples were kept as the original'
                $script:Triples.Distance -= 1
                Switch-LmuScreens 'Monitor'
                # First with Surround, then without: the other modes do not get what was three screens wide.
                foreach ($width in 7680, 7768) {
                    Remove-Item -LiteralPath (Get-TriplesStoreFile) -Force
                    Set-Text $three.Replace('VideoResW=7680', "VideoResW=$width")
                    $script:Triples.Surround = $true
                    $script:stRow = @(New-FakeRow | Select-Object -First 1)
                    $script:stRow[0].Width = $width
                    Switch-LmuScreens 'm1'
                    Switch-LmuScreens 'Monitor'
                    Assert-That ((Get-Text) -match "VideoResW=$width\r") 'With Surround the wide screen should stay'
                    Switch-LmuScreens 'm1'
                    $script:Triples.Surround = $false
                    $script:stRow = @(New-FakeRow)
                    Switch-LmuScreens 'm1'
                    Switch-LmuScreens 'Monitor'
                    Assert-That ((Get-Text) -match 'VideoResW=2560\r' -and (Get-Text) -match 'SubViews=0\r') "From Surround ($width) to without: $(Get-Text)"
                    # The same when the other mode is pressed first.
                    Remove-Item -LiteralPath (Get-TriplesStoreFile) -Force
                    Set-Text $three.Replace('VideoResW=7680', "VideoResW=$width")
                    $script:Triples.Surround = $true
                    $script:stRow = @(New-FakeRow | Select-Object -First 1)
                    $script:stRow[0].Width = $width
                    Switch-LmuScreens 'm1'
                    $script:Triples.Surround = $false
                    $script:stRow = @(New-FakeRow $false)
                    Switch-LmuScreens 'Monitor'
                    Assert-That ((Get-Text) -match 'VideoResW=2560\r' -and (Get-Text) -match 'SubViews=0\r') "Straight from Surround ($width) to one screen: $(Get-Text)"
                    $script:stRow = @(New-FakeRow)
                }
                # Set wide by hand, but not quite right: your own one screen still comes back.
                Remove-Item -LiteralPath (Get-TriplesStoreFile) -Force
                Set-Text $stIni
                Switch-LmuScreens 'm1'
                Switch-LmuScreens 'Monitor'
                Set-Text $three.Replace('SubViews=2', 'SubViews=0')
                Switch-LmuScreens 'm1'
                Switch-LmuScreens 'Monitor'
                Assert-That ((Get-Text) -ceq $stIni) "Half set by hand, your one screen was lost: $(Get-Text)"
                Set-Text $stIni
                Remove-Item -LiteralPath (Get-TriplesStoreFile) -Force
                # Not set back when asked, changed by you, and allowed again: yours is left alone.
                Switch-LmuScreens 'm1'
                $mine = $stIni.Replace('VideoRefreshRate=240', 'VideoRefreshRate=144')
                Set-Text $mine
                $was = Copy-Triples $script:Triples
                $was.Allow = $false
                $script:Triples.Told = $true
                Complete-Triples $was
                Switch-LmuScreens 'Monitor'
                Assert-That ((Get-Text) -ceq $mine) 'What you changed yourself was written over'
                # LMU was moved while its lines were in.
                Switch-LmuScreens 'm1'
                Move-Item -LiteralPath $file -Destination "$file.gone"
                $before = $script:Problems
                Switch-LmuScreens 'Monitor'
                Assert-That ($script:Problems -eq $before) 'A copy that is gone is no problem'
                Assert-That (@(Get-TriplesFacts) -join "`n" -match 'NOT FOUND') 'Check apps does not say it is gone'
                Move-Item -LiteralPath "$file.gone" -Destination $file
                Switch-LmuScreens 'Monitor'
                Assert-That ((Get-Text) -match 'VideoResW=2560\r') 'It was not set back once the file was there again'
                # Moved for good, with its lines in: they go back there too.
                Set-Text $stIni
                Remove-Item -LiteralPath (Get-TriplesStoreFile) -Force
                Switch-LmuScreens 'm1'
                $moved = Join-Path $stTemp 'moved lmu\UserData\Config_DX11.ini'
                [void][System.IO.Directory]::CreateDirectory((Split-Path -Parent $moved))
                Move-Item -LiteralPath $file -Destination $moved
                $script:Triples.File = $moved
                Switch-LmuScreens 'Monitor'
                Assert-That ([System.IO.File]::ReadAllText($moved) -ceq $stIni) 'In its new place it was not set back'
                $script:Triples.File = ''
                Move-Item -LiteralPath $moved -Destination "$file.gone"
                # Another copy of LMU, pointed to while triples are in: the first one is set back.
                Move-Item -LiteralPath "$file.gone" -Destination $file
                Set-Text $stIni
                Remove-Item -LiteralPath (Get-TriplesStoreFile) -Force
                Switch-LmuScreens 'm1'
                $second = Join-Path $stTemp 'second lmu\UserData\Config_DX11.ini'
                [void][System.IO.Directory]::CreateDirectory((Split-Path -Parent $second))
                [System.IO.File]::WriteAllText($second, $stIni)
                $script:Triples.File = $second
                Set-ItemProperty -LiteralPath $file -Name IsReadOnly -Value $true
                Switch-LmuScreens 'm1'
                Set-ItemProperty -LiteralPath $file -Name IsReadOnly -Value $false
                Assert-That ((Read-TriplesStore).File -eq $file -and [System.IO.File]::ReadAllText($second) -ceq $stIni) 'The first copy was forgotten while it could not be set back'
                $script:Problems = 0
                $stNotes.Clear()
                Switch-LmuScreens 'm1'
                Assert-That ((Get-Text) -ceq $stIni -and [System.IO.File]::ReadAllText($second) -match 'VideoResW=7680') 'The first copy was left as it was'
                Switch-LmuScreens 'Monitor'
                Assert-That ([System.IO.File]::ReadAllText($second) -ceq $stIni) 'The second copy was not set back'
                $script:Triples.File = ''
                # A real switch, through the mode itself.
                Set-Text $stIni
                $script:Configured = $true
                Set-LastMode 'Monitor'
                Invoke-RigMode 'm1'
                Assert-That ((Get-Text) -match 'VideoResW=7680') 'The mode did not set LMU'
                Invoke-RigMode 'm1'
                Invoke-RigMode 'Monitor'
                Assert-That ((Get-Text) -ceq $stIni) 'The other mode did not set it back'
                Invoke-RigMode 'm1'
                $script:NormalMode = 'Monitor'
                Assert-That (Test-AwayFromNormal) 'Close All Apps would not offer to go back'
                Set-LastMode ''
                Assert-That (Test-AwayFromNormal) 'Close All Apps would not offer to go back the second time'
                Invoke-SwitchScreen
                Assert-That ((Get-Text) -ceq $stIni) 'Back to normal screen did not set it back'
            } finally {
                [System.Threading.Thread]::CurrentThread.CurrentCulture = $culture
                Remove-Item -LiteralPath (Get-TriplesFile), (Get-TriplesStoreFile), $StateFile, (Get-ScreenOnlyFile) -Force -ErrorAction SilentlyContinue
                $script:Triples = New-Triples
                $script:LmuFolderOverride = Join-Path $stTemp 'no lmu'
                Reset-Screens
            }
        }

        Invoke-Case 'The Triples screen: finds or asks for the file, checks the numbers, makes a mode, saves and cancels' {
            $script:stRow = @(New-FakeRow)
            function Get-ScreenList { return @($script:stRow) }
            function Get-MonitorInches { return $null }
            $lmu = Join-Path $stTemp 'lmu page'
            $file = [System.IO.Path]::Combine($lmu, 'UserData', 'Config_DX11.ini')
            $elsewhere = [System.IO.Path]::Combine($stTemp, 'odd place', 'UserData', 'Config_DX11.ini')
            foreach ($one in $file, $elsewhere) { [void][System.IO.Directory]::CreateDirectory((Split-Path -Parent $one)) }
            [System.IO.File]::WriteAllText($elsewhere, $stIni)
            $other = Join-Path $stTemp 'odd place\other.ini'
            Set-Content -LiteralPath $other -Value 'x'
            function Open-Page { Open-Setup; Select-NoScreenChange; Invoke-Click $script:Ui.TriplesButton; Assert-That ($script:Ui.TriplesPage.Visibility -eq 'Visible') 'The screen did not open' }
            function Assert-Stays([string]$Say) { Invoke-Click $script:Ui.TriplesDoneButton; Assert-That ($script:Ui.TriplesPage.Visibility -eq 'Visible' -and $script:Ui.TriplesNote.Text -match $Say) "Done should say '$Say', it says '$($script:Ui.TriplesNote.Text)'" }
            try {
                Reset-Screens
                $Screens['Monitor'].Sim = 'LMU'
                $script:LmuFolderOverride = $lmu
                $script:stHelped = 0
                $script:stPlace = ''
                Open-Page
                Assert-That ($script:Ui.TriplesPath.Text -match '^Not found' -and $script:Ui.TriplesOriginal.Visibility -eq 'Collapsed' -and -not $script:Ui.TriplesAllow.IsChecked) 'Without the file it should say so, with the box off'
                $new = @($script:Ui.TriplesModes.Children | Where-Object { $_.Uid -eq '+' })[0]
                Assert-That ($new.IsChecked -and @($script:Ui.TriplesModes.Children).Count -eq 2) 'A new mode should be suggested, and Monitor offered'
                $script:Ui.TriplesAllow.IsChecked = $true
                Assert-Stays 'settings file'
                Invoke-Click $script:Ui.TriplesBrowse          # cancelled
                $script:stPlace = $other
                Invoke-Click $script:Ui.TriplesBrowse
                Assert-That ($script:Ui.TriplesNote.Text -match 'not the right file') 'Another file was taken'
                $script:stPlace = $elsewhere
                Invoke-Click $script:Ui.TriplesBrowse
                Assert-That ($script:Ui.TriplesPath.Text -eq $elsewhere) 'The file you showed it is not used'
                Assert-Stays 'size of one monitor'
                foreach ($bad in 'abc', '3', '500', '-27', '1e3') { $script:Ui.TriplesSize.Text = $bad; Assert-Stays 'size of one monitor' }
                $script:Ui.TriplesSize.Text = '27'
                $script:Ui.TriplesDistance.Text = '23,62'
                Assert-Stays 'angle'
                Assert-That ($script:Ui.TriplesHint.Text -match '7680 x 1440' -and $script:Ui.TriplesHint.Text -match 'About \d\d degrees') "The hint: $($script:Ui.TriplesHint.Text)"
                $script:Ui.TriplesAngle.Text = '55'
                Assert-Stays 'gap'
                $script:Ui.TriplesGap.Text = '0.4'
                Invoke-Click $script:Ui.TriplesCm
                Assert-That ($script:Ui.TriplesDistance.Text -match '^60\D?0?$' -and $script:Ui.TriplesSize.Text -eq '27') "In cm: $($script:Ui.TriplesDistance.Text)"
                Invoke-Click $script:Ui.TriplesInch
                Assert-That ([math]::Abs($script:TriplesDraft.Distance - 59.9948) -lt 0.001 -and [math]::Abs($script:TriplesDraft.Gap - 1.016) -lt 0.001) "Changing the unit changed the number: $($script:TriplesDraft.Distance)"
                $new.IsChecked = $false
                Assert-Stays 'Tick the mode'
                $new.IsChecked = $true
                Assert-That ($script:Ui.TriplesSidesOff.Visibility -eq 'Visible' -and -not $script:Ui.TriplesSidesOff.IsChecked) 'The choice for the side screens is wrong'
                $script:Ui.TriplesSidesOff.IsChecked = $true
                Invoke-Click $script:Ui.TriplesDoneButton
                Assert-That ($script:Ui.SetupPage.Visibility -eq 'Visible' -and $script:DraftOrder.Count -eq 3) 'Done did not go back with a new mode'
                Assert-That (-not (Test-Path -LiteralPath (Get-TriplesFile))) 'It was saved before Save'
                Assert-That ([System.IO.File]::ReadAllText($elsewhere) -ceq $stIni) 'Setup changed the file'
                Assert-That ($script:Ui.ModeNameBox.Text -eq 'Triples' -and (Get-Choice $script:Ui.ModeSim) -eq 'LMU') "The new mode is not shown: $($script:Ui.ModeNameBox.Text)"
                Select-NoScreenChange
                Invoke-Click $script:Ui.SaveButton
                $made = @($ModeNames | Where-Object { $Screens[$_].Name -eq 'Triples' })
                Assert-That ($made.Count -eq 1 -and $Screens[$made[0]].Triples -and -not $Screens['Monitor'].Triples) 'The mode was not saved'
                Assert-That (-not $Screens[$made[0]].Off.Count -and $Screens['Monitor'].Off.Count -eq 2 -and -not $Screens['VR'].Off.Count) "Side screens: $($Screens['Monitor'].Off -join ',')"
                Assert-That ($script:Triples.Allow -and $script:Triples.File -eq $elsewhere -and $script:Triples.Told -and $script:stHelped -eq 1) "Saved: $(Format-ShareJson (Format-Triples $script:Triples)), help shown $($script:stHelped) times"
                Assert-That ((Get-ModeDetail $made[0]) -match 'triples') 'The card does not say so'

                # Again, with the side screens off as in the other mode.
                $script:stRow = @(New-FakeRow $false)
                Open-Page
                Assert-That ($script:Ui.TriplesAllow.IsChecked -and $script:Ui.TriplesSidesOff.IsChecked -and $script:Ui.TriplesHint.Text -match 'off now') "It does not show what was saved. $($script:Ui.TriplesHint.Text)"
                Assert-That (-not @($script:Ui.TriplesModes.Children)[0].IsChecked) 'Another new mode is suggested'
                $script:Ui.TriplesAngle.Text = '10'
                @($script:Ui.TriplesModes.Children | Where-Object { $_.Uid -eq 'Monitor' })[0].IsChecked = $true
                Invoke-Click $script:Ui.TriplesBackButton
                Select-NoScreenChange
                Invoke-Click $script:Ui.SaveButton
                Assert-That ($script:Triples.Angle -eq 55 -and -not $Screens['Monitor'].Triples -and $Screens['Monitor'].Off.Count -eq 2 -and $script:stHelped -eq 1) 'Cancel kept something'
                Open-Page
                $script:Ui.TriplesAngle.Text = '50'
                $script:Ui.TriplesSidesOff.IsChecked = $false
                Invoke-Click $script:Ui.TriplesDoneButton
                Select-NoScreenChange
                Invoke-Click $script:Ui.SaveButton
                Assert-That ($script:Triples.Angle -eq 50 -and -not $Screens['Monitor'].Off.Count -and [math]::Abs($script:Triples.Distance - 59.9948) -lt 0.001) 'A change was not saved, or another number moved'

                # With Surround: noticed by itself the first time, chosen by hand after that.
                Open-Page
                Assert-That ($script:Ui.TriplesApart.Tag -eq 'On' -and $script:Ui.TriplesSidesOff.Visibility -eq 'Visible') 'Without Surround is not shown'
                Invoke-Click $script:Ui.TriplesJoined
                Assert-That ($script:Ui.TriplesJoined.Tag -eq 'On' -and $script:Ui.TriplesApart.Tag -ne 'On' -and $script:Ui.TriplesSidesOff.Visibility -eq 'Collapsed' -and $script:Ui.TriplesHint.Text -match 'does not see Surround') "Surround: $($script:Ui.TriplesHint.Text)"
                Invoke-Click $script:Ui.TriplesBackButton
                Invoke-Click $script:Ui.CancelButton
                $script:Triples.Allow = $false
                $script:stRow = @(New-FakeRow | Select-Object -First 1)
                $script:stRow[0].Width = 7768
                Open-Page
                Assert-That ($script:Ui.TriplesJoined.Tag -eq 'On' -and $script:Ui.TriplesHint.Text -match '7768 x 1440.*bezel corrected') "Surround was not noticed: $($script:Ui.TriplesHint.Text)"
                Assert-That (@(Get-TriplesHelp) -join ' ' -match 'Mode to Borderless') 'The steps are not those for Surround'
                Invoke-Click $script:Ui.TriplesBackButton
                Invoke-Click $script:Ui.CancelButton
                $script:Triples.Allow = $true

                # In use, then the permission is taken away: it asks, and puts back what was there.
                $script:stRow = @(New-FakeRow)
                Switch-LmuScreens $made[0]
                Assert-That ([System.IO.File]::ReadAllText($elsewhere) -match 'VideoResW=7680') 'Triples did not go in'
                Open-Page
                Assert-That ($script:Ui.TriplesOriginal.Visibility -eq 'Visible') 'There is no way back to the original'
                $script:Ui.TriplesAllow.IsChecked = $false
                Invoke-Click $script:Ui.TriplesDoneButton
                Select-NoScreenChange
                $script:stYes = $true
                Invoke-Click $script:Ui.SaveButton
                Assert-That ([System.IO.File]::ReadAllText($elsewhere) -ceq $stIni -and -not $script:Triples.Allow) 'It was not set back'

                # Put my original back.
                $script:Triples.Allow = $true
                $Screens[$made[0]].Triples = $true
                Switch-LmuScreens $made[0]
                Open-Page
                $script:stYes = $false
                Invoke-Click $script:Ui.TriplesOriginal
                Assert-That ([System.IO.File]::ReadAllText($elsewhere) -match 'VideoResW=7680') 'It did not wait for a yes'
                $script:stYes = $true
                Invoke-Click $script:Ui.TriplesOriginal
                Assert-That ([System.IO.File]::ReadAllText($elsewhere) -ceq $stIni -and -not $script:Ui.TriplesAllow.IsChecked -and $script:Ui.TriplesOriginal.Visibility -eq 'Collapsed') 'The original is not back'
                Invoke-Click $script:Ui.TriplesBackButton
                Select-NoScreenChange
                Invoke-Click $script:Ui.SaveButton
                Assert-That (-not $script:Triples.Allow) 'Save switched it on again'

                Assert-That (-not $Screens[$made[0]].Triples) 'A mode still has triples without the permission'
                # And on again, for a mode that is there already.
                Open-Page
                $script:Ui.TriplesAllow.IsChecked = $true
                foreach ($tick in $script:Ui.TriplesModes.Children) { $tick.IsChecked = ($tick.Uid -eq $made[0]) }
                Invoke-Click $script:Ui.TriplesDoneButton
                Select-NoScreenChange
                Invoke-Click $script:Ui.SaveButton
                Assert-That ($script:Triples.Allow -and $Screens[$made[0]].Triples -and $ModeNames.Count -eq 3 -and $script:stHelped -eq 1) 'It could not be switched on again'

                # A backup brings it along, a shared mode does not.
                $files = (Read-ShareText (New-BackupText)).Files
                $back = ConvertTo-Triples (ConvertFrom-Json $files['triples.json'])
                Assert-That ($back.Allow -and $back.Angle -eq 50 -and $back.File -eq $elsewhere -and (ConvertFrom-Json $files['settings.json']).modes.($made[0]).triples) 'The backup does not have it'
                Assert-That ((New-ShareText $Screens[$made[0]] @()) -cnotmatch '"triples"\s*:') 'A shared mode says something about triples'
                foreach ($bad in '{ "allow": true }', '{ "allow": true, "size": "27", "distance": 60, "angle": 55, "gap": 1 }', '{ "allow": true, "size": 27, "distance": 60, "angle": 555, "gap": 1 }', '[]', '3') {
                    Assert-That (-not (ConvertTo-Triples (ConvertFrom-Json $bad)).Allow) "On without what it needs: $bad"
                }
                Assert-That (-not (ConvertTo-Triples (ConvertFrom-Json '{ "file": "C:\\Windows\\win.ini" }')).File) 'A backup can point it to another file'
            } finally {
                $script:stPlace = ''
                $script:stYes = $false
                if ($script:Ui.HomePage.Visibility -ne 'Visible') { Close-Setup }
                Remove-Item -LiteralPath $SettingsFile, $StateFile, (Get-TriplesFile), (Get-TriplesStoreFile) -Force -ErrorAction SilentlyContinue
                $script:Triples = New-Triples
                $script:LmuFolderOverride = Join-Path $stTemp 'no lmu'
                Reset-Screens
                Clear-Settings
            }
        }

        Invoke-Case 'The Triples screen follows the screens as they are now, and the side screens follow the modes' {
            $script:stRow = @(New-FakeRow)
            function Get-ScreenList { return @($script:stRow) }
            function Get-MonitorInches { return $null }
            function Get-MonitorFacts($Screen) { return @{ Name = ''; Code = ''; Inches = $null } }
            function Select-Modes([string[]]$Ids) { foreach ($tick in $script:Ui.TriplesModes.Children) { $tick.IsChecked = ($Ids -contains $tick.Uid) } }
            function Get-Sides([string]$Id) { return ('test-screen-2', 'test-screen-3' | ForEach-Object { [bool]$script:Drafts[$Id].Chips[$_] }) -join ',' }
            $lmu = Join-Path $stTemp 'lmu for the screens'
            [void][System.IO.Directory]::CreateDirectory((Join-Path $lmu 'UserData'))
            [System.IO.File]::WriteAllText((Join-Path $lmu 'UserData\Config_DX11.ini'), $stIni)
            $script:LmuFolderOverride = $lmu
            try {
                Reset-Screens
                $script:Triples = New-Triples
                Open-Setup
                Select-NoScreenChange
                Add-ModeDraft
                $second = $script:SetupMode
                # Triples in one mode, the side screens off in the other. Then the two change places.
                Open-TriplesPage
                $script:Ui.TriplesAllow.IsChecked = $true
                foreach ($pair in @('Size', '27'), @('Distance', '24'), @('Angle', '55'), @('Gap', '0.3')) { $script:Ui["Triples$($pair[0])"].Text = $pair[1] }
                Select-Modes 'Monitor'
                $script:Ui.TriplesSidesOff.IsChecked = $true
                Invoke-Click $script:Ui.TriplesDoneButton
                Assert-That ((Get-Sides 'Monitor') -eq 'True,True' -and (Get-Sides $second) -eq 'False,False') "First: $(Get-Sides 'Monitor') and $(Get-Sides $second). $($script:Ui.TriplesNote.Text)"
                Open-TriplesPage
                Assert-That $script:Ui.TriplesSidesOff.IsChecked 'It does not show that the side screens are off'
                Select-Modes $second
                Invoke-Click $script:Ui.TriplesDoneButton
                Assert-That ((Get-Sides 'Monitor') -eq 'False,False' -and (Get-Sides $second) -eq 'True,True') "Changed places: $(Get-Sides 'Monitor') and $(Get-Sides $second)"
                # Surround is turned on while Setup is open.
                Open-TriplesPage
                Invoke-Click $script:Ui.TriplesJoined
                Assert-That ($script:Ui.TriplesHint.Text -match 'does not see Surround') "Before: $($script:Ui.TriplesHint.Text)"
                $script:stRow = @(New-FakeRow | Select-Object -First 1)
                $script:stRow[0].Width = 7680
                Invoke-Click $script:Ui.TriplesJoined
                Assert-That ($script:Ui.TriplesHint.Text -match '7680 x 1440 together') "After: $($script:Ui.TriplesHint.Text)"
                Invoke-Click $script:Ui.TriplesBackButton
                Invoke-Click $script:Ui.CancelButton
                # With a fourth screen it cannot know which two are the sides, so it promises nothing.
                foreach ($more in $false, $true) {
                    $script:stRow = @(New-FakeRow $false)
                    if ($more) { $tv = @(New-FakeRow $false)[2]; $tv.Id = 'test-screen-4'; $tv.Number = 4; $script:stRow += $tv }
                    Open-Setup
                    Open-TriplesPage
                    Assert-That (($script:Ui.TriplesHint.Text -match 'turns them on for triples') -ne $more) "$($script:stRow.Count) screens: $($script:Ui.TriplesHint.Text)"
                    Invoke-Click $script:Ui.TriplesBackButton
                    Invoke-Click $script:Ui.CancelButton
                }
            } finally {
                if ($script:Ui.HomePage.Visibility -ne 'Visible') { Close-Setup }
                Remove-Item -LiteralPath $SettingsFile, $StateFile, (Get-TriplesFile), (Get-TriplesStoreFile) -Force -ErrorAction SilentlyContinue
                $script:Triples = New-Triples
                $script:LmuFolderOverride = Join-Path $stTemp 'no lmu'
                Reset-Screens
                Clear-Settings
            }
        }

        Invoke-Case 'iRacing triples: three screens in, one screen back, with its field of view, on a pretend iRacing folder' {
            function Get-ScreenList { return @($script:stRow) }
            $folder = Join-Path $stTemp "iracing [3] $([char]0xE9)"
            $file = Join-Path $folder 'rendererDX11Monitor.ini'
            $app = Join-Path $folder 'app.ini'
            [void][System.IO.Directory]::CreateDirectory($folder)
            function Set-Both([string]$Monitor = $stIrMonitor, [string]$Rest = $stIrApp) { [System.IO.File]::WriteAllText($file, $Monitor); [System.IO.File]::WriteAllText($app, $Rest) }
            function Get-Mon { return [System.IO.File]::ReadAllText($file) }
            function Get-App { return [System.IO.File]::ReadAllText($app) }
            function Get-Line([string]$Key) { return [regex]::Match((Get-Mon) + (Get-App), "(?m)^$Key=(\S+)").Groups[1].Value }
            function Edit-Line([string]$Text, [string]$Key, [string]$Value) { return [regex]::Replace($Text, "(?m)^$Key=\S+ *", "$Key=$($Value.PadRight(47 - $Key.Length))") }
            function Test-Problem([string]$Say, [string]$Why) {
                $before = $script:Problems
                $was = (Get-Mon) + (Get-App)
                $script:Ui.LogBox.Clear()
                Switch-Triples 'm1'
                Assert-That ($script:Problems -eq $before + 1 -and $script:Ui.LogBox.Text -match $Say) "${Why}: '$($script:Ui.LogBox.Text)'"
                Assert-That (((Get-Mon) + (Get-App)) -ceq $was) "${Why}: a file was changed"
                Assert-That ((Read-IrStore).InPlace -eq '') "${Why}: it thinks triples are in"
                $script:Problems = $before
                $stNotes.Clear()
            }
            $culture = [System.Threading.Thread]::CurrentThread.CurrentCulture
            $script:stRow = @(New-FakeRow)
            try {
                Reset-Screens
                $script:ModeNames = @('VR', 'Monitor', 'm1')
                $Screens['m1'] = New-Mode 'Triples'
                $Screens['m1'].Triples = $true
                Set-Both
                $script:IrFolderOverride = $folder
                $script:Triples = New-Triples
                Switch-Triples 'm1'
                Assert-That ((Get-Mon) -ceq $stIrMonitor -and -not (Test-Path -LiteralPath (Get-IrStoreFile))) 'Something happened without permission'
                [System.Threading.Thread]::CurrentThread.CurrentCulture = [System.Globalization.CultureInfo]::GetCultureInfo('nl-NL')
                $script:Triples = ConvertTo-Triples (ConvertFrom-Json '{ "iracing": true, "size": 27, "distance": 60, "angle": 55, "gap": 1 }')
                Assert-That ($script:Triples.IrAllow -and -not $script:Triples.Allow) 'The permission was not read'
                Switch-Triples 'Monitor'
                Assert-That ((Get-Mon) -ceq $stIrMonitor -and -not (Test-Path -LiteralPath "${file}_old")) 'A mode for one screen changed something'
                Switch-Triples 'm1'
                $three = $stIrMonitor
                foreach ($pair in @('windowedXPos', '-2560'), @('windowedYPos', '0'), @('windowedWidth', '7680'), @('windowedAlignment', '0'), @('fullScreen', '0'), @('border', '0'), @('NumMonitors', '3'), @('RenderViewPerMonitor', '1'),
                    @('ViewingDist', '600'), @('MonitorWidth', '618'), @('ScreenWidth', '598'), @('ScreenAngles', '55')) { $three = Edit-Line $three $pair[0] $pair[1] }
                Assert-That ((Get-Mon) -ceq $three) "Triples are not right: $(Get-Mon)"
                Assert-That ((Get-Line 'drivingCamFOV') -match '^16\d\.\d{6}$' -and (Get-App) -ceq (Edit-Line $stIrApp 'drivingCamFOV' (Get-Line 'drivingCamFOV'))) "The field of view: $(Get-Line 'drivingCamFOV')"
                $wideApp = Get-App
                Assert-That ([System.IO.File]::ReadAllText("${file}_old") -ceq $stIrMonitor -and [System.IO.File]::ReadAllText("${app}_old") -ceq $stIrApp) 'The originals were not kept'
                Assert-That (@(Get-ChildItem -LiteralPath (Join-Path $SettingsDir $IrBackups)).Count -ge 2) 'No backup was made'
                Switch-Triples 'm1'
                Assert-That ((Get-Mon) -ceq $three -and (Get-App) -ceq $wideApp) 'A second time changed something'
                Switch-Triples 'Monitor'
                Assert-That ((Get-Mon) -ceq $stIrMonitor -and (Get-App) -ceq $stIrApp) "One screen did not come back: $(Get-Mon)"
                # Fine-tuned in iRacing, and other settings changed there. On one screen another field of view.
                Switch-Triples 'm1'
                $tuned = Edit-Line (Edit-Line $three 'ScreenAngles' '57') 'MSAASamples' '8'
                $tunedApp = Edit-Line (Edit-Line $stIrApp 'drivingCamFOV' '151.250000') 'cockpitLookAngle' '70.000000'
                Set-Both $tuned $tunedApp
                Switch-Triples 'VR'
                Assert-That ((Get-Mon) -ceq (Edit-Line $stIrMonitor 'MSAASamples' '8') -and (Get-Line 'drivingCamFOV') -eq '58.000000' -and (Get-Line 'cockpitLookAngle') -eq '70.000000') 'A VR mode did not get one screen back, or lost another setting'
                Set-Both (Get-Mon) (Edit-Line (Get-App) 'drivingCamFOV' '61.000000')
                Switch-Triples 'm1'
                Assert-That ((Get-Mon) -ceq $tuned -and (Get-App) -ceq $tunedApp) 'What was fine-tuned in iRacing was lost'
                Switch-Triples 'Monitor'
                Assert-That ((Get-Line 'drivingCamFOV') -eq '61.000000') 'The new field of view for one screen was lost'
                # Its window follows the screens, and it is set again when iRacing changed it.
                $script:stRow | ForEach-Object { $_.X += 2560 }
                Switch-Triples 'm1'
                Assert-That ((Get-Line 'windowedXPos') -eq '0') 'The window does not follow the screens'
                $script:stRow = @(New-FakeRow)
                Set-Both $stIrMonitor (Get-App)
                Switch-Triples 'm1'
                Assert-That ((Get-Line 'windowedWidth') -eq '7680' -and (Get-Line 'windowedXPos') -eq '-2560') 'It was not set again'
                $script:Triples.Angle = 80.0
                Switch-Triples 'm1'
                Assert-That ((Get-Line 'ScreenAngles') -eq '65') 'More than iRacing takes'
                $script:Triples.Angle = 55.0
                Switch-Triples 'Monitor'

                # Its own window is closed for a change and opened again, and left alone when nothing changes.
                $script:stKilled = 0
                $script:stStarted = ''
                function Start-Process { param($FilePath, $WorkingDirectory) $script:stStarted = $FilePath }
                function New-Window { $one = [pscustomobject]@{ Path = 'C:\x\iRacingUI.exe'; MainWindowHandle = [IntPtr]::Zero }; $one | Add-Member -MemberType ScriptMethod -Name Kill -Value { $script:stIrWindow = @(); $script:stKilled++ }; return $one }
                $script:stIrWindow = @(New-Window)
                Switch-Triples 'm1'
                Assert-That ($script:stKilled -eq 1 -and $script:stStarted -eq 'C:\x\iRacingUI.exe' -and (Get-Line 'NumMonitors') -eq '3') 'The window was not closed and opened again'
                $script:stIrWindow = @(New-Window)
                Switch-Triples 'm1'
                Assert-That ($script:stKilled -eq 1) 'The window was closed for nothing'
                $script:stIrWindow = @()
                Switch-Triples 'Monitor'

                # app.ini in use on the way back: neither goes back, and the next time both do.
                $one = (Get-Mon) + (Get-App)
                Switch-Triples 'm1'
                $wide = (Get-Mon) + (Get-App)
                $problems = $script:Problems
                $lock = [System.IO.File]::Open($app, 'Open', 'ReadWrite', 'None')
                try { Switch-Triples 'Monitor' } finally { $lock.Dispose() }
                Assert-That (((Get-Mon) + (Get-App)) -ceq $wide -and $script:Problems -eq $problems + 1 -and (Read-IrStore).InPlace -eq 'triples') 'With app.ini in use only half went back'
                $script:Problems = $problems
                $stNotes.Clear()
                Switch-Triples 'Monitor'
                Assert-That (((Get-Mon) + (Get-App)) -ceq $one) 'The next time it did not go back'
                # Stopped halfway on the way in: the field of view of one screen is not taken for tuning.
                Switch-Triples 'm1'
                $fov = Get-Line 'drivingCamFOV'
                Set-Both (Get-Mon) (Edit-Line (Get-App) 'drivingCamFOV' '61.000000')
                Switch-Triples 'm1'
                Assert-That ((Get-Line 'drivingCamFOV') -eq $fov) "Triples kept the field of view of one screen: $(Get-Line 'drivingCamFOV')"
                Switch-Triples 'Monitor'
                # What was tuned before comes back then.
                Switch-Triples 'm1'
                Set-Both (Get-Mon) (Edit-Line (Get-App) 'drivingCamFOV' '151.250000')
                Switch-Triples 'm1'
                Set-Both (Get-Mon) (Edit-Line (Get-App) 'drivingCamFOV' '61.000000')
                Switch-Triples 'm1'
                Assert-That ((Get-Line 'drivingCamFOV') -eq '151.250000') "The tuned field of view was lost: $(Get-Line 'drivingCamFOV')"
                Set-Both (Get-Mon) (Edit-Line (Get-App) 'drivingCamFOV' $fov)
                Switch-Triples 'Monitor'
                # The original cannot be put back halfway either.
                Switch-Triples 'm1'
                Set-ItemProperty -LiteralPath $app -Name IsReadOnly -Value $true
                $why = ''
                try { Restore-IrOriginal $file } catch { $why = "$_" }
                Set-ItemProperty -LiteralPath $app -Name IsReadOnly -Value $false
                Assert-That ($why -match 'read-only' -and $script:Triples.IrAllow -and (Get-Line 'NumMonitors') -eq '3' -and (Test-Path -LiteralPath "${file}_old")) "The original went back halfway: $why"
                Set-ItemProperty -LiteralPath $file -Name IsReadOnly -Value $true
                $why = ''
                try { Restore-IrOriginal $file } catch { $why = "$_" }
                Set-ItemProperty -LiteralPath $file -Name IsReadOnly -Value $false
                Assert-That ($why -match 'read-only' -and (Get-Line 'drivingCamFOV') -eq $fov -and (Test-Path -LiteralPath "${app}_old")) "Only app.ini went back: $why, $(Get-Line 'drivingCamFOV')"
                Switch-Triples 'Monitor'

                # Without app.ini_old its field of view still goes back with the original.
                Switch-Triples 'm1'
                $keep = [System.IO.File]::ReadAllBytes("${file}_old"), [System.IO.File]::ReadAllBytes("${app}_old")
                Remove-Item -LiteralPath "${app}_old" -Force
                Restore-IrOriginal $file
                Assert-That ((Get-Line 'drivingCamFOV') -eq '61.000000' -and (Get-Line 'NumMonitors') -eq '1') "The field of view stayed: $(Get-Line 'drivingCamFOV')"
                [System.IO.File]::WriteAllBytes("${file}_old", $keep[0])
                [System.IO.File]::WriteAllBytes("${app}_old", $keep[1])
                $script:Triples.IrAllow = $true

                # The original: the whole monitor file, and only the field of view of app.ini.
                Restore-IrOriginal $file
                Assert-That ((Get-Mon) -ceq $stIrMonitor -and (Get-App) -ceq (Edit-Line $stIrApp 'cockpitLookAngle' '70.000000') -and -not (Test-Path -LiteralPath "${file}_old") -and -not (Test-Path -LiteralPath "${app}_old")) 'The original did not come back'
                Import-Triples
                Assert-That (-not $script:Triples.IrAllow -and $script:Triples.Size -eq 27) 'That was not remembered'
                Switch-Triples 'm1'
                Assert-That ((Get-Mon) -ceq $stIrMonitor) 'It was edited again without the tick'

                # What can go wrong. Both files change, or neither.
                $script:Triples.IrAllow = $true
                Remove-Item -LiteralPath (Get-IrStoreFile) -Force
                Set-Both
                foreach ($locked in $file, $app) {
                    Set-ItemProperty -LiteralPath $locked -Name IsReadOnly -Value $true
                    Test-Problem 'read-only' "Read-only: $locked"
                    Set-ItemProperty -LiteralPath $locked -Name IsReadOnly -Value $false
                    $lock = [System.IO.File]::Open($locked, 'Open', 'Read', 'Read')
                    try { Test-Problem 'was not changed' "In use: $locked" } finally { $lock.Dispose() }
                }
                foreach ($bad in '', 'nothing', $stIrMonitor.Replace('[MonitorSetup]', '[Other]'), ($stIrMonitor + "`n[MonitorSetup]`nNumMonitors=3`n"), (Edit-Line $stIrMonitor 'ScreenAngles' 'maybe')) {
                    Set-Both $bad
                    Test-Problem 'was not changed' 'A file it does not know'
                }
                Set-Both
                $script:stRow = @(New-FakeRow $false)
                Test-Problem 'three screens that are on' 'Side screens off'
                $script:stRow = @(New-FakeRow)
                Remove-Item -LiteralPath $app -Force
                $script:Ui.LogBox.Clear()
                Switch-Triples 'm1'
                Assert-That ([System.IO.File]::ReadAllText($file) -ceq $three -and $script:Ui.LogBox.Text -match 'press Compute') 'Without app.ini the rest should still go in'
                Switch-Triples 'Monitor'
                Assert-That ([System.IO.File]::ReadAllText($file) -ceq $stIrMonitor) 'Without app.ini it did not come back'

                # Set for triples by hand before Race Mode, then with Surround.
                Remove-Item -LiteralPath (Get-IrStoreFile) -Force
                Set-Both $three $wideApp
                Switch-Triples 'm1'
                Switch-Triples 'Monitor'
                Assert-That ((Get-Line 'NumMonitors') -eq '1' -and (Get-Line 'windowedWidth') -eq '2560' -and [double](Get-Line 'drivingCamFOV') -lt 60) "No single screen for someone with triples: $(Get-Mon)"
                # The same after Race Mode had it on one screen: your own one screen comes back.
                Set-Both
                Switch-Triples 'm1'
                Switch-Triples 'Monitor'
                Set-Both $three $wideApp
                Switch-Triples 'm1'
                Switch-Triples 'Monitor'
                Assert-That ((Get-Mon) -ceq $stIrMonitor -and (Get-App) -ceq $stIrApp) "Set by hand in between, your one screen was lost: $(Get-Mon)"
                $script:Triples.Surround = $true
                $script:stRow = @(New-FakeRow | Select-Object -First 1)
                $script:stRow[0].Width = 7768
                Remove-Item -LiteralPath (Get-IrStoreFile) -Force
                Set-Both
                Switch-Triples 'm1'
                Assert-That ((Get-Line 'windowedXPos') -eq '0' -and (Get-Line 'windowedWidth') -eq '7768' -and (Get-Line 'MonitorWidth') -eq '605' -and (Get-Line 'ScreenWidth') -eq '605') "With Surround: $(Get-Mon)"
                Switch-Triples 'Monitor'
                Assert-That ((Get-Mon) -ceq $stIrMonitor) 'One screen did not come back after Surround'
                # What iRacing's window writes as it closes is yours too, also on a wide screen.
                Remove-Item -LiteralPath (Get-IrStoreFile) -Force
                Set-Both (Edit-Line (Edit-Line $stIrMonitor 'windowedWidth' '7768') 'fullScreen' '0')
                $closing = [pscustomobject]@{ Path = 'C:\x\iRacingUI.exe'; MainWindowHandle = [IntPtr]::Zero }
                $closing | Add-Member -MemberType ScriptMethod -Name Kill -Value { $script:stIrWindow = @(); Set-Both (Edit-Line (Get-Mon) 'ViewingDist' '888') (Get-App) }
                $script:stIrWindow = @($closing)
                Switch-Triples 'm1'
                $script:stIrWindow = @()
                Switch-Triples 'Monitor'
                Assert-That ((Get-Line 'ViewingDist') -eq '888' -and (Get-Line 'windowedWidth') -eq '7768') "What iRacing wrote as it closed was lost: $(Get-Mon)"
                # Your own triples view from before Race Mode counts as tuning there. Without Surround after that, one screen is one screen.
                Switch-Triples 'm1'
                $wide = Get-Mon
                Remove-Item -LiteralPath (Get-IrStoreFile) -Force
                Set-Both $wide (Edit-Line $stIrApp 'drivingCamFOV' '155.000000')
                Switch-Triples 'm1'
                Set-Both (Get-Mon) (Edit-Line (Get-App) 'drivingCamFOV' '155.000000')
                Switch-Triples 'm1'
                Assert-That ((Get-Line 'drivingCamFOV') -eq '155.000000') "Your own field of view was replaced: $(Get-Line 'drivingCamFOV')"
                $script:Triples.Surround = $false
                $script:stRow = @(New-FakeRow)
                Switch-Triples 'Monitor'
                Assert-That ((Get-Line 'NumMonitors') -eq '1' -and (Get-Line 'windowedWidth') -eq '2560' -and [double](Get-Line 'drivingCamFOV') -lt 60) "From Surround to without: $(Get-Mon)"
                Set-Both
                Remove-Item -LiteralPath (Get-IrStoreFile) -Force
                $script:Triples.Surround = $false
                $script:stRow = @(New-FakeRow)

                # A real switch, through the mode itself, with LMU at the same time.
                $lmu = Join-Path $stTemp 'lmu with iracing'
                $lmuFile = [System.IO.Path]::Combine($lmu, 'UserData', 'Config_DX11.ini')
                [void][System.IO.Directory]::CreateDirectory((Split-Path -Parent $lmuFile))
                [System.IO.File]::WriteAllText($lmuFile, $stIni)
                $script:LmuFolderOverride = $lmu
                $script:Triples.Allow = $true
                $script:Configured = $true
                Set-LastMode 'Monitor'
                Invoke-RigMode 'm1'
                Assert-That ((Get-Line 'NumMonitors') -eq '3' -and [System.IO.File]::ReadAllText($lmuFile) -match 'VideoResW=7680') 'The mode did not set both sims'
                Assert-That ((Get-ModeDetail 'm1') -match 'Triples') 'The card does not say so'
                $facts = @(Get-TriplesFacts) -join "`n"
                Assert-That ($facts -match 'NumMonitors=3' -and $facts -match 'SubViews=2') "Check apps: $facts"
                Invoke-RigMode 'Monitor'
                Assert-That ((Get-Mon) -ceq $stIrMonitor -and (Get-App) -ceq $stIrApp -and [System.IO.File]::ReadAllText($lmuFile) -ceq $stIni) 'The other mode did not set both back'
                # Trouble with the screens is said once, not once for each sim.
                $script:stRow = @(New-FakeRow $false)
                $before = $script:Problems
                Switch-Triples 'm1'
                Assert-That ($script:Problems -eq $before + 1) "Said $($script:Problems - $before) times"
                $script:Problems = $before
                $stNotes.Clear()
            } finally {
                [System.Threading.Thread]::CurrentThread.CurrentCulture = $culture
                $script:stIrWindow = @()
                Remove-Item -LiteralPath (Get-TriplesFile), (Get-TriplesStoreFile), (Get-IrStoreFile), $StateFile, (Get-ScreenOnlyFile) -Force -ErrorAction SilentlyContinue
                $script:Triples = New-Triples
                $script:LmuFolderOverride = Join-Path $stTemp 'no lmu'
                $script:IrFolderOverride = Join-Path $stTemp 'no iracing'
                Reset-Screens
            }
        }

        Invoke-Case 'The Triples screen with iRacing: its own tick, file, mode, steps and original' {
            $script:stRow = @(New-FakeRow)
            function Get-ScreenList { return @($script:stRow) }
            function Get-MonitorInches { return 27 }
            $folder = Join-Path $stTemp 'iracing page'
            [void][System.IO.Directory]::CreateDirectory($folder)
            $file = Join-Path $folder 'rendererDX11Monitor.ini'
            $wrong = Join-Path $folder 'rendererDX11.ini'
            Set-Content -LiteralPath $wrong -Value 'x'
            [System.IO.File]::WriteAllText((Join-Path $folder 'app.ini'), $stIrApp)
            function Open-Page { Open-Setup; Select-NoScreenChange; Invoke-Click $script:Ui.TriplesButton }
            function Save-Page { Invoke-Click $script:Ui.TriplesDoneButton; Select-NoScreenChange; Invoke-Click $script:Ui.SaveButton }
            try {
                Reset-Screens
                $Screens['VR'].Sim = 'iRacing'
                $script:stHelped = 0
                Open-Page
                Assert-That ($script:Ui.TriplesIrPath.Text -match '^Not found' -and -not $script:Ui.TriplesIrAllow.IsChecked) 'Without the file it should say so'
                $script:Ui.TriplesIrAllow.IsChecked = $true
                $script:Ui.TriplesDistance.Text = '24'
                $script:Ui.TriplesAngle.Text = '70'
                $script:Ui.TriplesGap.Text = '0.4'
                Assert-That ($script:Ui.TriplesHint.Text -match 'iRacing goes up to 65') "The hint: $($script:Ui.TriplesHint.Text)"
                Invoke-Click $script:Ui.TriplesDoneButton
                Assert-That ($script:Ui.TriplesNote.Text -match 'needs iRacing') "It says: $($script:Ui.TriplesNote.Text)"
                $script:stIrPlace = $wrong
                Invoke-Click $script:Ui.TriplesIrBrowse
                Assert-That ($script:Ui.TriplesNote.Text -match 'not the right file') 'The VR file was taken'
                [System.IO.File]::WriteAllText($file, $stIrMonitor)
                $script:stIrPlace = $file
                Invoke-Click $script:Ui.TriplesIrBrowse
                Assert-That ($script:Ui.TriplesIrPath.Text -eq $file) 'The file you showed it is not used'
                $script:Ui.TriplesAngle.Text = '55'
                Save-Page
                $made = @($ModeNames | Where-Object { $Screens[$_].Name -eq 'Triples' })
                Assert-That ($made.Count -eq 1 -and $Screens[$made[0]].Triples -and $Screens[$made[0]].Sim -eq 'iRacing' -and -not $Screens[$made[0]].Headset) 'The mode for iRacing is not right'
                Assert-That ($script:Triples.IrAllow -and -not $script:Triples.Allow -and $script:Triples.IrFile -eq $file -and $script:Triples.IrTold -and $script:stHelped -eq 1) "Saved: $(Format-ShareJson (Format-Triples $script:Triples)), help shown $($script:stHelped) times"
                Assert-That ((Get-ModeDetail $made[0]) -match 'iRacing triples') 'The card does not say so'
                $back = ConvertTo-Triples (ConvertFrom-Json (Read-ShareText (New-BackupText)).Files['triples.json'])
                Assert-That ($back.IrAllow -and $back.IrFile -eq $file) 'The backup does not have it'
                Assert-That (-not (ConvertTo-Triples (ConvertFrom-Json '{ "iracing": true, "iracingFile": "C:\\Windows\\win.ini" }')).IrFile) 'A backup can point it to another file'

                # Saved again: the mode stays, the steps do not come back. Taken away: it asks, and sets it back.
                Open-Page
                Assert-That ($script:Ui.TriplesIrAllow.IsChecked -and -not $script:Ui.TriplesAllow.IsChecked -and (@(Get-TriplesSims) -join ',') -eq 'iRacing') 'It does not show what was saved'
                Save-Page
                Assert-That ($Screens[$made[0]].Triples -and $script:stHelped -eq 1) 'Saving again changed something'
                Switch-Triples $made[0]
                Assert-That ([System.IO.File]::ReadAllText($file) -match 'NumMonitors=3') 'Triples did not go in'
                # Taken away while the file cannot be changed: the tick stays, so that it is not left behind.
                Set-ItemProperty -LiteralPath $file -Name IsReadOnly -Value $true
                Open-Page
                $script:Ui.TriplesIrAllow.IsChecked = $false
                $script:stYes = $true
                Save-Page
                Set-ItemProperty -LiteralPath $file -Name IsReadOnly -Value $false
                Assert-That ($script:Triples.IrAllow -and (@($stNotes) -join ' ') -match 'could not be set back') "Nothing would set it back: $(@($stNotes) -join ' | ')"
                $stNotes.Clear()
                $script:Problems = 0
                # The same while the file is away.
                Move-Item -LiteralPath $file -Destination "$file.away"
                $kept = Copy-Triples $script:Triples
                $script:Triples.IrAllow = $false
                Complete-Triples $kept
                Move-Item -LiteralPath "$file.away" -Destination $file
                Assert-That ($script:Triples.IrAllow -and (@($stNotes) -join ' ') -match 'is not there now') "With the file away: $(@($stNotes) -join ' | ')"
                $stNotes.Clear()
                # A backup from before triples: it asks too, and sets it back.
                function Switch-Style { }          # another style would close this window
                $kept = Copy-Triples $script:Triples
                Save-Triples (New-Triples)
                $old = Read-ShareText (New-BackupText)
                Save-Triples $kept
                Open-Backup $old
                Assert-That ([System.IO.File]::ReadAllText($file) -ceq $stIrMonitor -and -not $script:Triples.IrAllow) 'After loading a backup it was not set back'
                $stNotes.Clear()
                Save-Triples $kept
                $Screens[$made[0]].Triples = $true
                Switch-Triples $made[0]
                Open-Page
                $script:Ui.TriplesIrAllow.IsChecked = $false
                Save-Page
                Assert-That ([System.IO.File]::ReadAllText($file) -ceq $stIrMonitor -and -not $script:Triples.IrAllow -and -not $Screens[$made[0]].Triples) 'It was not set back'
                $script:Triples.IrAllow = $true
                $Screens[$made[0]].Triples = $true
                Switch-Triples $made[0]
                Open-Page
                Assert-That ($script:Ui.TriplesOriginal.Visibility -eq 'Visible') 'There is no way back to the original'
                Invoke-Click $script:Ui.TriplesOriginal
                Assert-That ([System.IO.File]::ReadAllText($file) -ceq $stIrMonitor -and -not $script:Ui.TriplesIrAllow.IsChecked -and $script:Ui.TriplesOriginal.Visibility -eq 'Collapsed') 'The original is not back'
                Invoke-Click $script:Ui.TriplesBackButton
                Invoke-Click $script:Ui.CancelButton
            } finally {
                $script:stIrPlace = ''
                $script:stYes = $false
                if ($script:Ui.HomePage.Visibility -ne 'Visible') { Close-Setup }
                Remove-Item -LiteralPath $SettingsFile, $StateFile, (Get-TriplesFile), (Get-TriplesStoreFile), (Get-IrStoreFile) -Force -ErrorAction SilentlyContinue
                $script:Triples = New-Triples
                Reset-Screens
                Clear-Settings
            }
        }

        Invoke-Case 'The monitor list: every line makes sense, and a monitor is found by the name it gives itself' {
            $list = @(Get-MonitorList)
            Assert-That ($list.Count -ge 80) "Only $($list.Count)"
            Assert-That (@($list | ForEach-Object { $_.Title } | Select-Object -Unique).Count -eq $list.Count) 'A monitor is in it twice'
            foreach ($one in $list) {
                Assert-That ($one.Inches -gt 23 -and $one.Inches -lt 50 -and $one.Gap -gt 0.3 -and $one.Gap -lt 2) "$($one.Title): $($one.Inches) inches, $($one.Gap) cm"
                Assert-That (@($one.Names | Where-Object { $_.Length -lt 3 }).Count -eq 0) "$($one.Title) has no name"
                foreach ($name in $one.Names) { Assert-That (@($list | Where-Object { $_.Names -ccontains $name }).Count -eq 1) "Two are called $name" }
            }
            foreach ($pair in @('GO27Q24G', 'Gigabyte GO27Q24G'), @('AORUS FI27Q-X', 'Gigabyte AORUS FI27Q-X'), @('DELL S2721DGF', 'Dell S2721DGF'), @('PG27AQDM', 'ASUS ROG PG27AQDM'), @('BenQ EX2710Q', 'BenQ MOBIUZ EX2710Q'),
                @('MAG274QRF-QD', 'MSI MAG 274QRF-QD'), @('VX2758A-2K', 'ViewSonic VX2758A-2K-PRO'), @('M27Q', 'Gigabyte M27Q')) {
                Assert-That ((Find-ListedMonitor $pair[0] 31.5).Title -ceq $pair[1]) "$($pair[0]) is taken for '$((Find-ListedMonitor $pair[0] 31.5).Title)'"
            }
            foreach ($name in '2710', 'LEGION 27Q-10', 'M27Q X', 'M27Q P', 'G27QC', 'LG ULTRAGEAR', 'Q27G4N', 'XB273U', 'Generic PnP Monitor', '27', '') { Assert-That (-not (Find-ListedMonitor $name 27)) "$name is taken for $((Find-ListedMonitor $name 27).Title)" }
            function Get-MonitorFacts($Screen) { return $Screen }
            function Get-MonitorInches { return $null }
            $lg = { param($Inches) @{ Name = 'LG ULTRAGEAR'; Inches = $Inches } }
            Assert-That ([math]::Abs((Find-TriplesMonitor @((& $lg 34.1), (& $lg 26.97), (& $lg 26.97), (& $lg 26.97))).Inches - 26.97) -lt 0.01) 'The size of another monitor with the same name was used'
            Assert-That (-not (Find-TriplesMonitor @((& $lg 34.1), (& $lg 26.97), (& $lg 26.97)))) 'Two of a kind and another size are not three of a kind'
            Remove-Item function:Get-MonitorFacts, function:Get-MonitorInches
            Assert-That ((Find-ListedMonitor 'Odyssey G70B' 31.5) -and -not (Find-ListedMonitor 'Odyssey G70B' 27.8)) 'A name for two sizes'
            # What a monitor says about itself, made up here.
            $edid = New-Object byte[] 128
            foreach ($at in 1..6) { $edid[$at] = 255 }
            $edid[8] = 0x1C; $edid[9] = 0x54; $edid[10] = 0x34; $edid[11] = 0x12; $edid[21] = 59; $edid[22] = 33
            $edid[54] = 1; $edid[66] = 0x4B; $edid[67] = 0x4A; $edid[68] = 0x21
            $edid[75] = 252
            [System.Text.Encoding]::ASCII.GetBytes("GO27Q24G`n   ").CopyTo($edid, 77)
            $says = Read-MonitorEdid $edid
            Assert-That ($says.Name -ceq 'GO27Q24G' -and $says.Code -ceq 'GBT1234' -and [math]::Abs($says.Inches - 26.5) -lt 0.05) "It says $($says.Name) $($says.Code) $($says.Inches)"
            $edid[66] = 0x90          # millimeters that cannot be right
            Assert-That ([math]::Abs((Read-MonitorEdid $edid).Inches - 26.61) -lt 0.05) "With wrong millimeters: $((Read-MonitorEdid $edid).Inches)"
            $edid[21] = 0; $edid[22] = 0
            Assert-That ($null -eq (Read-MonitorEdid $edid).Inches) 'A size out of nothing'
            foreach ($bad in $null, (New-Object byte[] 0), (New-Object byte[] 128)) { Assert-That ($null -eq (Read-MonitorEdid $bad)) 'Nothing should be nothing' }
            # The screens of this PC, whatever they are.
            foreach ($screen in @(Get-ScreenList)) { $facts = Get-MonitorFacts $screen; Assert-That ($facts -and $facts.ContainsKey('Inches')) 'This PC''s own screen gave an error' }
            foreach ($id in '', 'x', '\\?\DISPLAY#NONE123#1&2&3#{x}', 'test-screen-1') { Assert-That (-not (Get-EdidBytes $id)) "Something was read for '$id'" }
        }

        Invoke-Case 'The Triples screen fills in the monitor by itself, says so, and leaves your own numbers alone' {
            $script:stRow = @(New-FakeRow $false)          # also while the side screens are off
            $script:stSays = @{ Name = 'GO27Q24G'; Code = 'GBT1234'; Inches = 26.6 }
            function Get-ScreenList { return @($script:stRow) }
            function Get-MonitorInches { return $null }
            function Get-MonitorFacts($Screen) { return $script:stSays }
            function Open-Page { Open-Setup; Select-NoScreenChange; Invoke-Click $script:Ui.TriplesButton }
            function Save-Page { Invoke-Click $script:Ui.TriplesDoneButton; Select-NoScreenChange; Invoke-Click $script:Ui.SaveButton }
            function Leave-Page { Invoke-Click $script:Ui.TriplesBackButton; Invoke-Click $script:Ui.CancelButton }
            function Select-Monitor([string]$Title) { $script:Ui.TriplesMonitor.SelectedIndex = [array]::IndexOf($script:Ui.TriplesMonitor.Tag, $Title); Update-Ui }
            function Assert-Shown([string]$Size, [string]$Gap, [string]$Says, [bool]$Button = $false) {
                $culture = [System.Globalization.CultureInfo]::CurrentCulture
                Assert-That ($script:Ui.TriplesSize.Text.Replace(',', '.') -eq $Size -and $script:Ui.TriplesGap.Text.Replace(',', '.') -eq $Gap) "It shows $($script:Ui.TriplesSize.Text) and $($script:Ui.TriplesGap.Text), not $Size and $Gap"
                Assert-That ($script:Ui.TriplesFound.Text -match $Says -and ($script:Ui.TriplesMaker.Visibility -eq 'Visible') -eq $Button) "It says: $($script:Ui.TriplesFound.Text)"
            }
            try {
                Reset-Screens
                $script:Triples = New-Triples
                Open-Page
                Assert-Shown '26.5' '0.35' '^Found Gigabyte GO27Q24G\. Its size and bezel are filled in\. They can be wrong\. To be 100% sure, measure yours'
                Assert-That ((Get-Choice $script:Ui.TriplesMonitor) -ceq 'Gigabyte GO27Q24G') 'It is not the one in the list'
                Invoke-Click $script:Ui.TriplesCm
                Assert-Shown '26.5' '0.88' '^Found Gigabyte'
                Invoke-Click $script:Ui.TriplesInch
                # Your own measurement, and back to the maker's.
                $script:Ui.TriplesGap.Text = '0.31'
                Assert-Shown '26.5' '0.31' 'You use your own numbers\. The maker''s are 26.5 inches and a 0.35 inch bezel' $true
                Invoke-Click $script:Ui.TriplesMaker
                Assert-Shown '26.5' '0.35' '^Found Gigabyte'
                # However you write it. What is not right yet stays in its box.
                foreach ($way in '.31', ',31', '0.3100', '0,31') {
                    $script:Ui.TriplesGap.Text = $way
                    Assert-That ($script:TriplesDraft.Gap -and [math]::Abs($script:TriplesDraft.Gap - 0.7874) -lt 0.001) "'$way' is read as '$($script:TriplesDraft.Gap)'"
                }
                foreach ($bad in '.', '1.2.3', '-1', '1e1') { $script:Ui.TriplesGap.Text = $bad; Assert-That ($null -eq $script:TriplesDraft.Gap) "'$bad' was taken" }
                $script:Ui.TriplesGap.Text = ''
                Assert-Shown '26.5' '' '^The maker''s are 26.5' $true
                Invoke-Click $script:Ui.TriplesMaker
                $script:Ui.TriplesDistance.Text = '130'
                Invoke-Click $script:Ui.TriplesCm
                Assert-That ($script:Ui.TriplesDistance.Text -eq '130' -and $script:TriplesDraft.Distance -eq 130) "130 typed before pressing cm became '$($script:Ui.TriplesDistance.Text)'"
                Invoke-Click $script:Ui.TriplesInch
                # Another one picked by hand.
                Select-Monitor 'Dell S2721DGF'
                Assert-Shown '27' '0.29' '^Its size and bezel are filled in\. Race Mode sees the Gigabyte GO27Q24G'
                $script:Ui.TriplesGap.Text = '0.5'
                Assert-Shown '27' '0.5' 'The maker''s are 27 inches and a 0.29 inch bezel\. Race Mode sees' $true
                Invoke-Click $script:Ui.TriplesMaker
                Select-Monitor ''
                Assert-Shown '27' '0.29' 'thinks you have the Gigabyte GO27Q24G'
                Select-Monitor 'Gigabyte GO27Q24G'
                $script:Ui.TriplesGap.Text = '0.31'
                $script:Ui.TriplesDistance.Text = '24'
                $script:Ui.TriplesAngle.Text = '55'
                Save-Page
                Assert-That ([math]::Abs($script:Triples.Gap - 0.7874) -lt 0.001 -and [math]::Abs($script:Triples.Size - 26.5) -lt 0.02 -and $script:Triples.Monitor -ceq 'Gigabyte GO27Q24G') "Saved: $(Format-ShareJson (Format-Triples $script:Triples))"
                Import-Triples
                Open-Page
                Assert-Shown '26.5' '0.31' 'You use your own numbers' $true
                Leave-Page
                # Numbers from before there was a list stay too.
                $script:Triples.Monitor = ''
                $script:Triples.Size = 27.0
                Open-Page
                Assert-Shown '27' '0.31' 'You use your own numbers' $true
                Leave-Page
                # Only a size, from before the monitor was in the list: the bezel is still filled in.
                $script:Triples.Size = 26.6
                $script:Triples.Gap = $null
                Open-Page
                Assert-Shown '26.6' '0.35' 'Found Gigabyte|You use your own numbers' ([math]::Abs(26.6 - $script:TriplesSeen.Listed.Inches) -ge 0.06)
                # "Not in the list" is remembered.
                Select-Monitor ''
                Save-Page
                Import-Triples
                Open-Page
                Assert-Shown '26.6' '0.35' 'thinks you have the Gigabyte GO27Q24G'
                Leave-Page
                # A name for many models, one that is not in the list, one that is wrong about its size, and nothing.
                $script:Triples = New-Triples
                $script:stSays = @{ Name = 'LG ULTRAGEAR'; Code = 'GSM5B7F'; Inches = 26.97 }
                Open-Page
                Assert-Shown '27' '' '^Found LG ULTRAGEAR\. LG uses that name for many models, so pick yours above\. The size is filled in'
                Select-Monitor 'LG 27GP850'
                Assert-Shown '27' '0.34' '^Its size and bezel'
                Leave-Page
                $script:stSays = @{ Name = 'ABC123'; Code = 'XXX0001'; Inches = 31.5 }
                Open-Page
                Assert-Shown '31.5' '' '^Found ABC123\. It is not in the list yet\. The size is filled in'
                Leave-Page
                $script:stSays = @{ Name = 'M27Q'; Code = 'GBT270D'; Inches = 31.55 }
                Open-Page
                Assert-Shown '27' '0.36' '^Found Gigabyte M27Q'
                Leave-Page
                $script:stSays = @{ Name = ''; Code = ''; Inches = $null }
                Open-Page
                Assert-Shown '' '' 'does not see three of the same'
                Leave-Page
                Assert-That (-not (ConvertTo-Triples (ConvertFrom-Json '{ "monitor": "Something else" }')).Monitor) 'A monitor that is not in the list was taken from a file'
                $script:stSays = @{ Name = 'GO27Q24G'; Code = 'GBT1234'; Inches = 26.6 }
                $script:Triples.Allow = $true
                Assert-That ((@(Get-TriplesFacts) -join "`n") -match 'GO27Q24G GBT1234, 26\.6 in') 'Check apps does not name the monitor'
            } finally {
                if ($script:Ui.HomePage.Visibility -ne 'Visible') { Close-Setup }
                Remove-Item -LiteralPath $SettingsFile, $StateFile, (Get-TriplesFile), (Get-TriplesStoreFile), (Get-IrStoreFile) -Force -ErrorAction SilentlyContinue
                $script:Triples = New-Triples
                Reset-Screens
                Clear-Settings
            }
        }

        Invoke-Case 'The button for triples stands out and reads well, dark and light' {
            foreach ($light in $false, $true) {
                $script:Look = @{ Light = $light; Match = $false }
                Reset-Look
                $button = $script:Ui.TriplesButton
                $panel = $script:Window.FindResource('Panel').Color
                $reads = Get-Contrast $button.Background.Color $button.Foreground.Color
                $apart = 0
                foreach ($part in 'R', 'G', 'B') { $apart += [math]::Abs([int]$button.Background.Color.$part - [int]$panel.$part) }
                Assert-That ($reads -ge 4.4) "Light ${light}: the words are hard to read ($([math]::Round($reads, 1)))"
                Assert-That ($apart -ge 100) "Light ${light}: it does not stand out ($apart)"
            }
            $script:Look = @{ Light = $false; Match = $false }
            Reset-Look
        }

        Invoke-Case 'The steps for LMU and iRacing: every line fits, and its button closes it, in this style' {
            $box = New-TriplesHelpBox @('iRacing')
            Assert-That ($box.FindName('PartLmu').Visibility -eq 'Collapsed' -and @($box.FindName('LinesIr').Children | ForEach-Object { $_.Text }) -join ' ' -match 'Press Compute') 'The steps for iRacing alone are not right'
            $box.Close()
            $box = New-TriplesHelpBox @('LMU', 'iRacing')
            $box.Show()
            $box.UpdateLayout()
            Update-Ui
            $cut = @(Get-CutText $box.Content)
            Assert-That (-not $cut.Count) "Cut off: $($cut -join ' ; ')"
            Assert-That (@($box.FindName('Lines').Children | ForEach-Object { $_.Text }) -join ' ' -match '(?s)Windowed, not Borderless.*Multiview on') 'The steps are not complete'
            Invoke-Click $box.FindName('OkButton')
            Assert-That (-not $box.IsVisible) 'The button does not close it'
        }

        Invoke-Case 'Lining up: which screen is where, and what has to change' {
            # One screen: number, x, y, width, height, main, refresh rate now, refresh rates it has.
            function New-One($N, [int]$X, [int]$Y, $W, $H, $Main, $Hz, $Rates) {
                $script:stHz["s$N"] = $Hz
                $script:stRates["s$N"] = $Rates
                return New-Object PSObject -Property @{ Id = "s$N"; Name = "Test $N"; Device = "s$N"; Number = $N; Label = "Screen $N"; Active = $true; Main = $Main; Shared = $false; X = $X; Y = $Y; Width = $W; Height = $H }
            }
            function Get-ScreenRate($Screen) { return $script:stHz[$Screen.Id] }
            function Get-ScreenRates($Screen, [int]$Width, [int]$Height) { if ($Width -eq 2560 -and $Height -eq 1440) { return $script:stRates[$Screen.Id] } }
            function Show-Plan($Plan) { (@($Plan.Places | ForEach-Object { "$($_.Id) $($_.X),$($_.Y) $($_.Width)x$($_.Height)@$($_.Hz)" }) -join '; ') }
            $script:stHz = @{}
            $script:stRates = @{}
            $older = 60, 144, 239
            $newer = 60, 120, 144, 240
            # Like the triples of a friend: the main one in the middle, one side lower and on 60, two of an older batch.
            $list = @((New-One 1 0 0 2560 1440 $true 239 $older), (New-One 2 -2560 120 2560 1440 $false 240 $newer), (New-One 3 2560 0 2560 1440 $false 60 $older))
            $order = Get-RowOrder $list @()
            Assert-That ($order.Sure -and ($order.Ids -join ' ') -eq 's2 s1 s3') "Order: $($order.Ids -join ' ') $($order.Sure)"
            $plan = Get-RowPlan $list $order.Ids '2560,1440,239'
            Assert-That (-not $plan.Same -and (Show-Plan $plan) -eq 's1 0,0 2560x1440@239; s2 -2560,0 2560x1440@240; s3 2560,0 2560x1440@239') "Plan: $(Show-Plan $plan)"
            Assert-That (($plan.Say -join ' ') -match 'right from .* at 60 Hz to .* at 239 Hz') "It says: $($plan.Say -join ' ; ')"
            Assert-That ((Get-RowPlan $list $order.Ids 'best').Hz -eq 239) "Best: $((Get-RowPlan $list $order.Ids 'best').Hz)"
            Assert-That ((Show-Plan (Get-RowPlan $list $order.Ids '2560,1440,144')) -match 's1 .*@144; s2 .*@144; s3 .*@144') 'The refresh rate of the mode is not used for all three'
            Assert-That ((Get-RowPlan $list $order.Ids '3840,2160,60').Why -match 'left screen does not have 3840 x 2160') 'A resolution they do not have was accepted'
            # Lined up already: nothing to do.
            $good = @((New-One 1 0 0 2560 1440 $true 240 $newer), (New-One 2 -2560 0 2560 1440 $false 239 $older), (New-One 3 2560 0 2560 1440 $false 240 $newer))
            Assert-That (Get-RowPlan $good 's2', 's1', 's3' '').Same 'It wants to change screens that are right'
            Assert-That (Get-RowPlan $good 's2', 's1', 's3' '2560,1440,240').Same '239 and 240 count as different'
            # Windows puts new screens to the right of the main one, so then it cannot be known.
            $fresh = @((New-One 1 0 0 2560 1440 $true 240 $newer), (New-One 2 2560 0 2560 1440 $false 240 $newer), (New-One 3 5120 0 2560 1440 $false 240 $newer))
            Assert-That (-not (Get-RowOrder $fresh @()).Sure) 'It is sure about screens that are all on one side'
            $order = Get-RowOrder $fresh @('s3', 's1', 's2')
            Assert-That ($order.Sure -and ($order.Ids -join ' ') -eq 's3 s1 s2') 'What you said is not used'
            Assert-That ((Show-Plan (Get-RowPlan $fresh $order.Ids '')) -match '^s1 0,0 .*; s3 -2560,0 .*; s2 2560,0 ') "Fresh: $(Show-Plan (Get-RowPlan $fresh $order.Ids ''))"
            # A mode that leaves the screen as it is: a side that runs faster is not slowed down.
            $slow = @((New-One 1 0 0 2560 1440 $true 60 $newer), (New-One 2 -2560 0 2560 1440 $false 240 $newer), (New-One 3 2560 0 2560 1440 $false 60 $newer))
            Assert-That (Get-RowPlan $slow 's2', 's1', 's3' '').Same 'It slows a side screen down'
            # Windows can list 239 and 240 and go on saying 239.
            $both = @((New-One 1 0 0 2560 1440 $true 239 (60, 239, 240)), (New-One 2 -2560 0 2560 1440 $false 239 (60, 239, 240)), (New-One 3 2560 0 2560 1440 $false 240 $newer))
            Assert-That (Get-RowPlan $both 's2', 's1', 's3' '2560,1440,240').Same 'It would change the screens at every start'
            foreach ($pair in @('2560,1440,239', '2560,1440,240', $true), @('2560,1440,144', '2560,1440,240', $false), @('1920,1080,240', '2560,1440,240', $false), @('', '2560,1440,240', $false)) {
                Assert-That ((Test-SameScreen $pair[0] $pair[1]) -eq $pair[2]) "Same screen: $($pair[0]) and $($pair[1])"
            }
            # The main one is on the left: the center one becomes the main one.
            $plan = Get-RowPlan $fresh 's1', 's2', 's3' ''
            Assert-That ((Show-Plan $plan) -match '^s2 0,0 .*; s1 -2560,0 .*; s3 2560,0 ') "Another center: $(Show-Plan $plan)"
            # A fourth screen stays where it is next to them, or moves out of the way.
            $four = $good + @((New-One 4 0 1440 1920 1080 $false 60 @(60)))
            Assert-That ((Show-Plan (Get-RowPlan $four 's2', 's1', 's3' '')) -match '; s4 0,1440 1920x1080@60$') 'The fourth screen was moved'
            $order = Get-RowOrder ($good + @((New-One 4 5120 0 1920 1080 $false 60 @(60)))) @()
            Assert-That ($order.Sure -and ($order.Ids -join ' ') -eq 's2 s1 s3') 'Another kind of screen beside them gets in the way'
            $order = Get-RowOrder @($good[0], $good[2], (New-One 4 -1920 0 1920 1080 $false 60 @(60)), (New-One 5 5120 0 2560 1440 $false 240 $newer)) @()
            Assert-That (-not $order.Sure -and $order.Ids -notcontains 's4') "The other kind of screen is proposed: $($order.Ids -join ' ')"
            $four = $good + @((New-One 4 5120 0 2560 1440 $false 240 $newer))
            Assert-That (-not (Get-RowOrder $four @()).Sure -and (Get-RowOrder $four @('s2', 's1', 's3')).Sure) 'Four in a row: it cannot know which three, until you say so'
            $four = $fresh + @((New-One 4 -1920 -1300 1920 1080 $false 60 @(60)))
            Assert-That (-not (Get-RowOrder $four @()).Sure) 'A screen above them is taken for the left one'
            $four = $good + @((New-One 4 -1920 -1300 1920 1080 $false 60 @(60)))
            $order = Get-RowOrder $four @()
            Assert-That ($order.Sure -and ($order.Ids -join ' ') -eq 's2 s1 s3') 'A screen above them gets in the way'
            # One of the three is gone, off or duplicated.
            Assert-That ($null -eq (Get-RowOrder @($good[0], $good[1]) @('s2', 's1', 's3'))) 'Two screens are enough for it'
            $good[2].Shared = $true
            Assert-That ($null -eq (Get-RowOrder $good @('s2', 's1', 's3'))) 'Duplicated screens are lined up'
        }

        Invoke-Case 'Lining up: done with the mode, checked, and put back when it did not work' {
            $script:stHz = @{ 'test-screen-1' = 60; 'test-screen-2' = 60; 'test-screen-3' = 60 }
            function Get-ScreenRate($Screen) { return $script:stHz[$Screen.Id] }
            function Get-ScreenRates($Screen, [int]$Width, [int]$Height) { return 60, 120, 240 }
            $script:stRow = @(New-FakeRow)
            $script:stRow[1].Y = 200
            function Get-ScreenList { return @($script:stRow) }
            function Wait-Seconds([int]$Seconds) { }
            $script:stObey = $true
            $script:stAnswer = 0
            function Set-ScreenPlaces($Places) {
                $script:stPlaced += , @($Places)
                if ($script:stAnswer) { return $script:stAnswer }
                foreach ($place in $Places) {
                    $screen = @($script:stRow | Where-Object { $_.Id -eq $place.Id })[0]
                    $screen.X = $place.X; $screen.Width = $place.Width; $screen.Height = $place.Height
                    $screen.Main = ($place.X -eq 0 -and $place.Y -eq 0)
                    if ($script:stObey -or $script:stPlaced.Count -gt 1) { $screen.Y = $place.Y; $script:stHz[$place.Id] = $place.Hz }
                }
                return 0
            }
            try {
                $script:Triples = ConvertTo-Triples (ConvertFrom-Json '{ "allow": true, "size": 27, "distance": 60, "angle": 55, "gap": 1 }')
                $mode = New-Mode 'Triples'
                $mode.Triples = $true
                $mode.Screen = '2560,1440,240'
                $script:stPlaced = @()
                $script:Problems = 0
                # Not for a mode without triples, with a headset, with Surround, or when you do not want it.
                Set-TriplesRow (New-Mode 'Other')
                $mode.Headset = $true; Set-TriplesRow $mode; $mode.Headset = $false
                $script:Triples.Surround = $true; Set-TriplesRow $mode; $script:Triples.Surround = $false
                $script:Triples.Line = $false; Set-TriplesRow $mode; $script:Triples.Line = $true
                $script:Triples.Allow = $false; Set-TriplesRow $mode; $script:Triples.Allow = $true
                Assert-That (-not $script:stPlaced.Count) 'Screens were moved without being asked'
                $script:Ui.LogBox.Clear()
                Set-TriplesRow $mode
                Assert-That ($script:stPlaced.Count -eq 1 -and $script:stRow[1].Y -eq 0 -and $script:stHz['test-screen-2'] -eq 240 -and $script:Ui.LogBox.Text -match 'are lined up\. Changed') "Lined up: $($script:Ui.LogBox.Text)"
                $script:ScreenChanged = $false
                Set-TriplesRow $mode
                Assert-That ($script:stPlaced.Count -eq 1 -and -not $script:ScreenChanged) 'It was done twice'
                # Windows does something else: everything goes back.
                $script:stRow[1].Y = 200
                $script:stHz['test-screen-2'] = 60
                $script:stObey = $false
                $script:stPlaced = @()
                $script:Ui.LogBox.Clear()
                Set-TriplesRow $mode
                Assert-That ($script:stPlaced.Count -eq 2 -and $script:stRow[1].Y -eq 200 -and $script:stHz['test-screen-2'] -eq 60 -and $script:Problems -eq 1 -and $script:Ui.LogBox.Text -match 'back as they were') "Back: $($script:Ui.LogBox.Text)"
                # Windows says no.
                $script:stAnswer = -2
                $script:stPlaced = @()
                Set-TriplesRow $mode
                Assert-That ($script:stPlaced.Count -eq 1 -and $script:Problems -eq 2 -and $script:Ui.LogBox.Text -match 'code -2') 'A no from Windows is not said'
                # Windows says no halfway: everything is put back.
                $script:stAnswer = -1002
                $script:stPlaced = @()
                Set-TriplesRow $mode
                Assert-That ($script:stPlaced.Count -eq 2 -and $script:Problems -eq 3 -and $script:Ui.LogBox.Text -match 'code -2\), so your screens are back') 'A no halfway is not undone'
                # The side screens get back what they had, but only in a mode without triples, when they are on.
                Remove-SidesFile
                $script:stAnswer = 0
                $script:stObey = $true
                $script:stRow = @(New-FakeRow)
                $script:stRow[1].Width = 3840; $script:stRow[1].Height = 2160; $script:stRow[1].X = -3840
                $script:stHz['test-screen-1'] = 240; $script:stHz['test-screen-2'] = 60; $script:stHz['test-screen-3'] = 240
                Set-TriplesRow $mode
                Assert-That ($script:stRow[1].Width -eq 2560 -and $script:stHz['test-screen-2'] -eq 240 -and (Test-Path -LiteralPath (Get-SidesFile))) "Before: $($script:stRow[1].Width) at $($script:stHz['test-screen-2'])"
                $script:stRow[1].Active = $false; $script:stRow[2].Active = $false
                Restore-TriplesSides
                Assert-That (Test-Path -LiteralPath (Get-SidesFile)) 'Forgotten while they are off'
                $script:stRow[1].Active = $true; $script:stRow[2].Active = $true
                [void](Set-RigDisplay @{ Screen = ''; Scale = '' })
                Assert-That ($script:stRow[1].Width -eq 3840 -and $script:stRow[1].X -eq -3840 -and $script:stHz['test-screen-2'] -eq 60 -and $script:stHz['test-screen-3'] -eq 240 -and -not (Test-Path -LiteralPath (Get-SidesFile))) "After: $($script:stRow[1].Width) at $($script:stHz['test-screen-2']) $($script:Ui.LogBox.Text)"
                # One side is on and the other off: the one that is off is not forgotten.
                Set-TriplesRow $mode
                $script:stHz['test-screen-3'] = 240
                $script:stRow[2].Active = $true
                $kept = '{ "sides": [ { "id": "test-screen-2", "width": 3840, "height": 2160, "hz": 60, "setWidth": 2560, "setHeight": 1440, "setHz": 240 }, { "id": "test-screen-3", "width": 2560, "height": 1440, "hz": 120, "setWidth": 2560, "setHeight": 1440, "setHz": 240 } ] }'
                Set-Content -LiteralPath (Get-SidesFile) -Value $kept
                $script:stRow[1].Active = $false
                Restore-TriplesSides
                Assert-That ($script:stHz['test-screen-3'] -eq 120 -and @(Read-TriplesSides).Count -eq 1 -and @(Read-TriplesSides)[0].id -eq 'test-screen-2') "One of two: $(Get-Content -LiteralPath (Get-SidesFile) -Raw -ErrorAction SilentlyContinue)"
                $script:stRow[1].Active = $true
                Restore-TriplesSides
                Assert-That ($script:stRow[1].Width -eq 3840 -and -not (Test-Path -LiteralPath (Get-SidesFile))) 'The other one did not follow'
                # Another screen is the main one: that is never changed by itself.
                $script:stRow = @(New-FakeRow)
                $script:stRow[0].Main = $false
                foreach ($one in $script:stRow) { $one.X += 5120 }
                $desk = @(New-FakeScreens 1)[0]
                $desk.Id = 'desk'
                $script:stRow += $desk
                $script:stHz['desk'] = 60
                foreach ($id in 'test-screen-1', 'test-screen-2', 'test-screen-3') { $script:stHz[$id] = 240 }
                $script:Triples.Order = @('test-screen-2', 'test-screen-1', 'test-screen-3')
                $script:stPlaced = @()
                Set-TriplesRow $mode
                Assert-That (-not $script:stPlaced.Count -and $desk.Main -and $script:Ui.LogBox.Text -match 'center screen is not the main display in Windows') 'The main screen was changed without asking'
                # A side screen you moved since then gets its refresh rate back and stays where you put it.
                $script:stRow = @(New-FakeRow)
                $script:stRow[2].Y = 300
                $script:stHz['test-screen-1'] = 240; $script:stHz['test-screen-2'] = 240; $script:stHz['test-screen-3'] = 240
                Set-Content -LiteralPath (Get-SidesFile) -Value '{ "sides": [ { "id": "test-screen-3", "width": 2560, "height": 1440, "hz": 60, "setWidth": 2560, "setHeight": 1440, "setHz": 240 } ] }'
                Restore-TriplesSides
                Assert-That ($script:stHz['test-screen-3'] -eq 60 -and $script:stRow[2].Y -eq 300 -and $script:stRow[2].X -eq 2560 -and -not (Test-Path -LiteralPath (Get-SidesFile))) "Moved: $($script:stHz['test-screen-3']) at $($script:stRow[2].X),$($script:stRow[2].Y)"
                $script:Triples.Order = @()
                $script:stRow = @(New-FakeRow)
                $script:stRow[1].Width = 3840; $script:stRow[1].Height = 2160; $script:stRow[1].X = -3840
                $script:stHz['test-screen-2'] = 60; $script:stHz['test-screen-3'] = 240
                # Changed by yourself since then: that stays.
                Set-TriplesRow $mode
                $script:stHz['test-screen-2'] = 120
                $script:stPlaced = @()
                Restore-TriplesSides
                Assert-That (-not $script:stPlaced.Count -and $script:stHz['test-screen-2'] -eq 120 -and -not (Test-Path -LiteralPath (Get-SidesFile))) 'Your own change was undone'
                Set-Content -LiteralPath (Get-SidesFile) -Value '{ "sides": [ { "id": 5 }, "x" ] }'
                Assert-That (-not @(Read-TriplesSides).Count) 'A damaged file is believed'
                Remove-SidesFile
                # Not sure which one is where: nothing moves.
                $script:stAnswer = 0
                $script:stRow = @(New-FakeRow)
                $script:stRow[1].X = 5120
                $script:stPlaced = @()
                $script:Problems = 0
                Set-TriplesRow $mode
                Assert-That (-not $script:stPlaced.Count -and -not $script:Problems -and $script:Ui.LogBox.Text -match 'not sure which') 'It guessed'
                # Part of setting the screen, which still gives one answer.
                $script:stRow = @(New-FakeRow)
                $script:stObey = $true
                $script:stHz['test-screen-1'] = 60
                $mode.Screen = ''
                $script:stRow[2].Y = 50
                $said = @(Set-RigDisplay $mode)
                Assert-That ($said.Count -eq 1 -and $said[0] -eq $true -and $script:stPlaced.Count -eq 1) "Set-RigDisplay: $($said -join ',') $($script:stPlaced.Count)"
            } finally { $script:Triples = New-Triples; $script:Problems = 0; $script:ScreenChanged = $false; $script:stPlaced = @(); Remove-SidesFile }
        }

        Invoke-Case 'Lining up yourself: the box fits, swaps and turns, and the triples screen keeps it' {
            function Get-ScreenRate($Screen) { return 60 }
            function Get-ScreenRates($Screen, [int]$Width, [int]$Height) { return 60, 120, 240 }
            $script:stRow = @(New-FakeRow)
            function Get-ScreenList { return @($script:stRow) }
            $script:stSigns = @()
            function Show-ScreenSigns($List, $Ids) { $script:stSigns += ($Ids -join ' ') }
            $script:TriplesDraft = New-Triples
            $job = New-LineUpBox $script:stRow 'test-screen-2', 'test-screen-1', 'test-screen-3'
            $job.Window.Show()
            $job.Window.UpdateLayout()
            Update-Ui
            $cut = @(Get-CutText $job.Window.Content)
            Assert-That (-not $cut.Count) "Cut off: $($cut -join ' ; ')"
            Assert-That ($job.Window.FindName('WillText').Text -match '240 Hz') "It says: $($job.Window.FindName('WillText').Text)"
            Invoke-Click $job.Window.FindName('SwapButton')
            Assert-That (($job.Pick.Ids -join ' ') -eq 'test-screen-3 test-screen-1 test-screen-2') "Swapped: $($job.Pick.Ids -join ' ')"
            Invoke-Click $job.Window.FindName('TurnButton')
            Assert-That (($job.Pick.Ids -join ' ') -eq 'test-screen-1 test-screen-2 test-screen-3' -and $script:stSigns.Count -eq 2) "Turned: $($job.Pick.Ids -join ' ')"
            $job.Window.FindName('KeepTick').IsChecked = $false
            Invoke-Click $job.Window.FindName('GoButton')
            Assert-That ($job.Pick.Go -and -not $job.Pick.Keep -and -not $job.Window.IsVisible) 'The button does not take it over'
            # Four screens: every three of them can be picked.
            $desk = @(New-FakeScreens 1)[0]
            $desk.Id = 'desk'; $desk.X = -5000; $desk.Main = $false
            $job = New-LineUpBox (@($script:stRow) + $desk) 'desk', 'test-screen-1', 'test-screen-3'
            $job.Window.Show()
            $job.Window.UpdateLayout()
            Update-Ui
            $cut = @(Get-CutText $job.Window.Content)
            Assert-That (-not $cut.Count -and $job.Window.FindName('SetButton').Visibility -eq 'Visible') "Four screens, cut off: $($cut -join ' ; ')"
            $seen = @(foreach ($i in 1..4) { Invoke-Click $job.Window.FindName('SetButton'); $job.Pick.Ids -join ' ' })
            Assert-That (@($seen | Select-Object -Unique).Count -eq 4 -and $seen -contains 'test-screen-2 test-screen-1 test-screen-3') "Every three: $($seen -join ' ; ')"
            $job.Window.Close()
            $job = New-LineUpBox $script:stRow 'test-screen-2', 'test-screen-1', 'test-screen-3'
            Assert-That ($job.Window.FindName('SetButton').Visibility -eq 'Collapsed') 'With three screens there is no other three'
            $job.Window.Show()
            Invoke-Click $job.Window.FindName('NoButton')
            Assert-That (-not $job.Pick.Go -and -not $job.Window.IsVisible) 'Cancel does not cancel'

            # From the triples screen.
            $script:stPlans = 0
            function Set-RowPlan($Plan, $List) { $script:stPlans++; return $script:stWrong }
            $script:stWrong = ''
            try {
                $script:Triples = New-Triples
                Reset-Screens
                $script:Configured = $true
                Save-Settings
                Open-Setup
                Select-NoScreenChange
                Open-TriplesPage
                $script:stLineUp = { param($Ids) @{ Ids = $Ids; Go = $false; Keep = $false } }
                Invoke-Click $script:Ui.TriplesLineUp
                Assert-That (-not $script:stPlans -and $script:TriplesDraft.Line) 'Cancel did something'
                $script:stLineUp = { param($Ids) @{ Ids = @($Ids[2], $Ids[1], $Ids[0]); Go = $true; Keep = $false } }
                Invoke-Click $script:Ui.TriplesLineUp
                Assert-That ($script:stPlans -eq 1 -and $script:Ui.TriplesNote.Text -match '^Lined up: three times 2560 x 1440 at 240 Hz' -and $script:Ui.TriplesPage.IsEnabled) "It says: $($script:Ui.TriplesNote.Text)"
                Assert-That ($script:TriplesLined -eq '2560,1440,240') "For the modes: $($script:TriplesLined)"
                Assert-That (($script:TriplesDraft.Order -join ' ') -eq 'test-screen-3 test-screen-1 test-screen-2' -and -not $script:TriplesDraft.Line) 'It is not kept'
                $script:stWrong = 'It went wrong.'
                Invoke-Click $script:Ui.TriplesLineUp
                Assert-That ($script:TriplesLined -eq '2560,1440,240' -and $script:RowAsNow) "The first result is what the screens still have: $($script:TriplesLined)"
                $script:RowAsNow = $false
                Assert-That ($script:Ui.TriplesNote.Text -match '^It went wrong\. In Windows' -and $script:Ui.TriplesPage.IsEnabled) 'A problem is not said'
                # Side screens that are off are turned on first, and off again after Cancel.
                $script:stWrong = ''
                $script:stRow = @(New-FakeRow $false)
                $script:stSwitchedOn = @()
                function Switch-LineUpScreens([string[]]$On, [string[]]$Off = @()) { $script:stSwitchedOn += "on $($On -join ' ') off $($Off -join ' ')"; $script:stRow = @(New-FakeRow (-not $Off.Count)); return $script:stRow }
                $script:stLineUp = { param($Ids) @{ Ids = $Ids; Go = $false; Keep = $true } }
                Invoke-Click $script:Ui.TriplesLineUp
                Assert-That (($script:stSwitchedOn -join '; ') -eq 'on test-screen-2 test-screen-3 off ; on  off test-screen-2 test-screen-3') "Switched: $($script:stSwitchedOn -join '; ')"
                $script:stSwitchedOn = @()
                $script:stLineUp = { param($Ids) @{ Ids = $Ids; Go = $true; Keep = $true } }
                Invoke-Click $script:Ui.TriplesLineUp
                Assert-That ($script:stSwitchedOn.Count -eq 1 -and $script:Ui.TriplesNote.Text -match '^Lined up' -and $script:Ui.TriplesPage.IsEnabled) "After turning on: $($script:Ui.TriplesNote.Text)"
                $script:stRow = @(New-FakeRow | Select-Object -First 2)
                Invoke-Click $script:Ui.TriplesLineUp
                Assert-That ($script:Ui.TriplesNote.Text -match '^Race Mode sees 2 screens') "With two: $($script:Ui.TriplesNote.Text)"
                $script:stRow = @(New-FakeRow)
                Assert-That ($(Show-TriplesNote ''; $script:Ui.TriplesNote.Text) -match '^First time\?') 'It does not say where to start'
                # Another main screen: the modes follow it.
                Open-TriplesPage
                $script:Ui.TriplesAllow.IsChecked = $true
                foreach ($pair in @('Size', '27'), @('Distance', '24'), @('Angle', '55'), @('Gap', '0.3')) { $script:Ui["Triples$($pair[0])"].Text = $pair[1] }
                $script:TriplesFile = Join-Path $stTemp 'no such file'
                function Get-LmuIniProblem([string]$Path) { return '' }
                $script:Drafts['Monitor'].Screen = '1920,1080,60'
                $script:Drafts['VR'].Screen = '2560,1440,60'
                foreach ($id in 'test-screen-2', 'test-screen-3') { $script:Drafts['VR'].Chips[$id] = $false }
                Show-ModeDraft 'VR'
                function Get-MainModes { return '2560,1440,60', '2560,1440,240' }
                function Set-RowPlan($Plan, $List) { foreach ($one in $script:stRow) { $one.Main = ($one.Id -eq $Plan.Places[0].Id); $one.X += 2560 }; return '' }
                $script:stLineUp = { param($Ids) @{ Ids = @($Ids[1], $Ids[0], $Ids[2]); Go = $true; Keep = $true } }
                Invoke-Click $script:Ui.TriplesLineUp
                Assert-That ($script:TriplesOldMain -eq 'test-screen-1') "The old main screen: $($script:TriplesOldMain) $($script:Ui.TriplesNote.Text)"
                Invoke-Click $script:Ui.TriplesDoneButton
                Assert-That ($script:Drafts['Monitor'].Screen -eq '2560,1440,240' -and $script:Drafts['VR'].Screen -eq '2560,1440,60') "Monitor $($script:Drafts['Monitor'].Screen), VR $($script:Drafts['VR'].Screen). $($script:Ui.TriplesNote.Text)"
                $chips = $script:Drafts['VR'].Chips
                Assert-That ($chips['test-screen-2'] -and -not $chips['test-screen-1'] -and -not $chips['test-screen-3']) "VR has on: $(@($chips.Keys | Where-Object { $chips[$_] }) -join ' ')"
                $script:stRow = @(New-FakeRow)
                $script:stLineUp = $null
                $script:TriplesSaved = New-Triples
                Open-TriplesPage
                # The two buttons for the guide, and the border.
                $script:stGuided = @()
                Invoke-Click $script:Ui.TriplesWhich
                Invoke-Click $script:Ui.TriplesSmooth
                Assert-That (($script:stGuided -join ' ') -eq 'Choose Fps') "The guide: $($script:stGuided -join ' ')"
                Assert-That ($script:Ui.TriplesBorder.Visibility -eq 'Collapsed') 'The border shows without LMU'
                $script:Ui.TriplesAllow.IsChecked = $true
                Update-TriplesHint
                Assert-That ($script:Ui.TriplesBorder.Visibility -eq 'Visible' -and -not $script:Ui.TriplesBorder.IsChecked) 'The border should be there, and off'
                Set-TriplesJoined $true
                Update-TriplesHint
                Assert-That ($script:Ui.TriplesBorder.Visibility -eq 'Collapsed' -and $script:Ui.TriplesLineUp.Visibility -eq 'Collapsed') 'With Surround there is nothing to line up'
                Exit-TriplesPage
                Close-Setup
                # Saved and read back. Older files have none of it.
                $set = New-Triples
                Assert-That ($set.Line -and -not $set.Border -and -not $set.Order.Count) 'How it starts is not right'
                $set.Line = $false; $set.Border = $true; $set.Order = @('a', 'b', 'c')
                $back = ConvertTo-Triples (ConvertFrom-Json (Format-ShareJson (Format-Triples $set)))
                Assert-That (-not $back.Line -and $back.Border -and ($back.Order -join '') -eq 'abc') 'It is not read back'
                $old = ConvertTo-Triples (ConvertFrom-Json '{ "allow": true, "size": 27, "distance": 60, "angle": 55, "gap": 1 }')
                Assert-That ($old.Allow -and $old.Line -and -not $old.Border) 'Triples from before are not read right'
                foreach ($bad in '["a","b"]', '["a","a","b"]', '["a","b","c","d"]', '"abc"', '[1,2,3]') { Assert-That (-not (ConvertTo-Triples (ConvertFrom-Json "{ `"order`": $bad }")).Order.Count) "Accepted as an order: $bad" }
            } finally {
                $script:stLineUp = $null
                $script:Triples = New-Triples
                Remove-Item -LiteralPath $SettingsFile, $StateFile, (Get-TriplesFile) -Force -ErrorAction SilentlyContinue
                Clear-Settings
                Update-Cards
            }
        }

        Invoke-Case 'The guide for triples: every tab fits, its buttons work, and the numbers suit the screen' {
            foreach ($pair in @(240, '120 80'), @(239, '120 80'), @(144, '144 72'), @(360, '120 90'), @(180, '90 60'), @(60, '60'), @(100, '100'), @(165, ''), @(50, '50'), @(1, ''), @(0, '')) {
                Assert-That ((@((Get-FpsCaps $pair[0]).Caps) -join ' ') -eq $pair[1]) "$($pair[0]) Hz: $(@((Get-FpsCaps $pair[0]).Caps) -join ' ')"
            }
            foreach ($rate in 0, 50, 59, 60, 75, 100, 144, 165, 175, 240, 360, 480) {
                function Get-CurrentScreen { return "2560,1440,$rate" }
                $box = New-TriplesGuideBox
                $box.Show()
                foreach ($tab in $GuideTabs.Keys) {
                    Show-GuideTab $box $tab
                    $box.UpdateLayout()
                    Update-Ui
                    $cut = @(Get-CutText $box.Content)
                    Assert-That (-not $cut.Count) "$tab at $rate Hz, cut off: $($cut -join ' ; ')"
                    Assert-That (@($box.FindName('Pages').Children | Where-Object { $_.Visibility -eq 'Visible' }).Count -eq 1) "$tab does not show alone"
                }
                foreach ($tab in $GuideTabs.Keys) {
                    $guide = Get-TriplesGuide $tab $rate
                    foreach ($side in 'LeftLines', 'RightLines') {
                        Assert-That ($guide[$side].Count -ge 4 -and -not @($guide[$side] | Where-Object { $_ -isnot [string] -or $_.Length -gt 260 }).Count) "$tab at $rate Hz: $side has $($guide[$side].Count) lines"
                    }
                }
                Assert-That ($box.ActualHeight -le 700 -and $box.ActualWidth -le 900) "The guide is $($box.ActualWidth) x $($box.ActualHeight)"
                $box.Close()
            }
            function Get-CurrentScreen { return '2560,1440,240' }
            $box = New-TriplesGuideBox 'Fps'
            $box.Show()
            Update-Ui
            Assert-That ($box.FindName('NvidiaButton').Visibility -eq 'Visible') 'The button for the NVIDIA Control Panel is not there'
            function Get-StartAppIds { return @('Something!Else', 'NVIDIACorp.NVIDIAControlPanel_56jybvy8sckqj!NVIDIACorp.NVIDIAControlPanel') }
            $script:stOpened = @()
            Invoke-Click $box.FindName('NvidiaButton')
            Assert-That ($script:stOpened[0] -eq 'shell:AppsFolder\NVIDIACorp.NVIDIAControlPanel_56jybvy8sckqj!NVIDIACorp.NVIDIAControlPanel') "Opened: $($script:stOpened -join ', ')"
            function Get-StartAppIds { return @() }
            function Find-NvidiaPanel { return '' }
            $stNotes.Clear()
            Invoke-Click $box.FindName('NvidiaButton')
            Assert-That ($script:stOpened.Count -eq 1 -and $stNotes.Count -eq 1 -and $stNotes[0] -match 'was not found') 'It does not say that it is not there'
            $stNotes.Clear()
            Invoke-Click @($box.FindName('Tabs').Children | Where-Object { $_.Uid -eq 'Setup' })[0]
            Assert-That ($box.FindName('NvidiaButton').Visibility -eq 'Hidden' -and @($box.FindName('Pages').Children | Where-Object { $_.Uid -eq 'Setup' })[0].Visibility -eq 'Visible') 'The tab does not open'
            Show-GuideTab $box 'Gsync'
            Assert-That ($box.FindName('MpoButton').Visibility -eq 'Visible') 'The MPO button is not there'
            Invoke-Click $box.FindName('MpoButton')
            Assert-That ($script:stOpened[1] -like 'https://nvidia.custhelp.com/*') "Opened: $($script:stOpened -join ', ')"
            Invoke-Click $box.FindName('OkButton')
            Assert-That (-not $box.IsVisible) 'The button does not close it'
            # On a small screen it is drawn smaller, so the buttons stay on it.
            $box = New-TriplesGuideBox
            $box.Show()
            $box.UpdateLayout()
            Set-BoxFit $box (New-Object System.Windows.Rect(0, 0, 1024, 500))
            Update-Ui
            Assert-That ($box.ActualHeight -le 500) "On a small screen it is $($box.ActualHeight) high"
            Assert-That ($box.Top -ge 0 -and $box.Top + $box.ActualHeight -le 501) "On a small screen it is at $($box.Top)"
            $box.Close()
        }

        Invoke-Case 'The setup wizard: every step fits, says what is missing, and ends with everything saved' {
            function Get-ScreenRate($Screen) { return $script:stHz["$($Screen.Id)"] }
            function Get-ScreenRates($Screen, [int]$Width, [int]$Height) { return 60, 120, 240 }
            $script:stHz = @{ 'test-screen-1' = 240; 'test-screen-2' = 240; 'test-screen-3' = 60 }
            $script:stRow = @(New-FakeRow)
            function Get-ScreenList { return @($script:stRow) }
            function Set-RowPlan($Plan, $List) { foreach ($id in @($script:stHz.Keys)) { $script:stHz[$id] = 240 }; return '' }
            $lmu = Join-Path $stTemp 'wizard lmu'
            $file = [System.IO.Path]::Combine($lmu, 'UserData', 'Config_DX11.ini')
            # Straight across: flat, square and in between.
            $set = New-Triples
            $set.Size = 27; $set.Gap = 1
            $one = (Get-PanelSize 27 2560 1440).Width * 100 + 2
            foreach ($angle in 0, 30, 45, 55, 60, 90) {
                $got = Get-AngleFromAcross $set ($one * (1 + 2 * [math]::Cos($angle * [math]::PI / 180))) 2560 1440
                Assert-That ($got -eq $angle) "$angle degrees becomes $got"
            }
            Assert-That ($null -eq (Get-AngleFromAcross $set ($one * 3.2) 2560 1440) -and $null -eq (Get-AngleFromAcross $set ($one * 0.8) 2560 1440) -and $null -eq (Get-AngleFromAcross (New-Triples) 150)) 'An angle for a distance that cannot be'
            foreach ($pair in @('24,5', 24.5), @(' .5 ', 0.5), @('27.', 27), @('0', 0)) { Assert-That ((Read-TypedNumber $pair[0]) -eq $pair[1]) "'$($pair[0])' is read as $(Read-TypedNumber $pair[0])" }
            foreach ($bad in '', 'x', '1,2,3', '-4', '12345') { Assert-That ($null -eq (Read-TypedNumber $bad)) "'$bad' is read as a number" }
            try {
                $script:Triples = New-Triples
                Reset-Screens
                $script:Configured = $true
                $script:LmuFolderOverride = Join-Path $stTemp 'no lmu'
                Save-Settings
                Open-Setup
                Select-NoScreenChange
                Open-TriplesPage
                $box = New-WizardBox
                $box.Show()
                $box.UpdateLayout()
                Update-Ui
                $high = $box.ActualHeight
                Assert-That ($high -le 700 -and $box.ActualWidth -le 700) "The wizard is $($box.ActualWidth) x $high"
                function Test-Step([string]$Step, [string]$Why) {
                    $box.UpdateLayout()
                    Update-Ui
                    $cut = @(Get-CutText $box.Content)
                    Assert-That ($box.Tag.Step -eq $Step -and -not $cut.Count) "$Why At $($box.Tag.Step), '$($box.FindName('Say').Text)', cut off: $($cut -join ' ; ')"
                    Assert-That (@($box.FindName('Pages').Children | Where-Object { $_.Visibility -eq 'Visible' }).Count -eq 1) "$Step does not show alone"
                }
                $next = $box.FindName('NextButton')
                Test-Step 'Sim' 'It does not start with the sim.'
                Assert-That ($box.FindName('BackButton').Visibility -eq 'Hidden' -and $box.FindName('StepText').Text -eq 'Step 1 of 7') "The first step: $($box.FindName('StepText').Text)"
                Invoke-Click $next
                Test-Step 'Sim' 'It goes on without a sim.'
                Assert-That ($box.FindName('Say').Text -match '^Tick the sim') "It says: $($box.FindName('Say').Text)"
                $box.FindName('LmuTick').IsChecked = $true
                Invoke-Click $box.FindName('LmuTick')
                Assert-That ($script:Ui.TriplesAllow.IsChecked -and $box.FindName('Say').Text -eq '') 'The tick does not reach the triples screen'
                Invoke-Click $next
                Test-Step 'Sim' 'It goes on without the file.'
                Assert-That ($box.FindName('Say').Text -match 'was not found') "It says: $($box.FindName('Say').Text)"
                [void][System.IO.Directory]::CreateDirectory((Split-Path -Parent $file))
                [System.IO.File]::WriteAllText($file, $stIni)
                $script:stPlace = $file
                Invoke-Click $box.FindName('LmuBrowse')
                Assert-That ($script:TriplesFile -eq $file -and $box.FindName('LmuBrowse').Visibility -eq 'Collapsed' -and $box.FindName('LmuFound').Text -match '^Found' -and $box.Content.IsEnabled) "After showing it: $($box.FindName('LmuFound').Text)"
                Invoke-Click $next
                Test-Step 'Screens' 'The sim is not enough.'
                Assert-That ($next.Content -eq 'Skip for now') 'One screen runs at another rate, and it says they are lined up'
                $script:stHz['test-screen-3'] = 120; $script:stHz['test-screen-1'] = 120; $script:stHz['test-screen-2'] = 120
                Assert-That ((Test-LinedUp) -and (Get-MoreRate) -eq 240) "All at 120: $(Test-LinedUp), more: $(Get-MoreRate)"
                $script:stHz['test-screen-1'] = 240; $script:stHz['test-screen-2'] = 240; $script:stHz['test-screen-3'] = 60
                $script:stLineUp = { param($Ids) @{ Ids = $Ids; Go = $false; Keep = $true } }
                Invoke-Click $box.FindName('LineUpButton')
                Assert-That ($next.Content -eq 'Skip for now' -and $box.FindName('Say').Text -eq '' -and $box.Content.IsEnabled) "After Cancel: $($box.FindName('Say').Text)"
                $script:stLineUp = { param($Ids) @{ Ids = $Ids; Go = $true; Keep = $true } }
                Invoke-Click $box.FindName('LineUpButton')
                Test-Step 'Screens' 'Lining up goes somewhere.'
                Assert-That ($next.Content -eq 'Next' -and $box.FindName('Say').Text -eq 'Lined up: three times 2560 x 1440 at 240 Hz.') "Lined up: $($next.Content), $($box.FindName('Say').Text)"
                Invoke-Click $next
                Test-Step 'Monitor' 'After the screens.'
                foreach ($name in 'SizeBox', 'GapBox') { $box.FindName($name).Text = '' }
                Invoke-Click $next
                Test-Step 'Monitor' 'It goes on without a size.'
                Assert-That ($box.FindName('Say').Text -match '^Fill in the size') "It says: $($box.FindName('Say').Text)"
                $box.FindName('SizeBox').Text = '27'
                Invoke-Click $next
                Assert-That ($box.FindName('Say').Text -match '^Fill in the bezel gap') "It says: $($box.FindName('Say').Text)"
                $box.FindName('GapBox').Text = '0,3'
                $box.FindName('MonitorPick').SelectedIndex = 3
                Assert-That ($script:Ui.TriplesMonitor.SelectedIndex -eq 3 -and $box.FindName('SizeBox').Text -eq $script:Ui.TriplesSize.Text -and $script:Ui.TriplesSize.Text) "The monitor: $($script:Ui.TriplesMonitor.SelectedIndex), $($box.FindName('SizeBox').Text)"
                $box.FindName('SizeBox').Text = '27'
                Assert-That ($box.FindName('MakerButton').Visibility -eq $script:Ui.TriplesMaker.Visibility) 'Use those does not follow'
                $box.FindName('GapBox').Text = '0.3'
                Invoke-Click $next
                Test-Step 'Eyes' 'After the monitor.'
                $box.FindName('EyesBox').Text = '3'
                Invoke-Click $next
                Assert-That ($box.Tag.Step -eq 'Eyes' -and $box.FindName('Say').Text -match '^Fill in how far') "It says: $($box.FindName('Say').Text)"
                $box.FindName('EyesBox').Text = '24'
                Invoke-Click $box.FindName('CmButton')
                Assert-That ($box.FindName('EyesBox').Text -eq (60.96).ToString('0.#') -or $box.FindName('EyesBox').Text -eq (61).ToString('0.#')) "24 inches in cm: $($box.FindName('EyesBox').Text)"
                Assert-That ($box.FindName('EyesLabel').Text -match 'cm$' -and $box.FindName('CmButton').Tag -eq 'On') 'The unit does not change'
                Invoke-Click $box.FindName('InchButton')
                Assert-That ($box.FindName('EyesBox').Text -eq '24') "Back to inches: $($box.FindName('EyesBox').Text)"
                Invoke-Click $next
                Test-Step 'Angle' 'After the eyes.'
                Invoke-Click $next
                Assert-That ($box.Tag.Step -eq 'Angle' -and $box.FindName('Say').Text -match '^Fill in the angle') "It says: $($box.FindName('Say').Text)"
                $one = (Get-PanelSize 27 2560 1440).Width * 100 + 2 * 0.3 * 2.54
                $box.FindName('AcrossBox').Text = ([math]::Round($one * 2 / 2.54, 1)).ToString([System.Globalization.CultureInfo]::InvariantCulture)
                Assert-That ($box.FindName('AngleBox').Text -eq '60' -and $script:Ui.TriplesAngle.Text -eq '60' -and $box.FindName('AcrossBox').Text) "Straight across gives $($box.FindName('AngleBox').Text)"
                Invoke-Click $box.FindName('CmButton')
                Assert-That ($box.FindName('AngleBox').Text -eq '60' -and [math]::Abs((Read-TypedNumber $box.FindName('AcrossBox').Text) - $one * 2) -lt 0.4) "In cm: $($box.FindName('AcrossBox').Text)"
                Invoke-Click $box.FindName('InchButton')
                $box.FindName('AcrossBox').Text = '999'
                Assert-That ($box.FindName('Say').Text -match 'does not fit three screens') "It says: $($box.FindName('Say').Text)"
                $box.UpdateLayout()
                Test-Step 'Angle' 'With a wrong distance.'
                Invoke-Click $next
                Assert-That ($box.Tag.Step -eq 'Angle' -and $box.FindName('Say').Text -match 'does not fit three screens') 'It goes on with a distance that cannot be'
                # Another size gives another angle for the same distance.
                $box.FindName('AcrossBox').Text = '48'
                $was = $box.FindName('AngleBox').Text
                $box.FindName('SizeBox').Text = '32'
                Assert-That ([int]$box.FindName('AngleBox').Text -gt [int]$was -and $box.FindName('AcrossBox').Text -eq '48') "Another size: $was becomes $($box.FindName('AngleBox').Text)"
                $box.FindName('SizeBox').Text = '27'
                Assert-That ($box.FindName('AngleBox').Text -eq $was) "And back: $($box.FindName('AngleBox').Text)"
                $box.FindName('AngleBox').Text = '55'
                Assert-That (-not $box.FindName('AcrossBox').Text) 'The distance stays with an angle you typed'
                Assert-That ($script:Ui.TriplesAngle.Text -eq '55' -and $box.FindName('Say').Text -eq '') 'The angle does not reach the triples screen'
                Invoke-Click $next
                Test-Step 'After' 'After the angle.'
                Invoke-Click $box.FindName('OffButton')
                Assert-That ($script:Ui.TriplesSidesOff.IsChecked -and $box.FindName('OffButton').Tag -eq 'On' -and -not $box.FindName('OnButton').Tag) 'The side screens do not go off'
                $box.FindName('ReturnTick').IsChecked = $true
                Invoke-Click $box.FindName('ReturnTick')
                Invoke-Click $next
                Test-Step 'Done' 'After the last question.'
                Assert-That ($next.Content -eq 'Save and finish' -and $box.FindName('Lines').Children.Count -ge 8) 'The last step is not complete'
                Assert-That ($box.ActualHeight -le 740) "The last step makes it $($box.ActualHeight) high"
                Invoke-Click $box.FindName('BackButton')
                Test-Step 'After' 'Back.'
                Invoke-Click $next
                $said = @(Get-WizardLines $box.Tag) -join ' | '
                Assert-That ($said -match 'Sim: Le Mans Ultimate' -and $said -match 'lined up, 7680 x 1440' -and $said -match '27 inch screens, eyes 24 inch away, sides at 55 degrees' -and $said -match 'new mode called Triples') "It comes down to: $said"
                Invoke-Click $next
                Assert-That ($box.Tag.Go -and -not $box.IsVisible) 'The last button does not finish it'

                # Finished: it is saved, and the new mode is there.
                $script:stWizard = $true
                $script:stHelped = 0
                Invoke-Click $script:Ui.TriplesWizard
                Assert-That ($script:Ui.HomePage.Visibility -eq 'Visible' -and $script:Triples.Allow -and $script:Triples.Angle -eq 55 -and [math]::Abs($script:Triples.Distance - 60.96) -lt 0.01) "Saved: $(Format-ShareJson (Format-Triples $script:Triples)) $($script:Ui.TriplesNote.Text)"
                $made = @($ModeNames | Where-Object { $Screens[$_].Triples })
                Assert-That ($made.Count -eq 1 -and $Screens[$made[0]].Name -eq 'Triples' -and @($Screens['Monitor'].Off | Where-Object { $_ }).Count -eq 2 -and -not @($Screens[$made[0]].Off | Where-Object { $_ }).Count -and $Screens[$made[0]].Return -and -not $Screens['Monitor'].Return) "The modes: $(@($ModeNames | ForEach-Object { "$($Screens[$_].Name) off $(@($Screens[$_].Off) -join ',')" }) -join ' ; ')"
                Assert-That ($script:stHelped -eq 1) 'The steps in LMU do not show the first time'
                Assert-That ([System.IO.File]::ReadAllText($file) -ceq $stIni) "LMU's file was changed by the wizard"
                # Closed halfway: nothing is saved, and what you filled in is still there.
                Open-Setup
                Open-TriplesPage
                $before = Get-Content -LiteralPath (Get-TriplesFile) -Raw
                $script:Ui.TriplesAngle.Text = '40'
                $script:stWizard = $false
                Invoke-Click $script:Ui.TriplesWizard
                Assert-That ($script:Ui.TriplesPage.Visibility -eq 'Visible' -and $script:Ui.TriplesAngle.Text -eq '40' -and $script:Ui.TriplesNote.Text -match 'nothing is saved yet' -and (Get-Content -LiteralPath (Get-TriplesFile) -Raw) -ceq $before) "Closed: $($script:Ui.TriplesNote.Text)"
                # With Surround there are fewer steps. No screen at all is no reason to crash.
                Set-TriplesJoined $true
                Assert-That ((@(Get-WizardSteps) -join ' ') -eq 'Sim Monitor Eyes Angle After Done') "With Surround: $(@(Get-WizardSteps) -join ' ')"
                Set-TriplesJoined $false
                foreach ($few in 0, 1, 2) {
                    $script:stRow = @(New-FakeRow | Select-Object -First $few)
                    Set-TriplesJoined $false
                    $box = New-WizardBox
                    $box.Show()
                    foreach ($step in 'Screens', 'Angle', 'Done') { Show-WizardStep $box $step; Test-Step $step "With $few screens." }
                    $box.Close()
                }
                $script:stRow = @(New-FakeRow)
                Exit-TriplesPage
                Close-Setup
            } finally {
                $script:stLineUp = $null
                $script:stWizard = $false
                $script:stPlace = ''
                $script:LmuFolderOverride = Join-Path $stTemp 'no lmu'
                $script:Triples = New-Triples
                Remove-Item -LiteralPath $SettingsFile, $StateFile, (Get-TriplesFile) -Force -ErrorAction SilentlyContinue
                Clear-Settings
                Update-Cards
            }
        }

        Invoke-Case 'Check my triples: finds each thing that is wrong, fixes what it can, and leaves the rest alone' {
            function Get-ScreenRate($Screen) { return $script:stHz["$($Screen.Id)"] }
            function Get-ScreenRates($Screen, [int]$Width, [int]$Height) { return 60, 120, 240 }
            $script:stHz = @{ 'test-screen-1' = 240; 'test-screen-2' = 240; 'test-screen-3' = 240 }
            $script:stRow = @(New-FakeRow)
            function Get-ScreenList { return @($script:stRow) }
            function Set-RowPlan($Plan, $List) {
                foreach ($place in $Plan.Places) { $one = @($script:stRow | Where-Object { $_.Id -eq $place.Id })[0]; $one.X = $place.X; $one.Y = $place.Y; $script:stHz[$place.Id] = $place.Hz }
                return ''
            }
            $script:stGame = $false
            function Get-RunningGame { if ($script:stGame) { return @{ ProcessName = 'x' } } }
            $script:stFrame = $null
            function Get-LmuWindow { return $script:stFrame }
            $lmu = Join-Path $stTemp 'check lmu'
            $file = [System.IO.Path]::Combine($lmu, 'UserData', 'Config_DX11.ini')
            [void][System.IO.Directory]::CreateDirectory((Split-Path -Parent $file))
            [System.IO.File]::WriteAllText($file, $stIni)
            function Get-Bad { return (@(Get-TriplesCheck | Where-Object { $_.Mark -eq 'bad' } | ForEach-Object { "$($_.Text) [$($_.Fix)]" }) -join ' | ') }
            function Set-Line([string]$Key, [string]$Value) { [System.IO.File]::WriteAllText($file, ([System.IO.File]::ReadAllText($file) -replace "(?m)^$Key=[^\r\n/]*", "$Key=$Value")) }
            try {
                $script:Triples = New-Triples
                Reset-Screens
                $script:Configured = $true
                Assert-That ((Get-Bad) -eq 'Triples are not set up yet [Wizard]') "Not set up: $(Get-Bad)"
                $set = $script:Triples
                $set.Allow = $true; $set.Size = 27; $set.Distance = 60; $set.Angle = 55; $set.Gap = 1
                $script:LmuFolderOverride = $lmu
                $script:ModeNames = @('VR', 'Monitor', 'm1')
                $Screens['m1'] = New-Mode 'Triples' 'wheel'
                $Screens['m1'].Triples = $true
                Set-LastMode 'Monitor'
                Assert-That ((Get-Bad) -eq 'Your triples mode is not on now [Start]') "Another mode: $(Get-Bad)"
                Set-LastMode 'm1'
                Set-ScreenOnly
                Assert-That ((Get-Bad) -match 'not on now') 'Back to normal screen counts as on'
                Set-LastMode 'm1'
                Remove-Item -LiteralPath (Get-ScreenOnlyFile) -Force -ErrorAction SilentlyContinue
                Assert-That ((Get-Bad) -eq "LMU's resolution is 2560 x 1440 [Lmu] | LMU is on Borderless [Lmu] | Multiview is off in LMU [Lmu]") "LMU as it was: $(Get-Bad)"
                Open-Setup
                Open-TriplesPage
                $box = New-CheckBox
                $box.Show()
                $box.UpdateLayout()
                Update-Ui
                $cut = @(Get-CutText $box.Content)
                Assert-That (-not $cut.Count -and $box.FindName('Total').Text -eq '3 things are not right yet.') "$($box.FindName('Total').Text) Cut off: $($cut -join ' ; ')"
                Invoke-CheckFix $box 'Lmu'
                Assert-That (-not (Get-Bad) -and $box.FindName('Say').Text -eq 'Fixed.' -and $box.FindName('Total').Text -match '^Everything is right') "After fixing: $(Get-Bad) $($box.FindName('Say').Text)"
                Assert-That (Test-Path -LiteralPath (Get-LmuOriginal $file)) 'The original was not saved first'
                # One thing at a time. What was fine-tuned in LMU stays.
                Set-Line 'LeftView' '(0.111, 0.222, 0.333, 44.000, 0.005) '
                Set-Line 'WindowedMode' '0'; Set-Line 'Borderless' '1'
                Assert-That ((Get-Bad) -eq 'LMU is on Borderless [Lmu]') "Borderless: $(Get-Bad)"
                Invoke-CheckFix $box 'Lmu'
                Assert-That (-not (Get-Bad) -and [System.IO.File]::ReadAllText($file) -match '(?m)^LeftView=\(0\.111, 0\.222, 0\.333, 44\.000, 0\.005\)') "Borderless fixed: $(Get-Bad) $([System.IO.File]::ReadAllText($file))"
                Set-Line 'WindowedMode' '0'; Set-Line 'Borderless' '0'
                Assert-That ((Get-Bad) -eq 'LMU is on full screen [Lmu]') "Full screen: $(Get-Bad)"
                Invoke-CheckFix $box 'Lmu'
                Set-Line 'SubViews' '0'
                Assert-That ((Get-Bad) -eq 'Multiview is off in LMU [Lmu]') "Multiview: $(Get-Bad)"
                Invoke-CheckFix $box 'Lmu'
                Set-Line 'VideoResW' '5760'; Set-Line 'VideoResH' '1080'
                Assert-That ((Get-Bad) -eq "LMU's resolution is 5760 x 1080 [Lmu]") "Resolution: $(Get-Bad)"
                Invoke-CheckFix $box 'Lmu'
                Assert-That (-not (Get-Bad)) "All fixed: $(Get-Bad)"
                # New numbers in Setup have to go in.
                $script:Triples.Angle = 40
                Assert-That ((Get-Bad) -eq 'Your numbers from Setup are not in LMU yet [Lmu]') "Another angle: $(Get-Bad)"
                Invoke-CheckFix $box 'Lmu'
                Assert-That (-not (Get-Bad) -and [System.IO.File]::ReadAllText($file) -match '(?m)^LeftView=\([^)]*, 40\.000, ') "The angle is in: $(Get-Bad)"
                $script:Triples.Angle = 55
                Invoke-CheckFix $box 'Lmu'
                # Fine-tuned in LMU, and never seen by Race Mode since: that stays when something else is put right.
                Set-Line 'LeftView' '(0.111, 0.222, 0.333, 44.000, 0.005) '
                Set-Line 'SubViews' '0'
                Invoke-CheckFix $box 'Lmu'
                Assert-That (-not (Get-Bad) -and [System.IO.File]::ReadAllText($file) -match '(?m)^LeftView=\(0\.111, 0\.222') "Fine-tuned: $(Get-Bad)"
                # The list is old: another mode was started meanwhile. Then nothing is done.
                Set-Line 'SubViews' '0'
                Update-CheckBox $box
                Set-LastMode 'Monitor'
                $was = [System.IO.File]::ReadAllText($file)
                Invoke-CheckFix $box 'Lmu'
                Assert-That ([System.IO.File]::ReadAllText($file) -ceq $was -and $box.FindName('Say').Text -match 'nothing was done') "An old list: $($box.FindName('Say').Text)"
                Set-LastMode 'm1'
                # A file that cannot be written is said, and the box goes on.
                Set-ItemProperty -LiteralPath $file -Name IsReadOnly -Value $true
                Invoke-CheckFix $box 'Lmu'
                Set-ItemProperty -LiteralPath $file -Name IsReadOnly -Value $false
                Assert-That ($box.FindName('Say').Text -match 'not right yet' -and $box.Content.IsEnabled -and -not $script:Busy) "Read-only: $($box.FindName('Say').Text)"
                $stNotes.Clear()
                Invoke-CheckFix $box 'Lmu'
                Assert-That (-not (Get-Bad)) "After read-only: $(Get-Bad)"
                # With LMU open its file is left alone, and its window counts.
                $script:stLmuOpen = @(@{ Id = 1 })
                $script:stGame = $true
                Assert-That (-not (Get-Bad) -and @(Get-TriplesCheck | Where-Object { $_.Text -match 'window does not show yet' }).Count) "LMU loading: $(Get-Bad)"
                # Its window: fills them, a little off, in the wrong place, and too small.
                $script:stMoves = @()
                $script:stDeaf = $false
                function Move-LmuWindow($Window, $Place) { if ($script:stDeaf) { return $false }; $script:stMoves += 'move'; $script:stFrame = New-FakeLmu $Place.X $Place.Y $Place.Width $Place.Height; return $true }
                function Remove-LmuFrame($Window, $Place) { $script:stMoves += 'border'; $script:stFrame = New-FakeLmu $Place.X $Place.Y $Place.Width $Place.Height $false; return $true }
                function Get-WindowRow { return (@(Get-TriplesCheck | Where-Object { $_.Text -match "^LMU's window" } | ForEach-Object { "$($_.Mark) $($_.Text) [$($_.Fix)]" }) -join ' | ') }
                $fills = "ok LMU's window fills your three screens []"
                $script:stFrame = New-FakeLmu -2560 0 7680 1440
                Assert-That ((Get-WindowRow) -eq $fills) "Exactly there: $(Get-WindowRow)"
                Assert-That (-not @(Get-TriplesCheck | Where-Object { $_.Text -eq 'Close LMU first' }).Count) 'It says to close LMU although all is right'
                $script:stFrame = New-FakeLmu -2552 31 7680 1440
                Assert-That ((Get-WindowRow) -eq "bad LMU's window is a little off [Place]") "A little off: $(Get-WindowRow)"
                Update-CheckBox $box
                Invoke-CheckFix $box 'Place'
                Assert-That ((Get-WindowRow) -eq $fills -and $box.FindName('Say').Text -eq 'Fixed.' -and ($script:stMoves -join ' ') -eq 'move') "A little off, fixed: $(Get-WindowRow) $($box.FindName('Say').Text) $($script:stMoves -join ' ')"
                foreach ($x in 0, -5120, 234) {
                    $script:stFrame = New-FakeLmu $x 0 7680 1440
                    Assert-That ((Get-Bad) -eq "LMU's window does not fill your three screens [Place]") "On two screens: $(Get-Bad)"
                    Update-CheckBox $box
                    $box.UpdateLayout()
                    $cut = @(Get-CutText $box.Content)
                    Assert-That (-not $cut.Count) "Cut off: $($cut -join ' ; ')"
                    Invoke-CheckFix $box 'Place'
                    Assert-That (-not (Get-Bad) -and (Get-WindowRow) -eq $fills -and $box.FindName('Say').Text -eq 'Fixed.') "On two screens, fixed: $(Get-WindowRow) $($box.FindName('Say').Text)"
                }
                Assert-That ($script:stMoves -notcontains 'border') 'It took the border off without the tick'
                # It does not answer.
                $script:stFrame = New-FakeLmu 0 0 7680 1440
                $script:stDeaf = $true
                Update-CheckBox $box
                Invoke-CheckFix $box 'Place'
                Assert-That ($box.FindName('Say').Text -match 'did not answer') "No answer: $($box.FindName('Say').Text)"
                $script:stDeaf = $false
                # It puts itself back every time.
                & {
                    function Move-LmuWindow($Window, $Place) { $script:stMoves += 'move'; return $true }
                    $script:stMoves = @()
                    Update-CheckBox $box
                    Invoke-CheckFix $box 'Place'
                    Assert-That ($script:stMoves.Count -eq 3 -and $box.FindName('Say').Text -match 'back every time.*Take the border off') "Stubborn: $($script:stMoves.Count) $($box.FindName('Say').Text)"
                }
                # Closed since the list was made: nothing is done.
                $script:stMoves = @()
                $script:stLmuOpen = @()
                Invoke-CheckFix $box 'Place'
                Assert-That (-not $script:stMoves.Count -and $box.FindName('Say').Text -match 'nothing was done') "Closed since: $($box.FindName('Say').Text)"
                $script:stLmuOpen = @(@{ Id = 1 })
                # With the tick the border goes too.
                $script:Triples.Border = $true
                $script:TriplesSaved.Border = $true; $script:TriplesDraft.Border = $true; $script:Ui.TriplesBorder.IsChecked = $true
                $script:stFrame = New-FakeLmu -2560 0 7680 1440
                Assert-That ((Get-WindowRow) -eq "$fills | bad LMU's window still has its border [Place]") "Still a border: $(Get-WindowRow)"
                Update-CheckBox $box
                Invoke-CheckFix $box 'Place'
                Assert-That ((Get-WindowRow) -eq $fills -and ($script:stMoves -join ' ') -eq 'border') "The border: $(Get-WindowRow) $($script:stMoves -join ' ')"
                $script:Triples.Border = $false
                $script:TriplesSaved.Border = $false; $script:TriplesDraft.Border = $false; $script:Ui.TriplesBorder.IsChecked = $false
                $script:stFrame = New-FakeLmu 880 495 800 450 $false
                Assert-That (-not (Get-Bad) -and @(Get-TriplesCheck | Where-Object { $_.Text -match 'still opening' }).Count) "The small window while it loads: $(Get-Bad)"
                $script:stFrame = New-FakeLmu 0 0 2560 1440 $false
                Assert-That ((Get-Bad) -eq "LMU's window does not fill your three screens []" -and @(Get-TriplesCheck | Where-Object { $_.More -match 'Close LMU, press your triples mode' }).Count) "LMU on one screen: $(Get-Bad)"
                Set-Line 'SubViews' '0'
                $was = [System.IO.File]::ReadAllText($file)
                Assert-That ((Get-Bad) -match 'Multiview is off in LMU \[\]' -and @(Get-TriplesCheck | Where-Object { $_.Text -eq 'Close LMU first' }).Count) "A button while LMU is open: $(Get-Bad)"
                Repair-LmuTriples
                Assert-That ([System.IO.File]::ReadAllText($file) -ceq $was) "LMU's file was changed while it is open"
                $script:stLmuOpen = @(); $script:stGame = $false
                Invoke-CheckFix $box 'Lmu'
                # The screens.
                $script:stRow[2].Y = 40
                Assert-That ((Get-Bad) -eq 'Your screens are not level in Windows [LineUp]') "Not level: $(Get-Bad)"
                Invoke-CheckFix $box 'LineUp'
                Assert-That (-not (Get-Bad) -and $script:stRow[2].Y -eq 0) "Level: $(Get-Bad)"
                $script:stHz['test-screen-2'] = 60
                Assert-That ((Get-Bad) -eq 'Your screens do not run at the same refresh rate [LineUp]' -and @(Get-TriplesCheck | Where-Object { $_.More -match '60, 240, 240 Hz' }).Count) "Another rate: $(Get-Bad)"
                # With "Check this each time" off it asks which one is where.
                $script:Triples.Line = $false
                $script:stLineUp = { param($Ids) @{ Ids = $Ids; Go = $true; Keep = $true } }
                Invoke-CheckFix $box 'LineUp'
                $script:stLineUp = $null
                Assert-That (Test-TriplesUnsaved) 'It does not say that this has to be saved'
                $script:TriplesLined = ''
                $script:TriplesDraft = Copy-Triples $script:TriplesSaved
                Assert-That (-not (Get-Bad) -and $script:stHz['test-screen-2'] -eq 240) "The same rate: $(Get-Bad)"
                $script:Triples.Line = $true
                $script:Triples.Order = @('test-screen-3', 'test-screen-1', 'test-screen-2')
                Assert-That ((Get-Bad) -eq 'Your left and right screen are swapped in Windows [LineUp]') "Swapped: $(Get-Bad)"
                $script:Triples.Order = @()
                $script:stHz['test-screen-2'] = 239
                Assert-That (-not (Get-Bad)) "239 and 240 are the same: $(Get-Bad)"
                $script:stHz['test-screen-2'] = 240
                $script:stRow[1].Active = $false; $script:stRow[2].Active = $false
                Assert-That ((Get-Bad) -match '^Your three screens are not side by side \[LineUp\]') "Side screens off: $(Get-Bad)"
                $script:stRow = @(New-FakeRow | Select-Object -First 2)
                Assert-That ((Get-Bad) -match '^Windows sees 2 screens \[\]') "Two screens: $(Get-Bad)"
                $script:stRow = @(New-FakeScreens 1)
                $script:stRow[0].Width = 7680; $script:stRow[0].Height = 1440
                Assert-That ((Get-Bad) -match '^NVIDIA Surround or Eyefinity is on \[Nvidia\]') "Surround on: $(Get-Bad)"
                $script:Triples.Surround = $true
                Assert-That ((Get-Bad) -notmatch 'Surround|resolution|Borderless|full screen|Multiview') "With Surround: $(Get-Bad)"
                $script:stRow = @(New-FakeRow)
                Assert-That ((Get-Bad) -match '^NVIDIA Surround or Eyefinity is not on \[Nvidia\]') "Surround off: $(Get-Bad)"
                $script:Triples.Surround = $false
                # What you changed and did not save is said.
                Assert-That (-not (Test-TriplesUnsaved)) 'It says something is not saved'
                $script:Ui.TriplesAngle.Text = '30'
                Assert-That ((Test-TriplesUnsaved) -and @(Get-TriplesCheck | Where-Object { $_.Text -match 'not saved yet' }).Count -eq 1) 'It does not say that it is not saved'
                # The file is gone, and shown again.
                $script:LmuFolderOverride = Join-Path $stTemp 'no lmu'
                Assert-That ((Get-Bad) -eq "LMU's settings file was not found [File]") "No file: $(Get-Bad)"
                $script:stPlace = $file
                Invoke-CheckFix $box 'File'
                Assert-That (-not (Get-Bad) -and $script:Triples.File -eq $file -and $script:Triples.Angle -eq 55) "Shown: $(Get-Bad)"
                # Its other buttons.
                $script:stGuided = @()
                Invoke-CheckFix $box 'Fps'
                Invoke-CheckFix $box 'Nvidia'
                Assert-That (($script:stGuided -join ' ') -eq 'Fps Nvidia' -and $box.IsVisible) "The guide: $($script:stGuided -join ' ')"
                Invoke-Click $box.FindName('AgainButton')
                Invoke-CheckFix $box 'Start'
                Assert-That ($box.Tag.Next -eq 'Start' -and -not $box.IsVisible) 'Start it does not start it'
                # Started from there: Setup closes, the mode starts and the check comes back.
                Set-LastMode 'Monitor'
                $script:stStarted = @()
                function Start-Mode([string]$Id) { $script:stStarted += $Id; $script:Problems = 0; Set-LastMode $Id }
                $script:stChecks = 0
                function Read-TriplesCheck { $script:stChecks++; if ($script:stChecks -eq 1) { return 'Start' } else { return '' } }
                Invoke-Click $script:Ui.TriplesCheck
                Assert-That (-not $script:stStarted.Count -and $script:stChecks -eq 1 -and $script:Ui.TriplesPage.Visibility -eq 'Visible') 'It starts without a yes'
                $script:stYes = $true
                $script:stChecks = 0
                Invoke-Click $script:Ui.TriplesCheck
                Assert-That (($script:stStarted -join ' ') -eq 'm1' -and $script:stChecks -eq 2 -and $script:Ui.TriplesPage.Visibility -eq 'Visible') "Started $($script:stStarted -join ' '), checked $($script:stChecks) times"
                Exit-TriplesPage
                Close-Setup
                $script:Problems = 0
            } finally {
                if ($script:Ui.TriplesPage.Visibility -eq 'Visible') { Exit-TriplesPage }
                if ($script:Ui.SetupPage.Visibility -eq 'Visible') { Close-Setup }
                $script:stLineUp = $null
                $script:stYes = $false
                $script:stPlace = ''
                $script:stLmuOpen = @()
                $script:LmuFolderOverride = Join-Path $stTemp 'no lmu'
                $script:Triples = New-Triples
                Remove-Item -LiteralPath $SettingsFile, $StateFile, (Get-TriplesFile), (Get-TriplesStoreFile), (Get-ScreenOnlyFile) -Force -ErrorAction SilentlyContinue
                Clear-Settings
                Update-Cards
            }
        }

        Invoke-Case 'Back to normal when the sim closes: only with the tick, after a little while, and not in Setup' {
            $script:stGame = ''
            function Get-RunningGame { if ($script:stGame) { return @{ ProcessName = $script:stGame } } }
            $script:stBack = 0
            $script:stFront = $false
            function Test-FrontOpen($Names) { return $script:stFront }
            function Invoke-SwitchScreen([switch]$ByItself) { $script:stBack++; Set-ScreenOnly }
            function Step-Return([int]$Times) { foreach ($i in 1..$Times) { if ($script:ReturnWatch) { $script:ReturnWatch.Next = (Get-Date).AddSeconds(-1) }; Update-ReturnWatch } }
            Remove-Item -LiteralPath $SettingsFile -Force -ErrorAction SilentlyContinue
            function Reset-Return([string]$Id) { $script:stBack = 0; $script:stGame = ''; Set-LastMode $Id; Remove-Item -LiteralPath (Get-ScreenOnlyFile) -Force -ErrorAction SilentlyContinue; Start-ReturnWatch $Id }
            try {
                Reset-Screens
                $script:Configured = $true
                Reset-Return 'Monitor'
                Assert-That ($null -eq $script:ReturnWatch) 'It watches without the tick'
                $Screens['Monitor'].Return = $true
                Reset-Return 'Monitor'
                Step-Return 6
                Assert-That (-not $script:stBack -and $script:ReturnWatch) 'It goes back before the sim was open'
                $script:stGame = 'Le Mans Ultimate'; Step-Return 2
                $script:stGame = ''; Step-Return ($ReturnGrace - 1)
                $script:stGame = 'Le Mans Ultimate'; Step-Return 1          # it started itself again
                $script:stGame = ''; Step-Return ($ReturnGrace - 1)
                Assert-That (-not $script:stBack) 'A restart of the sim counts as closed'
                Step-Return 1
                Assert-That ($script:stBack -eq 1 -and $null -eq $script:ReturnWatch -and -not $script:Busy) "It went back $($script:stBack) times"
                # In Setup it waits until you are out of it.
                Reset-Return 'Monitor'
                $script:stGame = 'acs'; Step-Return 1; $script:stGame = ''
                Open-Setup
                Step-Return ($ReturnGrace + 2)
                Assert-That (-not $script:stBack -and $script:ReturnWatch) 'It goes back while you are in Setup'
                Close-Setup
                Step-Return 1
                Assert-That ($script:stBack -eq 1) 'It forgot about it after Setup'
                # iRacing's and Assetto Corsa's sim close after every session.
                foreach ($sim in 'iRacingSim64DX11', 'acs') {
                    Reset-Return 'Monitor'
                    $script:stGame = $sim; Step-Return 1; $script:stGame = ''
                    $script:stFront = $true
                    Step-Return ($ReturnGrace + 2)
                    Assert-That (-not $script:stBack) "It goes back between two sessions of $sim"
                    $script:stFront = $false
                    Step-Return $ReturnGrace
                    Assert-That ($script:stBack -eq 1) "It does not go back after $sim"
                }
                # The tick is changed while the mode is on.
                Reset-Return 'Monitor'
                $Screens['Monitor'].Return = $false
                Update-ReturnChoice
                Assert-That ($null -eq $script:ReturnWatch) 'It goes on without the tick'
                $Screens['Monitor'].Return = $true
                Update-ReturnChoice
                Assert-That ($null -ne $script:ReturnWatch) 'A new tick does nothing until the mode starts again'
                $script:ReturnWatch.Seen = $true
                Update-ReturnChoice
                Assert-That $script:ReturnWatch.Seen 'Save makes it forget that the sim was open'
                Set-Content -LiteralPath $SettingsFile -Value '{ "modes": { "Monitor": { "returnAfter": false } } }'
                $script:ReturnWatch.Gone = 50
                Step-Return 1
                Assert-That (-not $script:stBack -and $null -eq $script:ReturnWatch) 'It does not see that another window took the tick away'
                Remove-Item -LiteralPath $SettingsFile -Force
                # The same mode pressed again in another window: that one watches now.
                Reset-Return 'Monitor'
                $script:ReturnWatch.Seen = $true; $script:ReturnWatch.Gone = 50
                (Get-Item -LiteralPath $StateFile).LastWriteTimeUtc = (Get-Date).ToUniversalTime().AddSeconds(5)
                Step-Return 1
                Assert-That (-not $script:stBack -and $null -eq $script:ReturnWatch) 'It goes back just after the mode was started again'
                # Another mode, or back already.
                Reset-Return 'Monitor'
                $script:stGame = 'acs'; Step-Return 1; $script:stGame = ''
                Set-LastMode 'VR'
                Step-Return $ReturnGrace
                Assert-That (-not $script:stBack -and $null -eq $script:ReturnWatch) 'It goes on in another mode'
                # With the window closed it goes on out of sight, and always ends.
                Reset-Return 'Monitor'
                $script:ReturnWatch.Seen = $true; $script:ReturnWatch.Gone = 50
                Complete-ReturnWatch
                Assert-That ($script:stBack -eq 1 -and $null -eq $script:ReturnWatch) 'Out of sight it does not go back'
                Reset-Return 'Monitor'
                $script:ReturnWatch.Until = (Get-Date).AddSeconds(-1)
                Complete-ReturnWatch
                Assert-That (-not $script:stBack -and $null -eq $script:ReturnWatch) 'Out of sight it waits forever'
            } finally {
                $script:ReturnWatch = $null
                Remove-Item -LiteralPath $StateFile, (Get-ScreenOnlyFile) -Force -ErrorAction SilentlyContinue
                Reset-Screens
                Update-Cards
            }
        }

        Invoke-Case 'The taskbar: hidden in a mode that wants it, back after it, and yours is left alone' {
            [void](& $stRealBar)          # asking Windows works
            try {
                Reset-Screens
                $Screens['Monitor'].HideBar = $true
                $script:stBar = $false
                Switch-Taskbar 'Monitor'
                Assert-That ($script:stBar -and (Test-Path -LiteralPath (Get-BarFile))) 'It is not hidden'
                Switch-Taskbar 'Monitor'
                Switch-Taskbar 'VR'
                Assert-That (-not $script:stBar -and -not (Test-Path -LiteralPath (Get-BarFile))) 'It does not come back'
                # You hide it yourself: it stays hidden.
                $script:stBar = $true
                Switch-Taskbar 'Monitor'
                Switch-Taskbar 'VR'
                Assert-That $script:stBar 'Your own choice was undone'
            } finally { $script:stBar = $false; Remove-Item -LiteralPath (Get-BarFile) -Force -ErrorAction SilentlyContinue; Reset-Screens }
        }

        Invoke-Case 'A look at every start: a screen that can do more gets a tip, triples that are not right a problem' {
            $script:stNow = '2560,1440,60'
            function Get-CurrentScreen { return $script:stNow }
            function Get-MainModes { return '2560,1440,60', '2560,1440,240', '1920,1080,360' }
            try {
                Reset-Screens
                $script:Problems = 0
                foreach ($try in @('2560,1440,60', '', 'Monitor', $true), @('2560,1440,239', '', 'Monitor', $false), @('2560,1440,60', '2560,1440,60', 'Monitor', $false), @('2560,1440,60', '', 'VR', $false), @('800,600,60', '', 'Monitor', $false)) {
                    $Screens['Monitor'].Triples = $false
                    $script:stNow = $try[0]
                    $Screens['Monitor'].Screen = $try[1]
                    $script:DoneText = 'x'
                    $script:Ui.LogBox.Clear()
                    Write-StartCheck $try[2]
                    Assert-That ((($script:Ui.LogBox.Text -match 'it can do 240 Hz') -eq $try[3]) -and (($script:DoneText -ne 'x') -eq $try[3]) -and -not $script:Problems) "$($try -join ' ; '): $($script:Ui.LogBox.Text)"
                }
                $script:stRows = @()
                function Get-TriplesCheck { return $script:stRows }
                $Screens['Monitor'].Triples = $true
                $Screens['Monitor'].Screen = '2560,1440,240'
                $script:Triples.Allow = $true
                $script:Ui.LogBox.Clear()
                Write-StartCheck 'Monitor'
                Assert-That ($script:Ui.LogBox.Text -match 'everything is right' -and -not $script:Problems) "All right: $($script:Ui.LogBox.Text)"
                $script:stRows = @((New-CheckRow 'bad' 'A small thing' 'x' '' 'y' -Mild), (New-CheckRow 'info' 'Just so'))
                $script:DoneText = 'x'
                Write-StartCheck 'Monitor'
                Assert-That (-not $script:Problems -and $script:DoneText -match 'tip' -and $script:Ui.LogBox.Text -match 'Tip\. Triples: A small thing') "A tip: $($script:Ui.LogBox.Text)"
                $script:stRows = @(New-CheckRow 'bad' 'A big thing')
                Write-StartCheck 'Monitor'
                Assert-That ($script:Problems -eq 1 -and $script:Ui.LogBox.Text -match 'A big thing') "A problem: $($script:Ui.LogBox.Text)"
            } finally { $script:Problems = 0; $script:Triples = New-Triples; Reset-Screens; $script:Ui.LogBox.Clear() }
        }

        Invoke-Case 'FOV calculator: the right numbers, in inches and cm, and everything fits' {
            # 27 inch, 16:9, 60 cm away: 53 across and 31 high.
            $fov = Get-Fov 27 2560 1440 60
            Assert-That ([math]::Abs($fov.Wide - 52.96) -lt 0.05 -and [math]::Abs($fov.High - 31.30) -lt 0.05 -and [math]::Abs($fov.Mm - 597.7) -lt 0.5) "27 inch: $($fov.Wide) x $($fov.High), $($fov.Mm) mm"
            $fov = Get-Fov 49 5120 1440 70
            Assert-That ([math]::Abs($fov.Wide - 81.1) -lt 0.2 -and [math]::Abs($fov.High - 27.1) -lt 0.2) "49 inch ultrawide: $($fov.Wide) x $($fov.High)"
            function Get-ScreenList { return @(New-FakeRow | Select-Object -First 1) }
            function Get-MonitorFacts($Screen) { return @{ Name = 'x'; Code = ''; Inches = 27.0 } }
            $box = New-FovBox
            $box.Show()
            $box.UpdateLayout()
            Update-Ui
            Assert-That ($box.FindName('SizeBox').Text -eq '27' -and $box.FindName('Lines').Children.Count -eq 1) "Before you fill it in: $($box.FindName('SizeBox').Text)"
            $box.FindName('EyesBox').Text = (23.6).ToString()
            $box.UpdateLayout()
            Update-Ui
            $cut = @(Get-CutText $box.Content)
            Assert-That (-not $cut.Count -and $box.FindName('Lines').Children.Count -eq 5) "Cut off: $($cut -join ' ; ')"
            Assert-That ($box.FindName('Lines').Children[0].Children[1].Text -eq '31' -and $box.FindName('Lines').Children[2].Children[1].Text -eq '53') "LMU $($box.FindName('Lines').Children[0].Children[1].Text), AMS2 $($box.FindName('Lines').Children[2].Children[1].Text)"
            Invoke-Click $box.FindName('CmButton')
            Assert-That ((Read-TypedNumber $box.FindName('EyesBox').Text) -eq 59.9 -and $box.FindName('Lines').Children[0].Children[1].Text -eq '31') "In cm: $($box.FindName('EyesBox').Text)"
            Invoke-Click $box.FindName('InchButton')
            Assert-That ((Read-TypedNumber $box.FindName('EyesBox').Text) -eq 23.6) "And back: $($box.FindName('EyesBox').Text)"
            foreach ($bad in '', 'x', '1', '9999') { $box.FindName('EyesBox').Text = $bad; Assert-That ($box.FindName('Lines').Children.Count -eq 1) "'$bad' gives numbers" }
            Assert-That ($box.ActualHeight -le 640) "It is $($box.ActualHeight) high"
            Invoke-Click $box.FindName('OkButton')
            Assert-That (-not $box.IsVisible) 'The button does not close it'
        }

        Invoke-Case 'Do all three show a picture: no answer puts everything back' {
            $box = New-KeepBox 2
            $box.Show()
            $box.UpdateLayout()
            Update-Ui
            $cut = @(Get-CutText $box.Content)
            Assert-That (-not $cut.Count -and $box.FindName('Left').Text -match 'in 2 seconds') "It says: $($box.FindName('Left').Text) $($cut -join ' ; ')"
            Update-KeepBox $box
            Assert-That ($box.FindName('Left').Text -match 'in 1 second\.') "Then: $($box.FindName('Left').Text)"
            Update-KeepBox $box
            Assert-That (-not $box.IsVisible -and -not $box.Tag.Keep) 'Without an answer it stays'
            $box = New-KeepBox
            $box.Show()
            Invoke-Click $box.FindName('KeepButton')
            Assert-That ($box.Tag.Keep -and -not $box.IsVisible) 'Yes is not taken'
            # From the button: what the screens had comes back.
            function Get-ScreenRate($Screen) { return 60 }
            function Get-ScreenRates($Screen, [int]$Width, [int]$Height) { return 60, 240 }
            $script:stRow = @(New-FakeRow)
            function Get-ScreenList { return @($script:stRow) }
            function Test-RowPlan($Plan, $List) { return $true }
            try {
                $script:Triples = New-Triples
                Reset-Screens
                $script:Configured = $true
                Save-Settings
                Open-Setup
                Open-TriplesPage
                $script:stKeep = $false
                $script:stPlaced = @()
                $script:stLineUp = { param($Ids) @{ Ids = $Ids; Go = $true; Keep = $true } }
                Invoke-Click $script:Ui.TriplesLineUp
                Assert-That ($script:stPlaced.Count -eq 2 -and $script:stPlaced[0][0].Hz -eq 240 -and $script:stPlaced[1][0].Hz -eq 60) "Placed $($script:stPlaced.Count) times"
                Assert-That (-not $script:TriplesLined -and $script:Ui.TriplesNote.Text -match '^Your screens are back' -and $script:Ui.TriplesPage.IsEnabled -and -not $script:Busy) "It says: $($script:Ui.TriplesNote.Text)"
                Assert-That ($script:RowAsNow -and -not $script:TriplesDraft.Line) 'It would try the same again'
                # The check does not bring it back without asking.
                $script:Triples = New-Triples
                $script:Triples.Allow = $true
                $script:Triples.Order = @('test-screen-2', 'test-screen-1', 'test-screen-3')
                Set-LastMode 'Monitor'
                $script:stPlaced = @()
                Repair-TriplesRow
                Assert-That (-not @($script:stPlaced | Where-Object { $_[0].Hz -gt 60 }).Count) 'The check set it without asking'
                $script:Triples = New-Triples
                # Next time it goes by what you set in Windows, and no longer by the highest rate.
                $script:stKeep = $true
                $script:stRow[2].Y = 30
                $script:stPlaced = @()
                Invoke-Click $script:Ui.TriplesLineUp
                Assert-That ($script:stPlaced.Count -eq 1 -and $script:stPlaced[0][0].Hz -eq 60 -and $script:TriplesLined -eq '2560,1440,60' -and $script:TriplesDraft.Line) "The second time: $($script:TriplesLined)"
                Exit-TriplesPage
                Close-Setup
            } finally {
                $script:RowAsNow = $false
                $script:stKeep = $true
                $script:stLineUp = $null
                $script:ScreenChanged = $false
                Remove-Item -LiteralPath $SettingsFile, $StateFile, (Get-TriplesFile) -Force -ErrorAction SilentlyContinue
                Clear-Settings
                Update-Cards
            }
        }

        Invoke-Case 'Lines across the screens: one picture on each, at the same height, and they close together' {
            foreach ($shape in @(2560, 1440), @(3440, 1440), @(1080, 1920)) {
                foreach ($place in 0..2) {
                    $box = New-AlignBox $place $shape[0] $shape[1]
                    $box.Show()
                    $box.UpdateLayout()
                    Assert-That ([math]::Abs($box.FindName('Sheet').Width / 900 - $shape[0] / $shape[1]) -lt 0.01 -and $box.FindName('Word').Text -eq ('LEFT', 'CENTER', 'RIGHT')[$place]) "$($shape -join ' x '), $place"
                    Assert-That ($box.FindName('Ruler').Children.Count -eq 3 * $AlignLines.Count -and $box.FindName('Colors').Children.Count -eq $AlignColors.Count) 'Not every line is there'
                    $box.Close()
                }
            }
            $script:stRow = @(New-FakeRow)
            function Get-ScreenList { return @($script:stRow) }
            $script:TriplesDraft = New-Triples
            Assert-That ((& $stRealAlign) -eq '' -and $script:AlignWindows.Count -eq 3) "It shows on $($script:AlignWindows.Count) screens"
            $all = @($script:AlignWindows)
            $all[2].Close()
            Update-Ui
            Assert-That (-not $script:AlignWindows.Count -and -not @($all | Where-Object { $_.IsVisible }).Count) 'They do not close together'
            $script:stRow = @(New-FakeScreens 1)
            $script:stRow[0].Width = 7680; $script:stRow[0].Height = 1440
            Assert-That ((& $stRealAlign) -eq '' -and $script:AlignWindows.Count -eq 3) 'Not with Surround'
            Close-Alignment
            $script:stRow = @(New-FakeRow $false)
            Assert-That ((& $stRealAlign) -match 'have to be on' -and -not $script:AlignWindows.Count) 'With the side screens off it shows something'
        }

        Invoke-Case 'Ask Claude: the text has what is needed and not your name, and the box copies it' {
            $keepName = $env:USERNAME
            try {
                Reset-Screens
                $script:Configured = $true
                $env:USERNAME = 'Janneke'
                $Screens['Monitor'].Name = 'League night'
                $Screens['Monitor'].Sim = 'LMU'
                $Apps.Clear()
                $script:AppOrder = @('SimHub', 'Discord')
                foreach ($key in $script:AppOrder) { $Apps[$key] = New-AppEntry $key $stDummy; foreach ($id in 'VR', 'Monitor') { $Apps[$key].On[$id] = $true } }
                $script:Ui.LogBox.Clear()
                Write-Log 'Screen: set for Janneke'
                $facts = Get-HelpFacts
                Assert-That ($facts -match "Race Mode $([regex]::Escape($AppVersion))" -and $facts -match 'Mode "League night": monitor.*sim Le Mans Ultimate' -and $facts -match 'set for USER') "The setup: $facts"
                Assert-That ([regex]::Matches($facts, 'opens: SimHub, Discord').Count -eq 2) "Its apps: $facts"
                function Get-TriplesFacts { return "  LMU's settings file: D:\Jan Jansen\UserData\Config_DX11.ini", '  In it now: VideoResW=7680' }
                Assert-That ((Get-HelpFacts) -match 'settings file: \.\.\.\\Config_DX11\.ini' -and (Get-HelpFacts) -notmatch 'Jansen' -and (Get-HelpFacts) -match 'VideoResW=7680') "A folder is in it: $(Get-HelpFacts)"
                $manual = Get-HelpManual
                Assert-That ($manual -match '^RACE MODE' -and $manual.Length -gt 5000 -and $manual -match 'Tab "NVIDIA settings"' -and $manual -match 'Span displays with Surround') 'The manual is not in it'
                $text = Get-HelpPrompt '' $facts $manual
                Assert-That ($text -match 'Begin by asking me' -and $text -notmatch 'Janneke' -and $text -match '(?s)HOW TO HELP ME.*MY QUESTION.*MY SETUP.*THE MANUAL') 'The text is not complete'
                $script:CloseAi = $false
                Assert-That ((Get-HelpPrompt 'My  screens flicker ' $facts $manual) -match '(?s)Begin with what I wrote.*MY QUESTION\s+My  screens flicker\r\n' -and (Get-HelpPrompt '' $facts $manual) -notmatch 'closes the Claude app') 'Your question is not in it'
                $script:CloseAi = $true
                $box = New-AskBox
                $box.Show()
                $box.UpdateLayout()
                Update-Ui
                $box.FindName('Problem').Text = 'It does not span'
                Assert-That ($box.FindName('Preview').Text -match 'It does not span') 'What you type does not come into the text'
                $script:stOpened = @()
                Invoke-Click $box.FindName('CopyButton')
                Assert-That ($script:stCopied -match 'It does not span' -and -not $script:stOpened.Count -and $box.FindName('Told').Text -match '^Copied') 'Just copy does not just copy'
                $box.UpdateLayout()
                $cut = @(Get-CutText $box.Content | Where-Object { $_ -notlike "'I need help*" })
                Assert-That (-not $cut.Count) "Cut off: $(($cut -join ' ; ').Substring(0, [math]::Min(300, ($cut -join ' ; ').Length)))"
                Invoke-Click $box.FindName('OpenButton')
                Assert-That (($script:stOpened -join '') -eq 'https://claude.ai/new') "Opened: $($script:stOpened -join ', ')"
                $script:stNoCopy = $true
                Invoke-Click $box.FindName('OpenButton')
                Assert-That ($script:stOpened.Count -eq 1 -and $box.FindName('Told').Text -match 'did not let') 'It says copied while it is not'
                Assert-That ($box.ActualHeight -le 760) "The box is $($box.ActualHeight) high"
                Invoke-Click $box.FindName('NoButton')
                Assert-That (-not $box.IsVisible) 'The button does not close it'
                $script:stGuided = @()
                Invoke-Click $script:Ui.FovButton
                Invoke-Click $script:Ui.OptionsAsk
                Invoke-Click $script:Ui.TriplesAsk
                Assert-That (($script:stGuided -join ' ') -eq 'Fov Ask Ask') 'The buttons do nothing'
            } finally {
                $env:USERNAME = $keepName
                $script:stNoCopy = $false
                $script:CloseAi = $true
                Clear-Settings
                Reset-Screens
            }
        }

        Invoke-Case "Any other sim: its window goes across three screens, only with your tick, and then it stops" {
            $script:stRow = @(New-FakeRow)
            function Get-ScreenList { return @($script:stRow) }
            $script:stWindow = $null
            function Get-StretchWindow([string]$Id) { if (@(Get-StretchProcess $Id).Count) { return $script:stWindow } }
            $script:stStubborn = $false
            $script:stBusy = $false
            $script:stTaken = 0
            function Remove-LmuFrame($Window, $Place) {
                if ($script:stBusy) { return $false }
                $script:stTaken++
                if (-not $script:stStubborn) { $script:stWindow = New-FakeLmu $Place.X $Place.Y $Place.Width $Place.Height $false }
                return $true
            }
            function New-Game([string]$Name) { return (New-Object PSObject -Property @{ Id = 7; ProcessName = $Name }) }
            function Step-Watch([int]$Times) { foreach ($i in 1..$Times) { if ($script:StretchWatch) { $script:StretchWatch.Next = (Get-Date).AddSeconds(-1); Update-StretchWatch } } }
            function Test-Over { return (-not $script:StretchWatch -or $script:StretchWatch.Idle) }
            function Test-There { return ($script:stWindow.In.X -eq -2560 -and $script:stWindow.In.Width -eq 7680 -and $script:stWindow.In.Height -eq 1440 -and -not $script:stWindow.Framed) }
            try {
                Reset-Screens
                $script:ModeNames = @('VR', 'Monitor', 'm1')
                $Screens['m1'] = New-Mode 'Triples'
                $Screens['m1'].Triples = $true
                $Screens['m1'].Sim = 'ACC'
                $script:Configured = $true
                Set-LastMode 'm1'
                # It needs no numbers, and it is saved and read back.
                $script:Triples = ConvertTo-Triples (ConvertFrom-Json '{ "stretch": true }')
                Assert-That ((Test-StretchOn) -and (Test-TriplesOn) -and -not $script:Triples.Allow -and -not $script:Triples.IrAllow) 'The tick alone is not enough'
                $back = ConvertTo-Triples (ConvertFrom-Json (Format-ShareJson (Format-Triples $script:Triples)))
                Assert-That ($back.Stretch -and -not $back.StretchTold) 'It is not saved'
                Assert-That (-not (ConvertTo-Triples (ConvertFrom-Json '{ "stretch": "yes" }')).Stretch -and -not (New-Triples).Stretch) 'It is on without your tick'
                # Which sims, and every one of them by the name of its own program.
                Assert-That ((@(Get-StretchSims 'm1') -join ' ') -eq 'ACC' -and (@(Get-SimGames 'ACC') -join ' ') -eq 'AC2-Win64-Shipping') "For ACC: $(@(Get-StretchSims 'm1') -join ' '), $(@(Get-SimGames 'ACC') -join ' ')"
                foreach ($sim in $Sims.Keys) { Assert-That (@(Get-SimGames $sim).Count -gt 0) "$sim has no program to look for" }
                foreach ($sim in 'LMU', 'iRacing') { $Screens['m1'].Sim = $sim; Assert-That (-not (Test-StretchMode 'm1')) "It stretches in a mode for $sim" }
                $Screens['m1'].Sim = ''
                Assert-That ((Test-StretchMode 'm1') -and @(Get-StretchSims 'm1').Count -eq $Sims.Count - 2) 'Leave as it is does not take any sim'
                $Screens['m1'].Sim = 'ACC'
                Assert-That (-not (Test-StretchMode 'Monitor') -and -not (Test-StretchMode 'VR')) 'It is for a mode without triples'
                $script:Triples.Surround = $true
                Assert-That (-not (Test-StretchOn) -and -not (Test-TriplesOn) -and -not (Test-StretchMode 'm1')) 'With Surround there is nothing to stretch'
                $script:Triples.Surround = $false

                # Started by Race Mode. First a small window while it loads, then one screen, and then it goes across.
                $script:SimAsked = @{ Id = 'ACC'; At = (Get-Date) }
                $script:Ui.LogBox.Clear()
                Start-StretchWatch 'm1'
                Assert-That ($script:StretchWatch -and -not $script:StretchWatch.Idle -and $script:Ui.LogBox.Text -match 'Assetto Corsa Competizione: its window goes across your three screens as soon as it is open') "It says: $($script:Ui.LogBox.Text)"
                Step-Watch 3
                $script:StretchWatch.Until = (Get-Date).AddSeconds(5)
                $script:stSimOpen = @(New-Game 'AC2-Win64-Shipping')
                $script:stWindow = New-FakeLmu 900 400 700 300 $false
                Step-Watch 12
                Assert-That (-not $script:stTaken -and $script:StretchWatch.Until -gt (Get-Date).AddSeconds(250)) 'The window while it loads was changed, or the time does not start when it opens'
                $script:stWindow = New-FakeLmu 0 0 2560 1440 $false
                Step-Watch 4
                Assert-That (-not $script:stTaken) 'It is too quick'
                Step-Watch 4
                Assert-That ($script:stTaken -eq 1 -and (Test-There)) "Taken $($script:stTaken) time(s), at $($script:stWindow.In.X), $($script:stWindow.In.Width) wide"
                # The sim sets its window up again while it loads.
                Step-Watch 5
                $script:stWindow = New-FakeLmu 300 200 1920 1080
                Step-Watch 5
                Assert-That ($script:stTaken -eq 2 -and (Test-There)) 'It did not go across again'
                $script:Ui.LogBox.Clear()
                Step-Watch 20
                Assert-That ((Test-Over) -and $script:Ui.LogBox.Text -match 'Competizione: its window fills your three screens\. Do the side screens look stretched') "It does not stop: $($script:Ui.LogBox.Text)"
                # Other video settings put it back on one screen: across again, but not without end.
                $script:stTaken = 0
                $script:Ui.LogBox.Clear()
                Step-Watch 5
                Assert-That ($script:StretchWatch.Rest -and -not $script:stTaken) 'It looks for work when all is right'
                foreach ($i in 1..8) { $script:stWindow = New-FakeLmu 0 0 2560 1440; Step-Watch 40 }
                Assert-That ($script:stTaken -eq 5 -and $script:StretchWatch.Laps -eq 5) "Put across again $($script:stTaken) time(s)"
                # Minimized, or gone for a moment: nothing to do and no crash.
                $script:stWindow = $null
                Step-Watch 3
                # Closed and started again while Race Mode is open, with the screens in another place.
                $script:stSimOpen = @()
                Step-Watch 2
                Assert-That ($script:StretchWatch.Idle -and -not $script:StretchWatch.Rest -and -not $script:StretchWatch.Laps) 'It does not wait for the next time'
                $script:stTaken = 0
                $script:stSimOpen = @(New-Game 'AC2-Win64-Shipping')
                $script:stWindow = New-FakeLmu 0 0 2560 1440
                Step-Watch 30
                Assert-That ($script:stTaken -eq 1 -and (Test-There) -and (Test-Over)) "The second time: $($script:stTaken)"
                # Across already, such as a sim that does it by itself: left alone.
                $script:stTaken = 0
                $script:Ui.LogBox.Clear()
                Start-StretchWatch 'm1'
                Step-Watch 20
                Assert-That (-not $script:stTaken -and (Test-Over) -and $script:Ui.LogBox.Text -match 'so nothing was changed') "Right already: $($script:Ui.LogBox.Text)"
                # Full screen: never touched, and it says what to do.
                $script:stFull = $true
                $script:stWindow = New-FakeLmu 0 0 2560 1440 $false
                Start-StretchWatch 'm1'
                Step-Watch 30
                Assert-That (-not $script:stTaken -and -not (Test-Over)) 'A full screen sim was changed'
                $script:StretchWatch.Until = (Get-Date).AddSeconds(-1)
                $script:Ui.LogBox.Clear()
                Step-Watch 1
                Assert-That ((Test-Over) -and $script:Ui.LogBox.Text -match 'runs full screen\. Set it to Borderless or Windowed') "Full screen: $($script:Ui.LogBox.Text)"
                $script:stFull = $false
                # It does not answer.
                $script:stBusy = $true
                Start-StretchWatch 'm1'
                Step-Watch 30
                Assert-That (-not (Test-Over)) 'It gives up while the sim is loading'
                $script:StretchWatch.Until = (Get-Date).AddSeconds(-1)
                $script:Ui.LogBox.Clear()
                Step-Watch 1
                Assert-That ((Test-Over) -and $script:Ui.LogBox.Text -match 'run as administrator') "No answer: $($script:Ui.LogBox.Text)"
                $script:stBusy = $false
                # It puts its window back every time: five tries, and not again after that.
                $script:stStubborn = $true
                $script:stTaken = 0
                $script:Ui.LogBox.Clear()
                Start-StretchWatch 'm1'
                Step-Watch 90
                Assert-That ($script:stTaken -eq 5 -and (Test-Over) -and $script:Ui.LogBox.Text -match 'puts it back every time') "It tried $($script:stTaken) times: $($script:Ui.LogBox.Text)"
                $script:stStubborn = $false
                # Another mode, your tick gone, or Close All Apps: it is over.
                foreach ($how in 'mode', 'untick', 'close all') {
                    $script:stTaken = 0
                    $script:stWindow = New-FakeLmu 0 0 2560 1440
                    Start-StretchWatch 'm1'
                    if ($how -eq 'mode') { Set-LastMode 'Monitor' } elseif ($how -eq 'untick') { $script:Triples.Stretch = $false } else { Step-Watch 40; $script:stTaken = 0; Set-LastMode '' }
                    Step-Watch 10
                    Assert-That ($null -eq $script:StretchWatch -and -not $script:stTaken) "It goes on after: $how"
                    $script:Triples.Stretch = $true
                    Set-LastMode 'm1'
                }
                # You start the sim yourself.
                $script:stSimOpen = @()
                $script:SimAsked = @{ Id = ''; At = [datetime]::MinValue }
                $Screens['m1'].Sim = ''
                $script:Ui.LogBox.Clear()
                Start-StretchWatch 'm1'
                Assert-That ($script:StretchWatch.Idle -and $script:Ui.LogBox.Text -match 'Your sim: .*press Triples once more when the sim is open') "It says: $($script:Ui.LogBox.Text)"
                Assert-That ((Get-StretchName 'm1') -eq 'Your sim') 'It names a sim that is not open'
                $clock = [System.Diagnostics.Stopwatch]::StartNew()
                Complete-StretchWatch
                Assert-That ($null -eq $script:StretchWatch -and $clock.Elapsed.TotalSeconds -lt 5) 'It waits out of sight for a sim'
                Resume-StretchWatch
                if (-not (Test-FreshStart)) {
                    $script:stTaken = 0
                    $script:stSimOpen = @(New-Game 'AMS2AVX')
                    $script:stWindow = New-FakeLmu 0 0 2560 1440
                    Step-Watch 30
                    Assert-That ($script:stTaken -eq 1 -and (Test-There) -and (Get-StretchName 'm1') -eq 'Automobilista 2') "Race Mode opened again: $($script:stTaken), $(Get-StretchName 'm1')"
                }
                # The mode pressed again while the sim is open: only its window, although a game is running.
                $script:stSimOpen = @(New-Game 'AMS2AVX')
                function Get-RunningGame { return @{ ProcessName = 'AMS2AVX' } }
                $script:stWindow = New-FakeLmu 0 0 2560 1440
                $script:Problems = 0
                $script:Ui.LogBox.Clear()
                Invoke-RigMode 'm1'
                Assert-That ($script:StretchWatch -and -not $script:Problems -and $script:DoneText -eq "Checking your sim's window" -and $script:Ui.LogBox.Text -match 'Automobilista 2 is open' -and $script:Ui.LogBox.Text -notmatch 'READY|A game is running') "Pressed again: $($script:Ui.LogBox.Text)"
                # From another mode nothing is changed under it.
                Set-LastMode 'Monitor'
                $script:Problems = 0
                Invoke-RigMode 'm1'
                Assert-That ($script:Problems -eq 1 -and (Get-LastMode) -eq 'Monitor') 'A mode started over a game'
                Set-LastMode 'm1'

                # Check my triples.
                function Get-ScreenRate($Screen) { return 240 }
                function Get-Rows { return (@(Get-TriplesCheck | Where-Object { $_.Text -match 'Automobilista|another sim' } | ForEach-Object { "$($_.Mark) $($_.Text) [$($_.Fix)]" }) -join ' | ') }
                Assert-That ((Get-Rows) -eq 'bad The window of Automobilista 2 does not fill your three screens [Stretch]') "On one screen: $(Get-Rows)"
                $script:stFull = $true
                Assert-That ((Get-Rows) -eq 'bad Automobilista 2 runs full screen []') "Full screen: $(Get-Rows)"
                $script:stFull = $false
                & {
                    function Wait-Seconds($Seconds) { }
                    $script:FixWhy = ''
                    Repair-StretchWindow
                }
                Assert-That ((Test-There) -and -not $script:FixWhy -and (Get-Rows) -eq 'ok The window of Automobilista 2 fills your three screens []') "After Fix it: $(Get-Rows) $($script:FixWhy)"
                Assert-That ((@(Get-TriplesFacts) -join "`n") -match 'other sims stretched(?s:.*)Automobilista 2: its window is 7680 x 1440') 'Check apps does not say it'
                $script:stWindow = $null
                Assert-That ((Get-Rows) -match '^info .*does not show yet') "No window: $(Get-Rows)"
                $script:stSimOpen = @()
                $Screens['m1'].Sim = 'ACC'
                Assert-That (@(Get-TriplesCheck | Where-Object { $_.Text -eq 'Assetto Corsa Competizione is closed' }).Count -eq 1) 'It does not say the sim is closed'
                $Screens['m1'].Sim = 'LMU'
                Assert-That ((Get-Rows) -eq 'bad No triples mode is for another sim []') "A mode for LMU: $(Get-Rows)"
                Assert-That ((Get-ModeDetail 'm1') -match 'Triples$') "On the main screen: $(Get-ModeDetail 'm1')"
            } finally {
                $script:Problems = 0
                $script:FixWhy = ''
                $script:StretchWatch = $null
                $script:StretchTimer.Stop()
                Stop-ReturnWatch
                $script:stSimOpen = @()
                $script:stFull = $false
                $script:SimAsked = @{ Id = ''; At = [datetime]::MinValue }
                $script:Triples = New-Triples
                Remove-Item -LiteralPath $StateFile -Force -ErrorAction SilentlyContinue
                Reset-Screens
            }
        }

        Invoke-Case 'Any other sim, on the triples screen and in the wizard: no numbers asked, saved, and gone with Surround' {
            $script:stRow = @(New-FakeRow)
            function Get-ScreenList { return @($script:stRow) }
            function Get-ScreenRate($Screen) { return 240 }
            function Get-ScreenRates($Screen, [int]$Width, [int]$Height) { return 60, 120, 240 }
            $script:stHelped = 0
            function Show-TriplesHelp { $script:stHelped++ }
            try {
                Reset-Screens
                $script:Triples = New-Triples
                $script:Configured = $true
                $Screens['Monitor'].Sim = 'AMS2'
                Open-Setup
                Select-NoScreenChange
                Open-TriplesPage
                Assert-That (-not $script:Ui.TriplesStretch.IsChecked -and $script:Ui.TriplesStretch.Visibility -eq 'Visible') 'It is ticked by itself, or does not show'
                Invoke-Click $script:Ui.TriplesJoined
                Assert-That ($script:Ui.TriplesStretch.Visibility -eq 'Collapsed') 'It shows with Surround'
                Invoke-Click $script:Ui.TriplesApart
                Assert-That ((@(Get-WizardSteps) -join ' ') -eq 'Sim Screens Monitor Eyes Angle After Done') "Nothing ticked: $(@(Get-WizardSteps) -join ' ')"
                # With long paths and four modes the buttons at the bottom still show whole, in every style.
                foreach ($id in 'x1', 'x2', 'x3') { New-TriplesTick $id 'One more mode' $false }
                foreach ($name in 'TriplesPath', 'TriplesIrPath') { $script:Ui[$name].Text = 'C:\Users\somebody\AppData\Local\Temp\RaceMode\SteamLibrary\steamapps\common\Le Mans Ultimate\UserData\Config_DX11.ini' }
                $script:Window.UpdateLayout()
                Update-Ui
                $strip, $foot = $script:Ui.TriplesStrip, $script:Ui.TriplesDoneButton
                $end = $strip.TranslatePoint((New-Object System.Windows.Point(0, $strip.ActualHeight)), $script:Ui.TriplesPage).Y
                $top = $foot.TranslatePoint((New-Object System.Windows.Point(0, 0)), $script:Ui.TriplesPage).Y
                Assert-That ($strip.ActualHeight -gt 30 -and $end -le $top) "The buttons at the bottom end at $end, and Done starts at $top"
                foreach ($id in 'x1', 'x2', 'x3') { $script:Ui.TriplesModes.Children.RemoveAt($script:Ui.TriplesModes.Children.Count - 1) }
                foreach ($name in $TriplesBoxes.Values) { $script:Ui[$name].Text = '' }
                # Through the wizard.
                $box = New-WizardBox
                $box.Show()
                $box.UpdateLayout()
                $box.FindName('OtherTick').IsChecked = $true
                Invoke-Click $box.FindName('OtherTick')
                Assert-That ($script:Ui.TriplesStretch.IsChecked -and $box.FindName('StepText').Text -eq 'Step 1 of 4' -and (@(Get-WizardSteps) -join ' ') -eq 'Sim Screens After Done') "Only other sims: $($box.FindName('StepText').Text), $(@(Get-WizardSteps) -join ' ')"
                foreach ($step in 'Sim', 'Screens', 'After', 'Done') {
                    $box.UpdateLayout()
                    Update-Ui
                    $cut = @(Get-CutText $box.Content)
                    Assert-That ($box.Tag.Step -eq $step -and -not $cut.Count) "At $($box.Tag.Step) and not ${step}: $($box.FindName('Say').Text) $($cut -join ' ; ')"
                    if ($step -ne 'Done') { Invoke-Click $box.FindName('NextButton') }
                }
                $said = @(Get-WizardLines $box.Tag) -join ' | '
                Assert-That ($said -match 'Sim: any other sim, with its window stretched' -and $said -notmatch 'Yours:' -and $said -match 'new mode called Triples') "It comes down to: $said"
                # LMU as well: then it does need the numbers.
                $box.FindName('BackButton').Focus() | Out-Null
                Show-WizardStep $box 'Sim'
                $box.FindName('LmuTick').IsChecked = $true
                Invoke-Click $box.FindName('LmuTick')
                Assert-That ($box.FindName('StepText').Text -eq 'Step 1 of 7') "With LMU: $($box.FindName('StepText').Text)"
                $box.FindName('LmuTick').IsChecked = $false
                Invoke-Click $box.FindName('LmuTick')
                $box.Close()
                Assert-That ((@(Get-TriplesSims) -join ' ') -eq 'Other') "The steps are for: $(@(Get-TriplesSims) -join ' ')"
                Assert-That (Test-TriplesUnsaved) 'It does not see that this is not saved'
                # Saved, with a mode for the sim you have on the monitor, and no numbers.
                Invoke-Click $script:Ui.TriplesDoneButton
                Assert-That ($script:Ui.TriplesPage.Visibility -ne 'Visible') "Done: $($script:Ui.TriplesNote.Text)"
                Select-NoScreenChange
                Invoke-Click $script:Ui.SaveButton
                $made = @($ModeNames | Where-Object { $Screens[$_].Triples })
                Assert-That ($script:Triples.Stretch -and $script:Triples.StretchTold -and -not $script:Triples.Allow -and $script:stHelped -eq 1) "Saved: $(Format-ShareJson (Format-Triples $script:Triples)), steps shown $($script:stHelped)"
                Assert-That ($made.Count -eq 1 -and $Screens[$made[0]].Sim -eq 'AMS2' -and (Test-StretchMode $made[0])) "Made: $($made.Count), for '$(if ($made.Count) { $Screens[$made[0]].Sim })'"
                Import-Triples
                Assert-That ($script:Triples.Stretch) 'It is gone after starting again'
                # Shown again, and the tick off: no mode has triples any more.
                Open-Setup
                Select-NoScreenChange
                Open-TriplesPage
                Assert-That ($script:Ui.TriplesStretch.IsChecked -and -not (Test-TriplesUnsaved)) 'It does not show what was saved'
                $script:Ui.TriplesStretch.IsChecked = $false
                Invoke-Click $script:Ui.TriplesDoneButton
                Select-NoScreenChange
                Invoke-Click $script:Ui.SaveButton
                Assert-That (-not $script:Triples.Stretch -and -not @($ModeNames | Where-Object { $Screens[$_].Triples }).Count) 'It stays on'
                # The steps, alone and next to the two others.
                foreach ($which in @('Other'), @('LMU', 'Other'), @('LMU', 'iRacing', 'Other')) {
                    $box = New-TriplesHelpBox $which
                    $box.Show()
                    $box.UpdateLayout()
                    Update-Ui
                    $cut = @(Get-CutText $box.Content)
                    Assert-That (-not $cut.Count -and $box.ActualWidth -le 1060 -and $box.FindName('PartOther').Visibility -eq 'Visible') "$($which -join ', '): $($box.ActualWidth) wide, cut off: $($cut -join ' ; ')"
                    $box.Close()
                }
            } finally {
                $script:Triples = New-Triples
                Remove-Item -LiteralPath $SettingsFile, $StateFile, (Get-TriplesFile) -Force -ErrorAction SilentlyContinue
                Clear-Settings
                Reset-Screens
                Update-Cards
            }
        }

        Invoke-Case "LMU's window: across three screens, without its border only with your tick, and then it stops" {
            $script:stRow = @(New-FakeRow)
            function Get-ScreenList { return @($script:stRow) }
            $script:stWindow = $null
            function Get-LmuWindow { return $script:stWindow }
            $script:stStubborn = $false
            $script:stBusy = $false
            $script:stTaken = 0
            function Remove-LmuFrame($Window, $Place) {
                if ($script:stBusy) { return $false }
                $script:stTaken++
                if (-not $script:stStubborn) { $script:stWindow = New-FakeLmu $Place.X $Place.Y $Place.Width $Place.Height $false }
                return $true
            }
            function Test-Over { return (-not $script:BorderWatch -or $script:BorderWatch.Idle) }
            $script:stPut = 0
            function Move-LmuWindow($Window, $Place) {
                if ($script:stBusy) { return $false }
                $script:stPut++
                if (-not $script:stStubborn) { $script:stWindow = New-FakeLmu $Place.X $Place.Y $Place.Width $Place.Height }
                return $true
            }
            function Step-Watch([int]$Times) { foreach ($i in 1..$Times) { if ($script:BorderWatch) { $script:BorderWatch.Next = (Get-Date).AddSeconds(-1); Update-BorderWatch } } }
            try {
                Reset-Screens
                $script:ModeNames = @('VR', 'Monitor', 'm1')
                $Screens['m1'] = New-Mode 'Triples'
                $Screens['m1'].Triples = $true
                $script:Configured = $true
                Set-LastMode 'm1'
                $script:Triples = ConvertTo-Triples (ConvertFrom-Json '{ "allow": true, "size": 27, "distance": 60, "angle": 55, "gap": 1 }')
                $script:stLmuOpen = @(New-Object PSObject -Property @{ Id = 1 })
                # Without the tick: only put in its place. On center and right, on left and center, and where Windows likes it.
                foreach ($x in 0, -5120, 234) {
                    $script:stPut = 0
                    $script:stWindow = New-FakeLmu $x 0 7680 1440
                    $script:Ui.LogBox.Clear()
                    Start-BorderWatch 'm1'
                    Step-Watch 25
                    Assert-That ($script:stPut -eq 1 -and -not $script:stTaken -and $script:stWindow.In.X -eq -2560 -and $script:stWindow.In.Y -eq 0 -and $script:stWindow.Framed) "From ${x}: put $($script:stPut), border $($script:stTaken), at $($script:stWindow.In.X)"
                    Assert-That ((Test-Over) -and $script:Ui.LogBox.Text -match 'fills your three screens' -and $script:Ui.LogBox.Text -notmatch 'nothing was changed|without a border') "It says: $($script:Ui.LogBox.Text)"
                }
                # Right already: left alone.
                $script:stPut = 0
                Start-BorderWatch 'm1'
                Step-Watch 20
                Assert-That (-not $script:stPut -and (Test-Over) -and $script:Ui.LogBox.Text -match 'nothing was changed') 'A window that was right was changed'
                # LMU was open already, on one screen: it says what to do, and soon.
                $script:stWindow = New-FakeLmu 0 0 2560 1440 $false
                $script:Ui.LogBox.Clear()
                Start-BorderWatch 'm1'
                Step-Watch 22
                Assert-That (-not $script:stPut -and (Test-Over) -and $script:Ui.LogBox.Text -match 'Close LMU, then press Triples and start LMU again') "On one screen: $($script:Ui.LogBox.Text)"
                # The same, but LMU was only just started: it can still be loading.
                $script:stLmuAge = 30
                Start-BorderWatch 'm1'
                Step-Watch 60
                Assert-That (-not (Test-Over)) 'It gives up on LMU that is still loading'
                $script:BorderWatch.Until = (Get-Date).AddSeconds(-1)
                $script:Ui.LogBox.Clear()
                Step-Watch 1
                Assert-That ((Test-Over) -and $script:Ui.LogBox.Text -match 'not across your three screens') "Never across: $($script:Ui.LogBox.Text)"
                # It was only slow: its window still becomes wide, and then goes in its place.
                $script:stPut = 0
                Step-Watch 5
                Assert-That ($script:BorderWatch.Again -and -not $script:stPut) 'It does not keep an eye on slow LMU'
                $script:stWindow = New-FakeLmu 0 0 7680 1440
                Step-Watch 25
                Assert-That ((Test-Over) -and $script:stPut -eq 1 -and $script:stWindow.In.X -eq -2560) "Slow LMU was put $($script:stPut) time(s)"
                # Steam updates LMU first: the time counts from when LMU opened.
                $script:stLmuOpen = @()
                $script:stWindow = $null
                $script:SimAsked = @{ Id = 'LMU'; At = (Get-Date) }
                Start-BorderWatch 'm1'
                $script:BorderWatch.Until = (Get-Date).AddSeconds(5)
                $script:stLmuOpen = @(New-Object PSObject -Property @{ Id = 1 })
                $script:stWindow = New-FakeLmu 100 100 800 450 $false
                Step-Watch 1
                Assert-That ($script:BorderWatch.Until -gt (Get-Date).AddSeconds(250)) 'The time does not start when LMU opens'
                $script:stWindow = New-FakeLmu 0 0 7680 1440
                Step-Watch 25
                Assert-That (Test-Over) 'It is not done'
                $script:SimAsked = @{ Id = ''; At = [datetime]::MinValue }
                $script:stLmuAge = 1000
                # Race Mode opened again in this mode: it waits for LMU without a word, unless the PC has just started.
                & {
                    function Test-FreshStart { return $script:stFresh }
                    $script:stLmuOpen = @()
                    foreach ($script:stFresh in $true, $false) {
                        Stop-BorderWatch
                        $script:Ui.LogBox.Clear()
                        Resume-BorderWatch
                        Assert-That ([bool]$script:BorderWatch -ne $script:stFresh -and -not $script:Ui.LogBox.Text) "Opened again, fresh $($script:stFresh): $($script:Ui.LogBox.Text)"
                    }
                    $script:stPut = 0
                    $script:stLmuOpen = @(New-Object PSObject -Property @{ Id = 1 })
                    $script:stWindow = New-FakeLmu 0 0 7680 1440
                    Step-Watch 25
                    Assert-That ((Test-Over) -and $script:stPut -eq 1 -and $script:stWindow.In.X -eq -2560) "Opened again: put $($script:stPut) time(s)"
                    Set-LastMode 'Monitor'
                    Stop-BorderWatch
                    Resume-BorderWatch
                    Assert-That ($null -eq $script:BorderWatch) 'It waits for LMU in a mode without triples'
                    Set-LastMode 'm1'
                }
                Start-BorderWatch 'm1'
                Step-Watch 25
                # Once done, it waits for the next time you start LMU. The screens and the tick can be different by then.
                $script:stPut = 0
                Step-Watch 3
                Assert-That ($script:BorderWatch.Idle -and $script:BorderWatch.Rest) 'It looks again at LMU that is done'
                $script:stLmuOpen = @()
                $script:stWindow = $null
                Step-Watch 2
                Assert-That ($script:BorderWatch.Idle -and -not $script:BorderWatch.Rest) 'It does not wait for the next time'
                foreach ($screen in $script:stRow) { $screen.X += 2560 }
                $script:Triples.Border = $true
                $script:stLmuOpen = @(New-Object PSObject -Property @{ Id = 2 })
                $script:stWindow = New-FakeLmu 500 0 7680 1440
                Step-Watch 25
                Assert-That ((Test-Over) -and $script:stTaken -eq 1 -and -not $script:stPut -and $script:stWindow.In.X -eq 0) "The second time: border $($script:stTaken), put $($script:stPut), at $($script:stWindow.In.X)"
                $script:stRow = @(New-FakeRow)
                $script:Triples.Border = $false
                $script:stTaken = 0
                # Setup without LMU, or Close All Apps, meanwhile: it is over.
                foreach ($how in 'untick', 'close all') {
                    Start-BorderWatch 'm1'
                    Step-Watch 25
                    Assert-That ($script:BorderWatch.Idle) 'It is not waiting'
                    if ($how -eq 'untick') { $script:Triples.Allow = $false } else { Set-LastMode '' }
                    Step-Watch 1
                    Assert-That ($null -eq $script:BorderWatch) "It goes on after: $how"
                    $script:Triples.Allow = $true
                    Set-LastMode 'm1'
                }
                $script:stWindow = $null
                $script:Triples.Allow = $false; Start-BorderWatch 'm1'; $script:Triples.Allow = $true
                Assert-That ($null -eq $script:BorderWatch) 'It starts without LMU ticked'
                $script:Triples.Border = $true
                Start-BorderWatch 'Monitor'
                Assert-That ($null -eq $script:BorderWatch) 'It starts in another mode'
                $script:Triples.Surround = $true; Start-BorderWatch 'm1'; $script:Triples.Surround = $false
                Assert-That ($null -eq $script:BorderWatch) 'It starts with Surround'
                # LMU is not open and Race Mode did not start it: it says what to do, and looks while this window is open.
                $script:stLmuOpen = @()
                $script:SimAsked = @{ Id = ''; At = [datetime]::MinValue }
                $script:Ui.LogBox.Clear()
                Start-BorderWatch 'm1'
                Assert-That ($script:BorderWatch.Idle -and $script:Ui.LogBox.Text -match 'press Triples once more') "It says: $($script:Ui.LogBox.Text)"
                Step-Watch 5
                Assert-That ($script:BorderWatch.Idle) 'It does not wait for you'
                $script:stLmuOpen = @(New-Object PSObject -Property @{ Id = 1 })
                $script:stWindow = New-FakeLmu 0 0 7680 1440
                Step-Watch 25
                Assert-That ((Test-Over) -and $script:stTaken -eq 1 -and $script:stWindow.In.X -eq -2560) 'LMU you started yourself was not put in its place'
                $script:stTaken = 0
                $script:stWindow = $null
                $script:stLmuOpen = @()
                Start-BorderWatch 'm1'
                $script:BorderWatch.Until = (Get-Date).AddSeconds(-1)
                Step-Watch 1
                Assert-That ($script:BorderWatch.Idle -and $script:Ui.LogBox.Text -notmatch 'in time') 'It says something is wrong when you never started LMU'
                # Closing Race Mode does not leave it waiting out of sight.
                Start-BorderWatch 'm1'
                $clock = [System.Diagnostics.Stopwatch]::StartNew()
                Complete-BorderWatch
                Assert-That ($null -eq $script:BorderWatch -and $clock.Elapsed.TotalSeconds -lt 5) 'It waits out of sight for LMU'
                # A mode for another sim does not wait for LMU.
                $Screens['m1'].Sim = 'iRacing'
                Start-BorderWatch 'm1'
                Assert-That ($null -eq $script:BorderWatch) 'It waits for LMU in a mode for iRacing'
                $Screens['m1'].Sim = ''
                # Started by Race Mode: the small window while it loads is left alone, then the border goes.
                $script:SimAsked = @{ Id = 'LMU'; At = (Get-Date) }
                Start-BorderWatch 'm1'
                Assert-That ($null -ne $script:BorderWatch -and $script:BorderWatch.Width -eq 7680 -and $script:BorderWatch.X -eq -2560) 'It does not wait for LMU'
                Step-Watch 3
                $script:stLmuOpen = @(New-Object PSObject -Property @{ Id = 1 })
                $script:stWindow = New-FakeLmu 100 100 800 450 $false
                Step-Watch 5
                $script:stWindow = New-FakeLmu 0 0 2560 1440
                Step-Watch 5
                Assert-That (-not $script:stTaken) 'It changed a window that is not across three screens'
                $script:stWindow = New-FakeLmu -2560 0 7680 1440
                Step-Watch 4
                Assert-That ($script:stTaken -eq 1 -and -not $script:stWindow.Framed -and $script:stWindow.X -eq -2560) "Taken off $($script:stTaken) time(s)"
                # LMU sets it up again while it loads.
                Step-Watch 3
                $script:stWindow = New-FakeLmu -2560 0 7680 1440
                Step-Watch 4
                Assert-That ($script:stTaken -eq 2) 'It did not come off again'
                $script:Ui.LogBox.Clear()
                Step-Watch 20
                Assert-That ((Test-Over) -and $script:Ui.LogBox.Text -match 'without a border') "It does not stop: $($script:Ui.LogBox.Text)"
                # Without a border from the start: nothing is changed.
                $script:stTaken = 0
                $script:Ui.LogBox.Clear()
                Start-BorderWatch 'm1'
                Step-Watch 20
                Assert-That (-not $script:stTaken -and (Test-Over) -and $script:Ui.LogBox.Text -match 'without a border, so nothing was changed') 'A window without a border was changed'
                # Too busy loading to answer: that does not count, and it goes on.
                $script:stBusy = $true
                $script:stWindow = New-FakeLmu -2560 0 7680 1440
                Start-BorderWatch 'm1'
                Step-Watch 40
                Assert-That (-not (Test-Over)) 'It gives up while LMU is loading'
                $script:stBusy = $false
                Step-Watch 4
                Assert-That ($script:stTaken -eq 1 -and -not $script:stWindow.Framed) 'It did not come off after loading'
                $script:stTaken = 0
                # LMU keeps putting it back: it gives up.
                $script:stStubborn = $true
                $script:stWindow = New-FakeLmu -2560 0 7680 1440
                Start-BorderWatch 'm1'
                Step-Watch 60
                Assert-That ($script:stTaken -eq 5 -and (Test-Over)) "It tried $($script:stTaken) times"
                # Another mode, or LMU closed: it stops.
                Start-BorderWatch 'm1'
                Set-LastMode 'Monitor'
                Step-Watch 1
                Assert-That ($null -eq $script:BorderWatch) 'It goes on in another mode'
                Set-LastMode 'm1'
                Start-BorderWatch 'm1'
                Step-Watch 1
                $script:stLmuOpen = @()
                $script:stWindow = $null
                Step-Watch 1
                Assert-That (Test-Over) 'It goes on after LMU was closed'
                $script:SimAsked = @{ Id = 'LMU'; At = (Get-Date) }
                Start-BorderWatch 'm1'
                $script:BorderWatch.Until = (Get-Date).AddSeconds(-1)
                Step-Watch 1
                Assert-That ((Test-Over) -and $script:Ui.LogBox.Text -match 'in time') 'It waits forever'
                # The mode pressed again while LMU is open: only the border, although a game is running.
                $script:stStubborn = $false
                $script:stLmuOpen = @(New-Object PSObject -Property @{ Id = 1 })
                $script:stWindow = New-FakeLmu -2560 0 7680 1440
                $script:Problems = 0
                $script:Ui.LogBox.Clear()
                Invoke-RigMode 'm1'
                Assert-That ($null -ne $script:BorderWatch -and -not $script:Problems -and $script:Ui.LogBox.Text -notmatch 'READY|A game is running') "Pressed again: $($script:Ui.LogBox.Text)"
                Assert-That ($script:DoneText -eq "Checking LMU's window") "Done: $($script:DoneText)"
                # LMU was open before its file was set for three screens: say so, and touch nothing.
                $lmu = Join-Path $stTemp 'open lmu'
                $file = [System.IO.Path]::Combine($lmu, 'UserData', 'Config_DX11.ini')
                [void][System.IO.Directory]::CreateDirectory((Split-Path -Parent $file))
                [System.IO.File]::WriteAllText($file, $stIni)
                $script:LmuFolderOverride = $lmu
                $script:BorderWatch = $null
                foreach ($sim in '', 'LMU') {
                    $Screens['m1'].Sim = $sim
                    $Screens['m1'].SimStart = [bool]$sim
                    $script:Problems = 0
                    $script:Ui.LogBox.Clear()
                    Invoke-RigMode 'm1'
                    $want = $(if ($sim) { 'press Triples: it starts LMU again\.' } else { 'press Triples and start LMU again\.' })
                    Assert-That ($null -eq $script:BorderWatch -and $script:Problems -eq 1 -and $script:Ui.LogBox.Text -match $want -and [System.IO.File]::ReadAllText($file) -ceq $stIni) "Opened before: $($script:Ui.LogBox.Text)"
                }
                # Its file is right: then only its window counts.
                $Screens['m1'].Sim = ''; $Screens['m1'].SimStart = $false
                Enter-LmuTriples
                foreach ($wide in $true, $false) {
                    $script:stWindow = $(if ($wide) { New-FakeLmu 0 0 7680 1440 } else { New-FakeLmu 0 0 2560 1440 $false })
                    $script:Problems = 0
                    $script:Ui.LogBox.Clear()
                    Invoke-RigMode 'm1'
                    if ($wide) { Assert-That (-not (Test-Over) -and -not $script:Problems) "With a file that is right: $($script:Ui.LogBox.Text)" }
                    else { Assert-That ($script:Problems -eq 1 -and $script:Ui.LogBox.Text -match 'not across your three screens') "On one screen: $($script:Ui.LogBox.Text)" }
                }
                # The same from another mode.
                function Get-RunningGame { return @{ ProcessName = 'Le Mans Ultimate' } }
                Set-LastMode 'Monitor'
                $script:Problems = 0
                $script:Ui.LogBox.Clear()
                Invoke-RigMode 'm1'
                Assert-That ($script:Problems -eq 1 -and $script:Ui.LogBox.Text -match 'LMU is open\..*Close LMU, then press Triples' -and (Get-LastMode) -eq 'Monitor') "From another mode: $($script:Ui.LogBox.Text)"
                $script:Problems = 0
                $script:Ui.LogBox.Clear()
                Invoke-RigMode 'VR'
                Assert-That ($script:Problems -eq 1 -and $script:Ui.LogBox.Text -match 'A game is running') "To a mode without triples: $($script:Ui.LogBox.Text)"
                # In an iRacing session.
                function Get-RunningGame { return @{ ProcessName = 'iRacingSim64DX11' } }
                $script:stLmuOpen = @()
                foreach ($ir in $true, $false) {
                    $script:Triples.IrAllow = $ir
                    $script:Problems = 0
                    $script:Ui.LogBox.Clear()
                    Invoke-RigMode 'm1'
                    $want = $(if ($ir) { 'in an iRacing session\. Leave it, then press Triples and join again' } else { 'A game is running' })
                    Assert-That ($script:Problems -eq 1 -and $script:Ui.LogBox.Text -match $want) "In iRacing: $($script:Ui.LogBox.Text)"
                }
            } finally {
                $script:LmuFolderOverride = Join-Path $stTemp 'no lmu'
                $script:stLmuAge = 1000
                Remove-Item -LiteralPath (Get-TriplesStoreFile) -Force -ErrorAction SilentlyContinue
                $script:Problems = 0
                $script:BorderWatch = $null
                $script:BorderTimer.Stop()
                $script:stLmuOpen = @()
                $script:SimAsked = @{ Id = ''; At = [datetime]::MinValue }
                $script:Triples = New-Triples
                Remove-Item -LiteralPath $StateFile -Force -ErrorAction SilentlyContinue
                Reset-Screens
            }
        }

        Invoke-Case 'The border comes off a real window, and it ends up exactly where it should' {
            $form = New-Object System.Windows.Forms.Form
            try {
                $form.StartPosition = 'Manual'
                $form.Location = New-Object System.Drawing.Point(40, 40)
                $form.Size = New-Object System.Drawing.Size(500, 300)
                $form.Show()
                [System.Windows.Forms.Application]::DoEvents()
                $handle = $form.Handle.ToInt64()
                Assert-That ([RaceFrame]::Largest([int[]]@($PID)) -ne 0) 'No window was found'
                Assert-That ([RaceFrame]::Look($handle)[4] -eq 1) 'The border is not seen'
                Assert-That ([RaceFrame]::Remove($handle, 60, 70, 640, 360)) 'Windows refused'
                [System.Windows.Forms.Application]::DoEvents()
                Assert-That (([RaceFrame]::Look($handle) -join ' ') -eq '60 70 640 360 0') "Now: $([RaceFrame]::Look($handle) -join ' ')"
                Assert-That ($form.ClientSize.Width -eq 640 -and $form.ClientSize.Height -eq 360) "Inside: $($form.ClientSize)"
            } finally { $form.Dispose() }
            Assert-That (-not [RaceFrame]::Look($handle).Count -and -not [RaceFrame]::Inside($handle).Count -and -not [RaceFrame]::Place($handle, 0, 0, 10, 10) -and -not [RaceFrame]::Remove($handle, 0, 0, 10, 10)) 'A window that is gone is not noticed'
        }

        Invoke-Case "A window as wide as LMU's across three screens: where it opens, and where Race Mode puts it" {
            # A real window with a border, 7680 x 1440 inside. Windows normally limits a window to the
            # screens there are, and this PC has one, so the window itself allows more.
            Add-Type -ReferencedAssemblies System.Windows.Forms, System.Drawing -TypeDefinition @'
public static class RaceWideMove
{
    [System.Runtime.InteropServices.DllImport("user32.dll")]
    public static extern bool SetWindowPos(System.IntPtr window, System.IntPtr after, int x, int y, int width, int height, uint flags);
}
public class RaceModeWideForm : System.Windows.Forms.Form
{
    public bool Room = true;
    protected override void WndProc(ref System.Windows.Forms.Message m)
    {
        base.WndProc(ref m);
        if (m.Msg != 0x24 || !Room) return;             // how large may it be
        System.Runtime.InteropServices.Marshal.WriteInt32(m.LParam, 32, 9000);
        System.Runtime.InteropServices.Marshal.WriteInt32(m.LParam, 36, 3000);
    }
}
'@
            # The left, center and right screen of three times 2560 x 1440, with the center one as the main one.
            function Get-Shown($Look) {
                return @(foreach ($left in -2560, 0, 2560) { [int](100 * [math]::Max(0, [math]::Min($Look[0] + $Look[2], $left + 2560) - [math]::Max($Look[0], $left)) / 2560) })
            }
            foreach ($how in 'at 0,0', 'where Windows puts it') {
                $wide = New-Object RaceModeWideForm
                try {
                    $wide.ShowInTaskbar = $false
                    $wide.FormBorderStyle = 'FixedSingle'
                    $wide.StartPosition = $(if ($how -eq 'at 0,0') { 'Manual' } else { 'WindowsDefaultLocation' })
                    $wide.Location = New-Object System.Drawing.Point(0, 0)
                    $wide.Show()
                    $handle = $wide.Handle.ToInt64()
                    [void][RaceWideMove]::SetWindowPos($wide.Handle, [IntPtr]::Zero, 0, 0, 7696, 1479, 0x2 -bor 0x4 -bor 0x10)       # only the size
                    [System.Windows.Forms.Application]::DoEvents()
                    $look = [RaceFrame]::Look($handle)
                    $shown = Get-Shown $look
                    Write-Report "      Opened $how`: $($look -join ' '), so left $($shown[0])%, center $($shown[1])%, right $($shown[2])%"
                    Assert-That ($look[2] -eq 7696 -and $look[4] -eq 1) "The window is not as wide as it should be: $($look -join ' ')"
                    Assert-That ($shown[0] -eq 0 -and $shown[1] -gt 80 -and $shown[2] -gt 80) 'It does not leave the left screen empty'
                    # Only moved, with its border.
                    [void][RaceWideMove]::SetWindowPos($wide.Handle, [IntPtr]::Zero, -2560, 0, 0, 0, 0x1 -bor 0x4 -bor 0x10)
                    [System.Windows.Forms.Application]::DoEvents()
                    $look = [RaceFrame]::Look($handle)
                    $shown = Get-Shown $look
                    Write-Report "      Only moved: $($look -join ' '), so left $($shown[0])%, center $($shown[1])%, right $($shown[2])%"
                    Assert-That (($look -join ' ') -eq '-2560 0 7696 1479 1' -and ($shown -join ' ') -eq '100 100 100') 'Moving it does not fill all three'
                    # What Race Mode does without it: the picture exactly on the screens, the border around it.
                    foreach ($i in 1, 2) {
                        # A game does not have to allow more itself. Then Windows must not make it smaller either.
                        $wide.Room = ($i -eq 1)
                        Assert-That ([RaceFrame]::Place($handle, -2560, 0, 7680, 1440)) 'Windows refused'
                        [System.Windows.Forms.Application]::DoEvents()
                        Assert-That (([RaceFrame]::Inside($handle) -join ' ') -eq '-2560 0 7680 1440') "Inside: $([RaceFrame]::Inside($handle) -join ' ')"
                        Assert-That ([RaceFrame]::Look($handle)[4] -eq 1) 'The border is gone'
                    }
                    Write-Report "      Race Mode, border on: $([RaceFrame]::Look($handle) -join ' '), inside $([RaceFrame]::Inside($handle) -join ' ')"
                    # The same through what the app itself uses to find and place LMU's window.
                    & {
                        $find, $move, $age = $stRealLmu['Get-LmuWindow'], $stRealLmu['Move-LmuWindow'], $stRealLmu['Get-LmuAge']
                        function Get-LmuProcess { return @(Get-Process -Id $PID) }
                        $place = @{ X = -2560; Y = 0; Width = 7680; Height = 1440 }
                        Assert-That ([RaceFrame]::Place($handle, 0, 0, 7680, 1440)) 'Windows refused'
                        [System.Windows.Forms.Application]::DoEvents()
                        $now = & $find
                        Assert-That ($now.Window -eq $handle -and $now.Framed -and $now.In.X -eq 0 -and $now.In.Width -eq 7680 -and -not (Test-LmuPlace $now $place)) "Found: $($now.Window) $($now.In.X) $($now.In.Width)"
                        Assert-That (& $move $now.Window $place) 'Not moved'
                        [System.Windows.Forms.Application]::DoEvents()
                        Assert-That (Test-LmuPlace (& $find) $place) 'Not in its place'
                        Assert-That ((& $age) -gt 0 -and (& $age) -lt 7200) "Open for $(& $age) seconds"
                    }
                    # And for any other sim.
                    & {
                        $wide.Room = $true
                        function Get-StretchProcess([string]$Id) { return @(Get-Process -Id $PID) }
                        Assert-That ([RaceFrame]::Place($handle, 0, 0, 2560, 1440)) 'Windows refused'
                        [System.Windows.Forms.Application]::DoEvents()
                        $place = @{ X = -2560; Y = 0; Width = 7680; Height = 1440; One = 2560 }
                        $now = & $stRealLmu['Get-StretchWindow'] 'x'
                        Assert-That ($now.Window -eq $handle -and (Test-StretchReady $now $place) -and -not (Test-Stretched $now $place)) "Found: $($now.Window), $($now.In.Width) wide"
                        Assert-That (& $stRealLmu['Remove-LmuFrame'] $now.Window $place) 'Windows refused to stretch it'
                        [System.Windows.Forms.Application]::DoEvents()
                        Assert-That (Test-Stretched (& $stRealLmu['Get-StretchWindow'] 'x') $place) 'It is not across three screens'
                        Assert-That ((& $stRealLmu['Test-GameFullScreen']) -eq $false) 'Windows says a game runs full screen'
                    }
                    # What Race Mode does with the border option on. Without a border it is as large as the three screens
                    # together, which Windows allows. This PC has one screen, so here the window allows it itself.
                    $wide.Room = $true
                    Assert-That ([RaceFrame]::Remove($handle, -2560, 0, 7680, 1440)) 'Windows refused'
                    [System.Windows.Forms.Application]::DoEvents()
                    $look = [RaceFrame]::Look($handle)
                    $shown = Get-Shown $look
                    Write-Report "      Race Mode, border off: $($look -join ' '), so left $($shown[0])%, center $($shown[1])%, right $($shown[2])%"
                    Assert-That (($look -join ' ') -eq '-2560 0 7680 1440 0' -and ([RaceFrame]::Inside($handle) -join ' ') -eq '-2560 0 7680 1440' -and ($shown -join ' ') -eq '100 100 100') 'Race Mode does not fill all three'
                } finally { $wide.Close(); $wide.Dispose() }
            }
        }

        Invoke-Case 'Windows gives the refresh rates of a real screen' {
            $main = @([RaceScreens]::List() | Where-Object { $_.Active -and $_.Main })[0]
            if (-not $main -or -not $main.Device) { Write-Report 'WARN  No screen to ask' 'Yellow'; return }
            $now = [RaceRow]::Rate($main.Device)
            $rates = @([RaceRow]::Rates($main.Device, $main.Width, $main.Height))
            Write-Report "      $($main.Device): $now Hz, has $($rates -join ', ')" 'DarkGray'
            Assert-That ("$now" -eq (Get-CurrentScreen).Split(',')[2]) "It says $now Hz"
            Assert-That ($rates -contains $now) 'The rate it has now is not in its list'
            Assert-That ([RaceRow]::Rate('') -eq 0 -and -not [RaceRow]::Rates('\\.\NOTHING', 1920, 1080).Count) 'A screen that is not there has a refresh rate'
            # On GitHub's PC the way it is set is tried as well, to what it already is.
            if ($env:GITHUB_ACTIONS) {
                $spots = New-Object 'int[][]' 1
                $spots[0] = [int[]]@(0, 0, $main.Width, $main.Height, $now)
                $answer = [RaceRow]::Set([string[]]@($main.Device), $spots)
                Assert-That ($answer -eq 0) "Windows answered $answer"
                $spots[0] = [int[]]@(0, 0, 1, 1, 1)
                Assert-That ([RaceRow]::Set([string[]]@($main.Device), $spots) -ne 0) 'An impossible screen was accepted'
            }
        }

        Invoke-Case 'The LMU choice is saved and reloaded' {
            Set-Content -LiteralPath $SettingsFile -Encoding UTF8 -Value '{ "version": 3, "modes": { "VR": {}, "Monitor": {} }, "apps": [] }'
            Import-Settings
            Assert-That (-not $script:LmuSwap) 'It should be off until ticked'
            Open-Setup
            $script:Ui.LmuBox.IsChecked = $true
            Select-NoScreenChange
            Invoke-Click $script:Ui.SaveButton
            Assert-That $script:LmuSwap 'The choice was lost'
            Open-Setup
            Assert-That $script:Ui.LmuBox.IsChecked 'The box was not shown ticked'
            $script:Ui.LmuBox.IsChecked = $false
            Select-NoScreenChange
            Invoke-Click $script:Ui.SaveButton
            Assert-That (-not $script:LmuSwap) 'It could not be switched off'
        }

        Invoke-Case 'Sound: Windows gives its devices, and every mode starts on Windows default' {
            Initialize-Sound
            Assert-That ('RaceSound' -as [type]) 'The sound code did not compile'
            foreach ($part in 'Out', 'In') {
                $all = @(& $stRealSound['Read-SoundDevices'] $part)
                Write-Report "      $($part): $($all.Count) devices, in use: '$(& $stRealSound['Read-SoundRole'] $part 1)'" 'DarkGray'
            }
            Set-Content -LiteralPath $SettingsFile -Encoding UTF8 -Value '{ "version": 4, "modeOrder": ["VR", "Monitor"], "modes": { "VR": { "headset": true }, "Monitor": {} }, "apps": [] }'
            Import-Settings
            $script:stSoundSet.Clear()
            foreach ($id in 'VR', 'Monitor') {
                Assert-That ($null -eq $Screens[$id].SoundOut -and $null -eq $Screens[$id].SoundIn -and -not $Screens[$id].SimStart) "$id does not start on Windows default, or starts a sim"
                Switch-ModeSound $id
            }
            Restore-ModeSound
            Assert-That (-not $script:stSoundSet.Count -and -not (Test-Path -LiteralPath (Get-SoundFile))) 'The sound was touched without a choice'
            Open-Setup
            foreach ($box in 'SoundOut', 'SoundIn') { Assert-That ($script:Ui[$box].SelectedIndex -eq 0 -and "$($script:Ui[$box].Items[0])" -ceq 'Windows default') "$box shows '$($script:Ui[$box].SelectedItem)'" }
            Close-Setup
        }

        Invoke-Case 'Sound: a mode has its own speakers and microphone, and the Windows default comes back' {
            $script:stSoundNow = @{ Out = @('spk', 'spk', 'spk'); In = @('mic', 'mic', 'mic') }
            Open-Setup
            Invoke-Click $script:Ui.ModeTabs.Children[0]
            Assert-That ($script:Ui.SoundOut.Items.Count -eq 4) "Speakers in the list: $($script:Ui.SoundOut.Items -join ', ')"
            $script:Ui.SoundOut.SelectedIndex = [Array]::IndexOf([string[]]@($script:Ui.SoundOut.Tag), 'hmd')
            $script:Ui.SoundIn.SelectedIndex = [Array]::IndexOf([string[]]@($script:Ui.SoundIn.Tag), 'hmdmic')
            Invoke-Click $script:Ui.ModeTabs.Children[1]
            Assert-That ($script:Ui.SoundOut.SelectedIndex -eq 0) 'The other mode got the choice too'
            Select-NoScreenChange
            Invoke-Click $script:Ui.SaveButton
            Import-Settings
            Assert-That ($Screens['VR'].SoundOut.Id -ceq 'hmd' -and $Screens['VR'].SoundOut.Name -ceq 'Headset speakers' -and $Screens['VR'].SoundIn.Id -ceq 'hmdmic' -and -not $Screens['Monitor'].SoundOut) 'The choice was not saved'
            Switch-ModeSound 'VR'
            Assert-That ("$($script:stSoundNow.Out) $($script:stSoundNow.In)" -ceq 'hmd hmd hmd hmdmic hmdmic hmdmic') "In VR: $($script:stSoundNow.Out) $($script:stSoundNow.In)"
            Switch-ModeSound 'Monitor'
            Assert-That ("$($script:stSoundNow.Out) $($script:stSoundNow.In)" -ceq 'spk spk spk mic mic mic') "On the monitor: $($script:stSoundNow.Out) $($script:stSoundNow.In)"
            Switch-ModeSound 'VR'
            Restore-ModeSound
            Assert-That ("$($script:stSoundNow.Out)" -ceq 'spk spk spk' -and -not (Test-Path -LiteralPath (Get-SoundFile))) 'It did not come back'
            # You pick other speakers in Windows yourself: that is the new default.
            $script:stSoundNow.Out = @('spk2', 'spk2', 'spk2')
            Switch-ModeSound 'VR'
            Switch-ModeSound 'Monitor'
            Assert-That ("$($script:stSoundNow.Out)" -ceq 'spk2 spk2 spk2') "Your own new default was not kept: $($script:stSoundNow.Out)"
            # The headset is off: still shown as chosen, and kept by Save.
            $script:stSoundList = @($script:stSoundList | Where-Object { $_.Id -notlike 'hmd*' })
            Open-Setup
            Invoke-Click $script:Ui.ModeTabs.Children[0]
            Assert-That ("$($script:Ui.SoundOut.SelectedItem)" -ceq 'Headset speakers (not connected)') "Shows '$($script:Ui.SoundOut.SelectedItem)'"
            Select-NoScreenChange
            Invoke-Click $script:Ui.SaveButton
            Assert-That ($Screens['VR'].SoundOut.Id -ceq 'hmd') 'A headset that is off was forgotten'
            Switch-ModeSound 'VR'
            Assert-That ($script:SoundWait -and "$($script:stSoundNow.Out)" -ceq 'spk2 spk2 spk2') 'It does not wait for the headset'
            $script:stSoundList = $stSoundAll
            $script:SoundWait.Next = Get-Date
            Update-ModeSound
            Assert-That (-not $script:SoundWait -and "$($script:stSoundNow.Out)" -ceq 'hmd hmd hmd') 'The headset that came on later was not used'
            # Your name can be in the name of a device, so the problem report leaves those out.
            $log = Hide-SoundNames "Sound: Headset speakers`r`nWindows default microphone is back: Ians AirPods`r`nHeadset speakers isn't connected"
            Assert-That ($log -notlike '*Headset speakers*' -and $log -notlike '*AirPods*') "In the report: $log"
            $log = Hide-SoundNames "2026-12-27 22:31:05  Ians AirPods isn't connected, so it was left"
            Assert-That ($log -ceq "2026-12-27 22:31:05  (sound device) isn't connected, so it was left") "With its time: $log"
            Restore-ModeSound
            Remove-Item -LiteralPath $SettingsFile -Force -ErrorAction SilentlyContinue
            Reset-Screens
        }

        Invoke-Case 'Start the sim too: off by default, after the apps, and only one that is there' {
            Reset-Screens
            $Screens['VR'].Sim = 'LMU'
            $script:stSimSent = @()
            Start-ModeSim 'VR'
            Assert-That (-not $script:stSimSent.Count) 'It started without being asked'
            Set-Content -LiteralPath $SettingsFile -Encoding UTF8 -Value '{ "version": 4, "modeOrder": ["VR", "Monitor"], "modes": { "VR": { "headset": true, "sim": "LMU" }, "Monitor": {} }, "apps": [] }'
            Import-Settings
            Open-Setup
            Invoke-Click $script:Ui.ModeTabs.Children[1]
            Assert-That (-not $script:Ui.SimStart.IsEnabled) 'It can be ticked without a sim'
            Invoke-Click $script:Ui.ModeTabs.Children[0]
            Assert-That ($script:Ui.SimStart.IsEnabled -and -not $script:Ui.SimStart.IsChecked) 'It should be off, and possible to tick'
            & {
                function Get-SimStart([string]$SimId) { return @{ Id = $SimId; Name = 'x'; Target = ''; Running = @(); Choice = $false; Steam = $false; Why = 'Steam does not have it installed on this PC' } }
                $script:Ui.SimStart.IsChecked = $true
                Invoke-Click $script:Ui.SimStart
            }
            Assert-That ($stNotes.Count -eq 1 -and $stNotes[0] -like 'Steam does not have it*' -and -not $script:Ui.SimStart.IsChecked) "A sim that is not there: $($stNotes -join ' | ')"
            $stNotes.Clear()
            & {
                function Get-SimStart([string]$SimId) { return @{ Id = $SimId; Name = $Sims[$SimId].Name; Target = 'steam://launch/2399420/dialog'; Running = @('RaceModeNoSuchSim'); Choice = $true; Steam = $false; Why = '' } }
                $script:Ui.SimStart.IsChecked = $true
                Invoke-Click $script:Ui.SimStart
                Assert-That (Get-SimStartText).Contains('if Steam asks, pick VR') "The tip: $(Get-SimStartText)"
                Select-NoScreenChange
                Invoke-Click $script:Ui.SaveButton
                Import-Settings
                Assert-That ($Screens['VR'].SimStart -and -not $Screens['Monitor'].SimStart) 'The tick was not saved for this mode only'
                Start-ModeSim 'VR'
                Start-ModeSim 'Monitor'
            }
            Assert-That ("$($script:stSimSent)" -ceq 'steam://launch/2399420/dialog') "Started: $($script:stSimSent -join ', ')"
            # Every sim in the list has a way to start, or says why not.
            foreach ($id in @($Sims.Keys)) {
                Assert-That ($SimStarts.ContainsKey($id) -and ($SimStarts[$id].Steam -or $SimStarts[$id].No)) "$id has no way to start"
                foreach ($vr in $true, $false) { $tip = Get-SimStartTip $id $vr; Assert-That ($tip -and $tip.Length -lt 90) "${id}: '$tip'" }
            }
            Remove-Item -LiteralPath $SettingsFile -Force -ErrorAction SilentlyContinue
            Reset-Screens
        }

        Invoke-Case 'Graphics of the other sims: each kind of mode keeps its own, on pretend files' {
            Assert-That (-not @($script:SimGfxOn.Values | Where-Object { $_ }).Count) 'It should be off until ticked'
            Reset-Screens
            $files = @{}
            foreach ($sim in @($SimGfx.Keys)) { $files[$sim] = Get-SimGfxPath $sim; [void][System.IO.Directory]::CreateDirectory((Split-Path -Parent $files[$sim])) }
            $made = @{
                AC  = { param($n) "[VIDEO]`r`nWIDTH=2560`r`nHEIGHT=1440`r`nSHADOW_MAP_SIZE=$n`r`n[CAMERA]`r`nMODE=DEFAULT`r`n" }
                ACC = { param($n) "{`r`n`t`"other`": 5,`r`n`t`"graphicOptions`": {`r`n`t`t`"shadows`": $n,`r`n`t`t`"mirrors`": { `"quality`": 1 }`r`n`t},`r`n`t`"last`": true`r`n}" }
                R3E = { param($n) "<game__GraphicsOptions ID=`"/options/graphics`">`r`n  <shadows type=`"int32`">$n</shadows>`r`n</game__GraphicsOptions>`r`n" }
            }
            try {
                foreach ($sim in @($files.Keys)) { [System.IO.File]::WriteAllText($files[$sim], (& $made[$sim] 100)) }
                Switch-SimGraphics 'VR'
                Assert-That (-not (Test-Path -LiteralPath (Join-Path $SettingsDir $SimGfxBackups))) 'Something happened with the boxes off'
                foreach ($sim in @($SimGfx.Keys)) { $script:SimGfxOn[$sim] = $true }
                Switch-SimGraphics 'Monitor'
                foreach ($sim in @($files.Keys)) { Assert-That ([System.IO.File]::ReadAllText($files[$sim]) -ceq (& $made[$sim] 100)) "${sim}: the first time should change nothing" }
                Switch-SimGraphics 'VR'
                foreach ($sim in @($files.Keys)) { [System.IO.File]::WriteAllText($files[$sim], (& $made[$sim] 200)) }        # tuned in VR
                Switch-SimGraphics 'Monitor'
                foreach ($sim in @($files.Keys)) { Assert-That ([System.IO.File]::ReadAllText($files[$sim]) -ceq (& $made[$sim] 100)) "${sim}: the monitor did not get its own back" }
                Switch-SimGraphics 'VR'
                foreach ($sim in @($files.Keys)) { Assert-That ([System.IO.File]::ReadAllText($files[$sim]) -ceq (& $made[$sim] 200)) "${sim}: what was tuned in VR was lost" }
            } finally { foreach ($sim in @($SimGfx.Keys)) { $script:SimGfxOn[$sim] = $false } }
            Set-Content -LiteralPath $SettingsFile -Encoding UTF8 -Value '{ "version": 4, "modeOrder": ["VR", "Monitor"], "modes": { "VR": { "headset": true }, "Monitor": {} }, "apps": [] }'
            Import-Settings
            Open-Setup
            $script:Ui.GfxAcc.IsChecked = $true
            Select-NoScreenChange
            Invoke-Click $script:Ui.SaveButton
            Import-Settings
            Assert-That ($script:SimGfxOn.ACC -and -not $script:SimGfxOn.AC -and -not $script:SimGfxOn.R3E) 'The box was not saved'
            Open-Setup
            Assert-That ($script:Ui.GfxAcc.IsChecked -and -not $script:Ui.GfxAc.IsChecked) 'The box was not shown ticked'
            $script:Ui.GfxAcc.IsChecked = $false
            Select-NoScreenChange
            Invoke-Click $script:Ui.SaveButton
            Assert-That (-not $script:SimGfxOn.ACC) 'It could not be switched off'
            Remove-Item -LiteralPath $SettingsFile -Force -ErrorAction SilentlyContinue
            Reset-Screens
        }

        Invoke-Case 'Backup and share: saved, changed, loaded again, and a shared mode comes in as a new one' {
            [void][System.IO.Directory]::CreateDirectory($SettingsDir)
            Set-Content -LiteralPath $SettingsFile -Encoding UTF8 -Value '{ "version": 4, "modeOrder": ["VR", "Monitor"], "modes": { "VR": { "name": "Endurance", "icon": "flag", "headset": true, "sim": "LMU", "simStart": true, "soundOut": { "id": "hmd", "name": "Headset speakers" } }, "Monitor": { "name": "Monitor Gaming" } }, "apps": [], "closeAi": false }'
            Import-Settings
            Open-Setup
            Add-AppRow 'SimHub' (New-AppEntry 'SimHub' $stDummy)
            $script:Ui.AppList.Children[0].FindName('Open').IsChecked = $true
            Select-NoScreenChange
            Invoke-Click $script:Ui.SaveButton
            $before = [System.IO.File]::ReadAllText($SettingsFile)
            $script:stPlace = Join-Path $stTemp 'mine.racemode'
            Open-Setup
            Open-OptionsPage
            Invoke-Click $script:Ui.BackupButton
            Assert-That ((Test-Path -LiteralPath $script:stPlace) -and $stNotes.Count -eq 1 -and $stNotes[0] -like 'Backup saved*') "Backup: $($stNotes -join ' | ')"
            $stNotes.Clear()
            $script:stPlace = Join-Path $stTemp 'shared.racemode'
            Invoke-Click $script:Ui.ShareButton
            Assert-That ($stNotes.Count -eq 1 -and $stNotes[0] -like 'Saved in*') "Share: $($stNotes -join ' | ')"
            $stNotes.Clear()
            $text = [System.IO.File]::ReadAllText($script:stPlace)
            foreach ($secret in $env:USERNAME, $env:COMPUTERNAME, '\', ':/', 'hmd', 'Headset speakers', 'RaceModeDummy') { Assert-That ($text.IndexOf($secret, [StringComparison]::OrdinalIgnoreCase) -lt 0) "The shared file has '$secret' in it: $text" }
            Invoke-Click $script:Ui.RestoreButton
            Assert-That ($stNotes.Count -eq 1 -and $stNotes[0] -like 'Endurance 2 is added.*') "Shared mode: $($stNotes -join ' | ')"
            $stNotes.Clear()
            Assert-That ($script:Ui.SetupPage.Visibility -eq 'Visible' -and $script:DraftOrder.Count -eq 3 -and $script:Ui.ModeNameBox.Text -ceq 'Endurance 2') 'The new mode does not show in Setup'
            Assert-That ($script:Ui.AppList.Children[0].FindName('Open').IsChecked -and -not $script:Ui.SimStart.IsChecked -and $script:Ui.SoundOut.SelectedIndex -eq 0) 'The new mode is not as it should be'
            Assert-That ([System.IO.File]::ReadAllText($SettingsFile) -ceq $before) 'It was saved before Save was pressed'
            Invoke-Click $script:Ui.CancelButton
            Assert-That ($ModeNames.Count -eq 2) 'Cancel kept the shared mode'
            # Everything changes, and the backup brings it back. Another style would close this window.
            $realStyle = ${function:Switch-Style}
            $script:stStyleAsked = ''
            function script:Switch-Style([string]$Name) { $script:stStyleAsked = $Name }
            Set-Content -LiteralPath $SettingsFile -Encoding UTF8 -Value '{ "version": 4, "modeOrder": ["VR"], "modes": { "VR": { "name": "Something else" } }, "apps": [] }'
            Import-Settings
            $script:stPlace = Join-Path $stTemp 'mine.racemode'
            Open-Setup
            Open-OptionsPage
            $script:stYes = $false
            Invoke-Click $script:Ui.RestoreButton
            Assert-That ($Screens['VR'].Name -ceq 'Something else') 'It was loaded after No'
            $script:stYes = $true
            Invoke-Click $script:Ui.RestoreButton
            $script:stYes = $false
            Assert-That ($stNotes.Count -eq 1 -and $stNotes[0] -like 'Backup loaded.*') "Loading: $($stNotes -join ' | ')"
            $stNotes.Clear()
            Assert-That ($ModeNames.Count -eq 2 -and $Screens['VR'].Name -ceq 'Endurance' -and $Screens['VR'].SimStart -and $Screens['VR'].SoundOut.Id -ceq 'hmd' -and -not $script:CloseAi -and $Apps.ContainsKey('SimHub')) 'The backup did not bring everything back'
            Set-Item function:script:Switch-Style $realStyle
            Assert-That $script:stStyleAsked 'The style of the backup was not used'
            Assert-That ($script:Ui.HomePage.Visibility -eq 'Visible') 'The main screen does not show'
            Assert-That (@(Get-ChildItem -LiteralPath (Join-Path $SettingsDir $BackupKept)).Count -ge 1) 'What there was before is not kept'
            # Files that are something else.
            foreach ($bad in '', 'hello', '{', '[1,2]', '{ "app": "x" }') {
                [System.IO.File]::WriteAllText($script:stPlace, $bad)
                Open-ShareFile
                Assert-That ($stNotes.Count -eq 1 -and $ModeNames.Count -eq 2) "'$bad': $($stNotes -join ' | ')"
                $stNotes.Clear()
            }
            $script:CloseAi = $true
            Remove-Item -LiteralPath $SettingsFile -Force -ErrorAction SilentlyContinue
            Reset-Screens
            $Apps.Clear()
            $script:AppOrder = @()
        }

        Invoke-Case 'Which mode to share: the box with the most modes, in this style' {
            Open-Setup
            while ($script:DraftOrder.Count -lt $MaxModes) { Add-ModeDraft; $script:Ui.ModeNameBox.Text = 'WWWWWWWWWWWWWWWWWWWWWW' }
            Save-ModeDraft
            $ask = New-ShareBox
            try {
                $ask.Window.Show()
                $ask.Window.UpdateLayout()
                Update-Ui
                $cut = @(Get-CutText $ask.Window.Content | Select-Object -Unique)
                Assert-That (-not $cut.Count) "Cut off: $($cut -join ' ; ')"
                $buttons = @($ask.Window.FindName('Choices').Children)
                Assert-That ($buttons.Count -eq $MaxModes -and $buttons[0].ActualWidth -ge 300) "$($buttons.Count) buttons, $($buttons[0].ActualWidth) wide"
                $visual = $ask.Window.Content
                $bitmap = [System.Windows.Media.Imaging.RenderTargetBitmap]::new([int]$visual.ActualWidth, [int]$visual.ActualHeight, 96, 96, [System.Windows.Media.PixelFormats]::Pbgra32)
                $bitmap.Render($visual)
                $png = New-Object System.Windows.Media.Imaging.PngBitmapEncoder
                $png.Frames.Add([System.Windows.Media.Imaging.BitmapFrame]::Create($bitmap))
                $stream = [System.IO.File]::Create((Join-Path $stResults 'share-a-mode.png'))
                try { $png.Save($stream) } finally { $stream.Dispose() }
                Invoke-Click $buttons[2]
                Assert-That ($ask.Pick.Value -ceq $script:DraftOrder[2]) "Answered '$($ask.Pick.Value)'"
            } finally { $ask.Window.Close(); Close-Setup }
        }

        Invoke-Case 'A problem report holds no user name' {
            $script:ReportFolder = $stTemp
            try {
                Set-Content -LiteralPath (Join-Path $SettingsDir 'last-run-log.txt') -Value "Found $env:USERPROFILE\Documents\x.exe on $env:COMPUTERNAME"
                [void][System.IO.Directory]::CreateDirectory((Join-Path $SettingsDir $EarlierLogs))
                Set-Content -LiteralPath (Join-Path $SettingsDir "$EarlierLogs\2026-12-27 22-31-00.txt") -Value "Earlier $env:USERPROFILE\Documents\y.exe on $env:COMPUTERNAME"
                $zip = New-ProblemReport
                Assert-That (Test-Path -LiteralPath $zip) 'No zip was made'
                $out = Join-Path $stTemp 'report-open'
                Expand-Archive -LiteralPath $zip -DestinationPath $out -Force
                $all = (Get-ChildItem -LiteralPath $out -File -Recurse | ForEach-Object { Get-Content -LiteralPath $_.FullName -Raw }) -join ' '
                Assert-That ($all -notlike "*$env:USERPROFILE*") 'The user folder is in the report'
                Assert-That ($all -like '*Earlier C:\Users\USER\Documents\y.exe on PC*') 'The earlier logs are not in the report, or not without your name'
                Assert-That (Test-Path -LiteralPath (Join-Path $out 'pc.txt')) 'No PC details'
            } finally {
                $script:ReportFolder = ''
                Remove-Item -LiteralPath (Join-Path $SettingsDir $EarlierLogs) -Recurse -Force -ErrorAction SilentlyContinue
            }
        }

        Invoke-Case 'Only a newer release counts, and downloads only come from this project' {
            $from = "https://github.com/$AppRepo/releases"
            function New-Release($Tag, $Url) {
                ConvertTo-Json -Depth 4 -InputObject @{ tag_name = $Tag; draft = $false; prerelease = $false; assets = @(
                    @{ name = 'RaceMode-9-GitHub.zip'; browser_download_url = "$from/download/$Tag/RaceMode-9-GitHub.zip" },
                    @{ name = 'RaceMode-9.zip'; browser_download_url = $Url }) }
            }
            $url = "$from/download/v3.1/RaceMode-9.zip"
            $got = Get-UpdateInfo (New-Release 'v3.1' $url) '3.0'
            Assert-That ($got.Version -eq '3.1') "Version: $($got.Version)"
            Assert-That ($got.Link -ceq $url) "Link: $($got.Link)"
            foreach ($tag in 'v3.0', '3.0.0', 'v2.0', 'v0.1', 'latest') {
                Assert-That ($null -eq (Get-UpdateInfo (New-Release $tag $url) '3.0')) "$tag counted as newer"
            }
            foreach ($tag in 'v3.0.1', 'v3.1.1', 'V4', 'v10.0') {
                Assert-That (Get-UpdateInfo (New-Release $tag $url) '3.0') "$tag was not seen as newer"
            }
            $got = Get-UpdateInfo (New-Release 'v3.1' 'https://example.com/RaceMode-9.zip') '3.0'
            Assert-That ($got.Link -ceq "$from/latest") "A foreign link was used: $($got.Link)"
            foreach ($answer in 'not json', '{ "message": "Not Found" }', '', '{ "tag_name": "v9.0", "prerelease": true }') {
                Assert-That ($null -eq (Get-UpdateInfo $answer '3.0')) "Accepted: $answer"
            }
            Assert-That (ConvertTo-Version $AppVersion) 'The app version cannot be compared'
        }

        Invoke-Case 'An update is only installed if it is the file GitHub described' {
            $from = "https://github.com/$AppRepo/releases"
            $bytes = [System.Text.Encoding]::ASCII.GetBytes('pretend installer')
            $hash = 'a' * 64
            $sha = [System.Security.Cryptography.SHA256]::Create()
            $hash = [BitConverter]::ToString($sha.ComputeHash($bytes)).Replace('-', '').ToLowerInvariant()
            function New-Setup([string]$Name, [string]$Url, $Size, [string]$Digest) {
                ConvertTo-Json -Depth 4 -InputObject @{ tag_name = 'v9.0'; draft = $false; prerelease = $false; assets = @(
                    @{ name = 'RaceMode-9.0.zip'; browser_download_url = "$from/download/v9.0/RaceMode-9.0.zip"; size = 5; digest = $Digest },
                    @{ name = $Name; browser_download_url = $Url; size = $Size; digest = $Digest }) }
            }
            $good = "$from/download/v9.0/RaceMode-Setup-9.0.exe"
            $info = Get-UpdateInfo (New-Setup 'RaceMode-Setup-9.0.exe' $good $bytes.Length "sha256:$hash") '4.0'
            Assert-That ($info.Setup.Link -ceq $good -and $info.Setup.Size -eq $bytes.Length -and $info.Setup.Hash -eq $hash) 'The installer was not taken from the release'
            Assert-That ($info.Link -like '*RaceMode-9.0.zip') 'The zip was lost'
            foreach ($bad in @(
                (New-Setup 'RaceMode-Setup-9.0.exe' 'https://example.com/RaceMode-Setup-9.0.exe' 5 "sha256:$hash"),
                (New-Setup 'RaceMode-Setup-9.0.exe' $good 5 ''),
                (New-Setup 'RaceMode-Setup-9.0.exe' $good 0 "sha256:$hash"),
                (New-Setup 'RaceMode-Setup-9.0.exe' $good 5 'md5:123'),
                (New-Setup 'Something.exe' $good 5 "sha256:$hash"))) {
                Assert-That (-not (Get-UpdateInfo $bad '4.0').Setup) "Accepted: $bad"
            }
            Assert-That (Test-UpdateFile $bytes $info.Setup) 'The right file was refused'
            Assert-That (-not (Test-UpdateFile $bytes[0..5] $info.Setup)) 'Half a file was accepted'
            $wrong = $bytes.Clone()
            $wrong[3] = 1
            Assert-That (-not (Test-UpdateFile $wrong $info.Setup)) 'A changed file was accepted'
            Assert-That (-not (Test-UpdateFile $null $info.Setup)) 'Nothing at all was accepted'

            $script:stRan = @()
            $script:stLeft = 0
            function Start-Process($FilePath, $ArgumentList) { $script:stRan += "$FilePath|$ArgumentList" }
            function Exit-ForUpdate { $script:stLeft++ }
            try {
                Show-Update $info
                Assert-That ($script:Ui.UpdateButton.Content -eq 'Update to 9.0') "Button: $($script:Ui.UpdateButton.Content)"
                Save-Picture (Join-Path $stResults 'update-button.png')
                # Still downloading, then in the middle of a mode switch: nothing happens yet.
                $script:UpdateDownload = New-Object psobject -Property @{ IsCompleted = $false; IsFaulted = $false; IsCanceled = $false; Result = $bytes }
                Complete-UpdateDownload
                $script:UpdateDownload.IsCompleted = $true
                $script:Busy = $true
                Complete-UpdateDownload
                $script:Busy = $false
                # Nor while Setup is open: what you changed there would be lost.
                $script:Ui.HomePage.Visibility = 'Collapsed'
                Complete-UpdateDownload
                $script:Ui.HomePage.Visibility = 'Visible'
                Assert-That (-not $script:stRan.Count -and -not $script:stLeft) 'The update started too early'
                Complete-UpdateDownload
                Assert-That ($script:stRan.Count -eq 1 -and $script:stLeft -eq 1) "Started: $($script:stRan -join ', '), left $($script:stLeft)"
                $file, $told = $script:stRan[0].Split('|')
                Assert-That ((Split-Path -Leaf $file) -eq 'RaceMode-Setup-9.0.exe' -and [System.IO.File]::ReadAllText($file) -eq 'pretend installer') "Installer: $file"
                Assert-That ($told -like '*/SILENT*/REOPEN=1*' -and $told -like "*/DIR=`"$(Split-Path -Parent $stApp)`"*") "Told: $told"
                Remove-OldUpdates
                Assert-That (-not (Test-Path -LiteralPath $file)) 'The used installer was left behind'
                # A download that went wrong: the browser instead, and the button works again.
                foreach ($state in @(@{ Fault = $true; Data = $null }, @{ Fault = $false; Data = $wrong })) {
                    $script:stRan = @()
                    $script:UpdateDownload = New-Object psobject -Property @{ IsCompleted = $true; IsFaulted = $state.Fault; IsCanceled = $false; Result = $state.Data }
                    Complete-UpdateDownload
                    Assert-That (($script:stRan -join '') -like "$from/latest*" -and $script:stLeft -eq 1) "After a bad download: $($script:stRan -join ', ')"
                    Assert-That ($script:Ui.UpdateButton.IsEnabled -and $null -eq $script:UpdateDownload) 'The button did not come back'
                }
            } finally {
                $script:Busy = $false
                $script:Update = $null
                $script:UpdateDownload = $null
                $script:Ui.UpdateButton.Visibility = 'Collapsed'
            }
        }

        Invoke-Case 'Shortcuts you have are brought up to date where they are, and no others' {
            $desk = Join-Path $stTemp 'desk'
            $pins = Join-Path $stTemp 'pins'
            [void](New-Item -ItemType Directory -Path $desk, $pins -Force)
            $menu = Join-Path $stTemp 'menu'
            [void](New-Item -ItemType Directory -Path $menu -Force)
            function Get-ShortcutPlaces { $desk; $pins; $menu; Join-Path $stTemp 'no such folder' }
            $shell = New-Object -ComObject WScript.Shell
            $power = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
            function New-Old($File, $Target, $Told) {
                $link = $shell.CreateShortcut($File)
                $link.TargetPath = $Target
                $link.Arguments = $Told
                $link.IconLocation = "$power,0"
                $link.WindowStyle = 7
                $link.Save()
            }
            $old = "-NoProfile -ExecutionPolicy Bypass -STA -WindowStyle Hidden -File `"$stApp`""
            New-Old (Join-Path $desk 'Race Mode.lnk') $power $old
            New-Old (Join-Path $pins 'My VR.lnk') $power "$old -Run VR"
            New-Old (Join-Path $pins 'Other copy.lnk') $power '-File "C:\Elsewhere\RaceMode.ps1" -Run VR'
            New-Old (Join-Path $pins 'Notepad.lnk') (Join-Path $env:SystemRoot 'notepad.exe') ''
            $keepExe = $AppExe
            # As after an update: nothing noted yet about the icons as they are now.
            Remove-Item -LiteralPath (Join-Path $SettingsDir 'shortcuts.txt') -Force -ErrorAction SilentlyContinue
            try {
                $changed = Update-Shortcuts
                Assert-That ($changed -eq 2) "Changed: $changed"
                $link = $shell.CreateShortcut((Join-Path $pins 'My VR.lnk'))
                Assert-That ($link.IconLocation -like "*Mode headset $IconTag.ico,0") "Icon: $($link.IconLocation)"
                Assert-That ($link.Arguments -ceq "$old -Run VR") "Arguments: $($link.Arguments)"
                Assert-That ($shell.CreateShortcut((Join-Path $pins 'Other copy.lnk')).IconLocation -eq "$power,0") 'Another copy of Race Mode was changed'
                Assert-That ($shell.CreateShortcut((Join-Path $pins 'Notepad.lnk')).IconLocation -eq "$power,0") 'Another program was changed'
                Assert-That ((Update-Shortcuts) -eq 0) 'They were changed twice'
                # The same ones once Race Mode is a program of its own.
                Set-Variable -Name AppExe -Scope Script -Value (Join-Path $stTemp 'dummy\RaceModeDummy.exe')
                Assert-That ((Update-Shortcuts) -eq 2) 'They were not moved over to the program'
                $link = $shell.CreateShortcut((Join-Path $pins 'My VR.lnk'))
                Assert-That ($link.TargetPath -eq $AppExe -and $link.Arguments -ceq '-Run VR' -and $link.WindowStyle -eq 1) "Now: $($link.TargetPath) $($link.Arguments) $($link.WindowStyle)"
                Assert-That (@(Get-ChildItem -LiteralPath $desk, $pins).Count -eq 4) 'A shortcut was added or lost'
                # After an update the picture of the last version is gone. The copies Windows made for Start point to it as well.
                $gone = [System.IO.Path]::Combine($StylesDir, 'Dash', 'Icons', 'Close All Apps Dash 1.0.ico')
                New-Old (Join-Path $menu 'Close All Apps.lnk') $AppExe '-Run Close'
                New-Old (Join-Path $pins 'Close All Apps.lnk') $AppExe '-Run Close'
                foreach ($place in $menu, $pins) { $link = $shell.CreateShortcut((Join-Path $place 'Close All Apps.lnk')); $link.IconLocation = "$gone,0"; $link.Save() }
                New-Old (Join-Path $menu 'Race Mode.lnk') $AppExe ''          # the one of the installer
                Remove-Item -LiteralPath (Join-Path $SettingsDir 'shortcuts.txt') -Force
                # Windows is using one: the others are done, and that one is tried again next time.
                $busy = Join-Path $pins 'Close All Apps.lnk'
                $script:Ui.LogBox.Clear()
                $hold = [System.IO.File]::Open($busy, 'Open', 'Read', 'Read')
                try { $changed = Update-Shortcuts } finally { $hold.Dispose() }
                Assert-That ($changed -eq 1 -and @(Get-Content -LiteralPath (Join-Path $SettingsDir 'shortcuts.txt'))[0] -like 'again|*') "With one in use: $changed"
                Assert-That ($script:Ui.LogBox.Text -match 'Could not update the shortcut Close All Apps') 'It does not say so'
                Assert-That ((Update-Shortcuts) -eq 1) 'The one that was in use was not tried again'
                foreach ($place in $menu, $pins) {
                    $picture = $shell.CreateShortcut((Join-Path $place 'Close All Apps.lnk')).IconLocation
                    Assert-That ($picture -like "*Close All Apps $IconTag.ico,0" -and (Test-Path -LiteralPath ($picture -replace ',0$', ''))) "Picture: $picture"
                }
                Assert-That ($shell.CreateShortcut((Join-Path $menu 'Race Mode.lnk')).IconLocation -eq "$power,0") 'The one of the installer was changed'
                Assert-That ((Update-Shortcuts) -eq 0) 'They were changed twice after that'
                # Windows keeps a name of its own in the copies for Start, and finds the pinned one by it. That has to stay.
                Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public static class RaceLinkId
{
    [StructLayout(LayoutKind.Sequential, Pack = 4)]
    public struct Key { public Guid Format; public int Id; }
    [StructLayout(LayoutKind.Sequential)]
    public struct Value { public ushort Kind, A, B, C; public IntPtr Text, More; }
    [ComImport, Guid("886D8EEB-8CF2-4446-8D02-CDBA1DBDCF99"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    interface IStore { void GetCount(out uint count); void GetAt(uint i, out Key key); void GetValue(ref Key key, out Value value); void SetValue(ref Key key, ref Value value); void Commit(); }
    [DllImport("shell32.dll", CharSet = CharSet.Unicode, PreserveSig = false)]
    static extern void SHGetPropertyStoreFromParsingName(string path, IntPtr zero, int flags, ref Guid id, [MarshalAs(UnmanagedType.Interface)] out IStore store);
    static IStore Open(string path, int flags) { Guid id = typeof(IStore).GUID; IStore store; SHGetPropertyStoreFromParsingName(path, IntPtr.Zero, flags, ref id, out store); return store; }
    static Key Name() { Key key = new Key(); key.Format = new Guid("9F4C2855-9F79-4B39-A8D0-E1D42DE1D5F3"); key.Id = 5; return key; }
    public static string Get(string path)
    {
        IStore store = Open(path, 0); Key key = Name(); Value value;
        store.GetValue(ref key, out value);
        Marshal.ReleaseComObject(store);
        return value.Kind == 31 ? Marshal.PtrToStringUni(value.Text) : "";
    }
    public static void Set(string path, string text)
    {
        IStore store = Open(path, 2); Key key = Name(); Value value = new Value();
        value.Kind = 31; value.Text = Marshal.StringToCoTaskMemUni(text);
        store.SetValue(ref key, ref value); store.Commit();
        Marshal.ReleaseComObject(store);
    }
}
'@
                $copy = Join-Path $menu 'Close All Apps.lnk'
                [RaceLinkId]::Set($copy, 'Microsoft.AutoGenerated.{TEST}')
                $link = $shell.CreateShortcut($copy); $link.IconLocation = "$gone,0"; $link.Save()
                Assert-That ((Update-Shortcuts -All) -eq 1 -and $shell.CreateShortcut($copy).IconLocation -like "*Close All Apps $IconTag.ico,0") 'The copy for Start was not changed'
                Assert-That ([RaceLinkId]::Get($copy) -ceq 'Microsoft.AutoGenerated.{TEST}') "Its name for Windows is now '$([RaceLinkId]::Get($copy))'"
                # Pinned, but its mode is gone, and one you made yourself with the name of a mode in it.
                New-Old (Join-Path $pins 'Gone.lnk') $AppExe '-Run m0000000'
                New-Old (Join-Path $pins 'Named.lnk') $AppExe '-Run "VR Gaming"'
                New-Old (Join-Path $pins 'Own picture.lnk') $AppExe '-Run "VR Gaming"'
                foreach ($one in 'Gone', 'Named') { $link = $shell.CreateShortcut((Join-Path $pins "$one.lnk")); $link.IconLocation = "$gone,0"; $link.Save() }
                Assert-That ((Update-Shortcuts -All) -eq 2) 'Not exactly those two were changed'
                foreach ($pair in @('Gone', "*Race Mode $IconTag.ico,0"), @('Named', "*Mode headset $IconTag.ico,0"), @('Own picture', "$power,0")) {
                    $link = $shell.CreateShortcut((Join-Path $pins "$($pair[0]).lnk"))
                    Assert-That ($link.IconLocation -like $pair[1]) "$($pair[0]): $($link.IconLocation)"
                }
                Assert-That ($shell.CreateShortcut((Join-Path $pins 'Named.lnk')).Arguments -ceq '-Run "VR Gaming"') 'What it runs was changed'
                Assert-That (@(& { Get-RealPlaces } | Where-Object { $_ }).Count -eq 3) 'A place is missing'
            } finally {
                Set-Variable -Name AppExe -Scope Script -Value $keepExe
                Remove-Item -LiteralPath $desk, $pins, $menu, (Join-Path $SettingsDir 'shortcuts.txt') -Recurse -Force -ErrorAction SilentlyContinue
            }
        }

        Invoke-Case 'A mode from its icon asks about an update first, and starts anyway without one' {
            $file = Get-KnownUpdateFile
            $hash = 'a' * 64
            function New-Known([string]$Version, [bool]$Setup = $true) {
                $from = "https://github.com/$AppRepo/releases/download/v$Version"
                $assets = @(@{ name = "RaceMode-$Version.zip"; browser_download_url = "$from/RaceMode-$Version.zip"; size = 5; digest = "sha256:$hash" })
                if ($Setup) { $assets += @{ name = "RaceMode-Setup-$Version.exe"; browser_download_url = "$from/RaceMode-Setup-$Version.exe"; size = 5; digest = "sha256:$hash" } }
                return (@{ tag_name = "v$Version"; draft = $false; prerelease = $false; assets = $assets } | ConvertTo-Json -Depth 5)
            }
            $script:stStarted = 0
            function Start-Update { $script:stStarted++; if ($script:Update.Setup) { $script:UpdateDownload = 'x' } }
            try {
                $script:CheckUpdates = $true
                $script:Update = $null
                $script:stUpdateAsked = @()
                # Nothing known: straight on, without a question.
                Assert-That ((Confirm-ModeStart 'Spa') -eq $true -and -not $script:stUpdateAsked.Count) 'It asks without an update'
                # GitHub answers in time: it asks, also the very first time. It is too slow: the mode starts.
                $slow = New-Object PSObject -Property @{ IsCompleted = $false; IsFaulted = $false; IsCanceled = $false; Result = (New-Known '99.0') }
                $script:UpdateTask = $slow
                $clock = [System.Diagnostics.Stopwatch]::StartNew()
                Assert-That ((Confirm-ModeStart 'Spa') -eq $true -and -not $script:stUpdateAsked.Count) 'It asks before GitHub has answered'
                Assert-That ($clock.ElapsedMilliseconds -ge 1400 -and $clock.ElapsedMilliseconds -lt 6000) "It waited $($clock.ElapsedMilliseconds) ms"
                Assert-That ([object]::ReferenceEquals($script:UpdateTask, $slow)) 'The answer is not waited for any more'
                Assert-That ($script:Ui.HomePage.IsEnabled -and $script:Ui.StylePick.IsEnabled) 'The buttons stay off after waiting'
                & {
                    function Get-RunningGame { return @{ ProcessName = 'x' } }
                    $clock = [System.Diagnostics.Stopwatch]::StartNew()
                    Assert-That ((Confirm-ModeStart 'Spa') -eq $true -and $clock.ElapsedMilliseconds -lt 1000) 'It waits although a game is running'
                }
                $slow.IsCompleted = $true
                $clock = [System.Diagnostics.Stopwatch]::StartNew()
                Assert-That ((Confirm-ModeStart 'Spa') -eq $true -and "$($script:stUpdateAsked -join ', ')" -eq '99.0 Spa' -and $null -eq $script:UpdateTask) "The first time: $($script:stUpdateAsked -join ', ')"
                $script:UpdateTask = New-Object PSObject -Property @{ IsCompleted = $true; IsFaulted = $true; IsCanceled = $false; Result = '' }
                $script:Update = $null
                Save-KnownUpdate ''
                Assert-That ((Confirm-ModeStart 'Spa') -eq $true -and $script:stUpdateAsked.Count -eq 1) 'It asks without a connection'
                $script:stUpdateAsked = @()
                # What GitHub said is kept for the next start.
                $script:UpdateTask = New-Object PSObject -Property @{ IsCompleted = $true; IsFaulted = $false; IsCanceled = $false; Result = (New-Known '99.1') }
                Complete-UpdateCheck
                Assert-That ((Test-Path -LiteralPath $file) -and $script:Update.Version -eq '99.1') 'It was not kept'
                $script:Update = $null
                # Later: the mode starts, and it asks again next time.
                foreach ($i in 1, 2) { Assert-That ((Confirm-ModeStart 'Spa') -eq $true -and $script:stUpdateAsked.Count -eq $i) "Time ${i}: $($script:stUpdateAsked -join ', ')" }
                Assert-That ($script:stUpdateAsked[0] -eq '99.1 Spa' -and -not $script:stStarted -and -not (Test-NewNotice)) "Asked: $($script:stUpdateAsked -join ', ')"
                # A game is running: it does not get in front of it.
                & {
                    function Get-RunningGame { return @{ ProcessName = 'x' } }
                    Assert-That ((Confirm-ModeStart 'Spa') -eq $true -and $script:stUpdateAsked.Count -eq 2) 'It asks while a game is running'
                }
                # Now: it is updated and the mode does not start.
                $script:stUpdateNow = $true
                Assert-That ((Confirm-ModeStart 'Spa') -eq $false -and $script:stStarted -eq 1 -and "$($script:Ui.StatusText.Text)" -eq 'Updating to 99.1') 'It was not updated'
                $script:UpdateDownload = $null
                # No installer with it: the page opens and the mode starts.
                $script:Update = $null
                Save-KnownUpdate (New-Known '99.2' $false)
                Assert-That ((Confirm-ModeStart 'Spa') -eq $true -and $script:stStarted -eq 2) 'Without an installer the mode has to start'
                $script:stUpdateNow = $false
                # Updated by hand meanwhile, damaged, from somewhere else, or updates turned off: no question.
                foreach ($bad in (New-Known $AppVersion), (New-Known '1.0'), 'not json') {
                    $script:Update = $null
                    $before = $script:stUpdateAsked.Count
                    Save-KnownUpdate $bad
                    Assert-That ((Confirm-ModeStart 'Spa') -eq $true -and $script:stUpdateAsked.Count -eq $before -and -not (Test-Path -LiteralPath $file)) "It asked for: $bad"
                }
                Save-KnownUpdate ((New-Known '99.3').Replace("$AppRepo", 'someone/else'))
                Assert-That (-not (Read-KnownUpdate).Setup) 'It takes an installer from somewhere else'
                Save-KnownUpdate (New-Known '99.4')
                $script:CheckUpdates = $false
                Assert-That ((Confirm-ModeStart 'Spa') -eq $true -and $null -eq (Read-KnownUpdate)) 'It asks although checking for updates is off'
                $script:CheckUpdates = $true
                # GitHub says there is none any more.
                $script:UpdateTask = New-Object PSObject -Property @{ IsCompleted = $true; IsFaulted = $false; IsCanceled = $false; Result = (New-Known $AppVersion) }
                Complete-UpdateCheck
                Assert-That (-not (Test-Path -LiteralPath $file)) 'An old one was kept'
                # Found while the mode was starting: it asks when that is done, once, and never in front of a sim.
                $script:Update = $null
                Assert-That (Confirm-AfterStart 'VR') 'Without an update the window has to close'
                $simStart = $Screens['VR'].SimStart
                try {
                    $Screens['VR'].SimStart = $false
                    foreach ($try in @('99.5', $false, $false, $true, 1), @('99.6', $true, $false, $false, 1), @('99.7', $true, $true, $false, 0)) {
                        $script:Update = Get-UpdateInfo (New-Known $try[0]) $AppVersion
                        $script:stUpdateNow = $try[1]
                        $Screens['VR'].SimStart = $try[2]
                        $script:stUpdateAsked = @()
                        $script:stStarted = 0
                        $script:UpdateDownload = $null
                        Assert-That ((Confirm-AfterStart 'VR') -eq $try[3] -and $script:stUpdateAsked.Count -eq $try[4]) "$($try -join ' '): $($script:stUpdateAsked -join ', ')"
                        Assert-That ($script:stStarted -eq [int]($try[1] -and -not $try[2])) "$($try -join ' '): started $($script:stStarted)"
                        Assert-That ((Confirm-AfterStart 'VR') -and $script:stUpdateAsked.Count -eq $try[4]) "$($try -join ' '): it asks twice"
                    }
                    $script:Update = Get-UpdateInfo (New-Known '99.8' $false) $AppVersion
                    $Screens['VR'].SimStart = $false
                    $script:UpdateDownload = $null
                    Assert-That (Confirm-AfterStart 'VR') 'With the download page the window can close'
                    $script:Update = Get-UpdateInfo (New-Known '99.9') $AppVersion
                    & {
                        function Get-RunningGame { return @{ ProcessName = 'x' } }
                        $script:stUpdateAsked = @()
                        Assert-That (-not (Confirm-AfterStart '') -and -not $script:stUpdateAsked.Count) 'It asks in front of a game'
                    }
                } finally { $Screens['VR'].SimStart = $simStart; $script:stUpdateNow = $false; $script:UpdateDownload = $null; $script:Update = $null }
                # The box itself: everything fits, also with the longest name, and it closes by itself.
                foreach ($kind in $true, $false) {
                    $info = Get-UpdateInfo (New-Known '99.1' $kind) $AppVersion
                    $box = New-UpdateAsk $info 'WWWWWWWWWWWWWWWWWWWWWW' 2
                    $box.Show(); $box.UpdateLayout(); Update-Ui
                    $cut = @(Get-CutText $box.Content)
                    Assert-That (-not $cut.Count) "Cut off: $($cut -join ' ; ')"
                    Assert-That ($box.FindName('Left').Text -match 'in 2 seconds') "$($box.FindName('Left').Text)"
                    Update-UpdateAsk $box
                    Assert-That ($box.FindName('Left').Text -match 'in 1 second\.') "$($box.FindName('Left').Text)"
                    Update-UpdateAsk $box
                    Assert-That (-not $box.IsVisible -and -not $box.Tag.Now) 'It does not go on by itself'
                }
                foreach ($kind in $true, $false) {
                    $box = New-UpdateAsk (Get-UpdateInfo (New-Known '99.1' $kind) $AppVersion) '' 1
                    $box.Show(); $box.UpdateLayout(); Update-Ui
                    $cut = @(Get-CutText $box.Content)
                    Assert-That (-not $cut.Count -and $box.FindName('Left').Text -eq 'No answer? Then this closes in 1 second.' -and $box.FindName('LaterText').Text -eq 'Later' -and $box.FindName('What').Text -notmatch 'start|  ') "Afterwards: $($cut -join ' ; ') $($box.FindName('What').Text) $($box.FindName('Left').Text)"
                    $box.Close()
                }
                $box = New-UpdateAsk $info 'Spa'
                $box.Show(); Update-Ui
                Invoke-Click $box.FindName('NowButton')
                Assert-That (-not $box.IsVisible -and $box.Tag.Now) 'Update now does nothing'
            } finally {
                $script:stUpdateNow = $false
                $script:UpdateTask = $null
                $script:UpdateDownload = $null
                $script:Update = $null
                $script:Ui.UpdateButton.Visibility = 'Collapsed'
                $script:UpdateTimer.Stop()
                Remove-Item -LiteralPath $file, (Join-Path $SettingsDir 'update-seen.txt') -Force -ErrorAction SilentlyContinue
            }
        }

        Invoke-Case 'The new version button shows, and shortcuts stay open for it only once' {
            Assert-That ($script:Ui.UpdateButton.Visibility -eq 'Collapsed') 'The button shows with no new version'
            Assert-That (-not (Test-NewNotice)) 'A notice with no new version'
            try {
                Show-Update @{ Version = '3.1'; Link = "https://github.com/$AppRepo/releases/latest" }
                Assert-That ($script:Ui.UpdateButton.Visibility -eq 'Visible') 'The button is hidden'
                Assert-That ($script:Ui.UpdateButton.Content -like '*3.1*Download*') "Button: $($script:Ui.UpdateButton.Content)"
                Assert-That (Test-NewNotice) 'The first shortcut run should stay open'
                Assert-That (-not (Test-NewNotice)) 'Later shortcut runs should close as usual'
                $script:stOpened = ''
                function Start-Process($FilePath) { $script:stOpened = $FilePath }
                Invoke-Click $script:Ui.UpdateButton
                Assert-That ($script:stOpened -ceq "https://github.com/$AppRepo/releases/latest") "Opened: $($script:stOpened)"
                $script:Ui.HomePage.Visibility = 'Visible'
                Save-Picture (Join-Path $stResults 'new-version.png')
            } finally {
                $script:Update = $null
                $script:Ui.UpdateButton.Visibility = 'Collapsed'
            }
        }

        Invoke-Case 'Your own modes: made, copied, moved, renamed, saved, read back and deleted' {
            Remove-Item -LiteralPath $SettingsFile -Force -ErrorAction SilentlyContinue
            Clear-Settings
            $Apps.Clear()
            $script:AppOrder = @()
            Open-Setup
            $script:Ui.AppList.Children.Clear()
            foreach ($key in 'SteamVR', 'SimHub', 'OBS') { Add-AppRow $key (New-AppEntry $key $stDummy) }
            Select-NoScreenChange
            $script:Ui.AppList.Children[2].FindName('Open').IsChecked = $true
            Assert-That ($script:Ui.ModeTabs.Children.Count -eq 3) "Tabs: $($script:Ui.ModeTabs.Children.Count)"
            # The last tab makes a new one.
            Invoke-Click $script:Ui.ModeTabs.Children[2]
            $new = $script:SetupMode
            Assert-That ($new -match '^m[0-9a-f]{7}$' -and $script:DraftOrder.Count -eq 3) "New mode: $new"
            Assert-That ($script:Ui.ModeNameBox.Text -eq 'New mode' -and -not $script:Ui.HeadsetBox.IsChecked) 'A new mode starts wrong'
            Assert-That (-not $script:Ui.AppList.Children[0].FindName('Open').IsChecked) 'SteamVR opens in a mode without a headset'
            Assert-That $script:Ui.AppList.Children[1].FindName('Open').IsChecked 'SimHub does not open in a new mode'
            # Start minimized is each mode's own: one app in the tray here, on the taskbar or as usual there.
            $sim = $script:Ui.AppList.Children[1]
            Select-Choice $sim.FindName('Min') 'tray' 'Tray'
            Invoke-Click $script:Ui.ModeTabs.Children[0]
            Assert-That ((Get-Choice $sim.FindName('Min')) -eq '') 'Start minimized went to another mode too'
            Select-Choice $sim.FindName('Min') 'taskbar' 'Taskbar'
            Invoke-Click $script:Ui.ModeTabs.Children[2]
            Assert-That ($script:SetupMode -eq $new -and (Get-Choice $sim.FindName('Min')) -eq 'tray') 'Start minimized was lost between modes'
            $script:Ui.ModeNameBox.Text = '  League   Night '
            Update-Ui
            Assert-That ($script:Ui.ScreenTitle.Text -eq 'Screen settings for League   Night') "Title: $($script:Ui.ScreenTitle.Text)"
            Assert-That ($script:Ui.ModeTabs.Children[2].Content -eq 'League   Night') "Tab: $($script:Ui.ModeTabs.Children[2].Content)"
            Invoke-Click @($script:Ui.IconList.Children | Where-Object { $_.Uid -eq 'flag' })[0]
            $script:Ui.ModeSim.SelectedIndex = [Array]::IndexOf([string[]]@($script:Ui.ModeSim.Tag), 'LMU')
            $script:Ui.AppList.Children[2].FindName('Open').IsChecked = $false
            $script:Ui.QuietAuto.IsChecked = $true
            Save-Picture (Join-Path $stResults 'new-mode.png')
            # A copy starts the same, next to it, with a name of its own.
            Invoke-Click $script:Ui.CopyModeButton
            $copy = $script:SetupMode
            Assert-That ($script:Ui.ModeNameBox.Text -eq 'League Night 2') "Copy: $($script:Ui.ModeNameBox.Text)"
            Assert-That ((Get-Choice $script:Ui.ModeSim) -eq 'LMU' -and $script:Drafts[$copy].Icon -eq 'flag') 'The copy is not the same'
            Assert-That (-not $script:Ui.AppList.Children[2].FindName('Open').IsChecked) 'The copy opens other apps'
            Invoke-Click @($script:Ui.IconList.Children | Where-Object { $_.Uid -eq 'headset' })[0]
            Assert-That $script:Ui.HeadsetBox.IsChecked 'Picking the headset did not make it a VR mode'
            # Two of the same name.
            $script:Ui.ModeNameBox.Text = 'league night'
            Invoke-Click $script:Ui.MoveUpButton
            Assert-That (($script:DraftOrder -join ',') -eq "VR,Monitor,$copy,$new") "Order: $($script:DraftOrder -join ',')"
            Invoke-Click $script:Ui.OptionsButton
            Assert-That ($script:Ui.OptionsPage.Visibility -eq 'Visible' -and $script:Ui.NormalPick.Items.Count -eq 6) 'Options does not list the modes'
            Save-Picture (Join-Path $stResults 'options.png')
            $script:Ui.NormalPick.SelectedIndex = 4
            Invoke-Click $script:Ui.OptionsDoneButton
            Invoke-Click $script:Ui.SaveButton
            Assert-That (($ModeNames -join ',') -eq "VR,Monitor,$copy,$new") "Saved: $($ModeNames -join ',')"
            Assert-That ($Screens[$copy].Name -eq 'league night' -and $Screens[$new].Name -eq 'League Night 2') "Names: $($Screens[$copy].Name), $($Screens[$new].Name)"
            Assert-That ($Screens[$copy].Headset -and -not $Screens[$new].Headset -and $Screens[$new].Icon -eq 'flag' -and $Screens[$new].Sim -eq 'LMU' -and $Screens[$new].Quiet -and $Screens[$copy].Quiet -and -not $Screens['VR'].Quiet) 'Choices were lost'
            Assert-That ($Apps['SimHub'].On[$new] -and -not $Apps['OBS'].On[$new] -and $Apps['OBS'].On['VR']) 'Apps were lost'
            $minimized = $Apps['SimHub'].Min
            Assert-That ($minimized['VR'] -eq 'taskbar' -and $minimized['Monitor'] -eq '' -and $minimized[$new] -eq 'tray' -and $minimized[$copy] -eq 'tray') "Start minimized: $(@($minimized.Keys | ForEach-Object { "$_=$($minimized[$_])" }) -join ', ')"
            foreach ($try in @('VR', $true, $false), @($new, $true, $true), @('Monitor', $false, $true)) {
                Set-ModeMinimize 'SimHub' $try[0]
                Assert-That ($Apps['SimHub'].Minimized -eq $try[1] -and (-not $try[1] -or (Test-ToTray 'SimHub') -eq $try[2])) "In $($try[0]) it starts wrong"
            }
            Assert-That ((Get-NormalMode) -eq $new) "Normal screen: $(Get-NormalMode)"
            Assert-That ((Find-Mode 'LEAGUE NIGHT 2') -eq $new -and (Find-Mode $copy) -eq $copy -and (Find-Mode 'nothing') -eq '') 'Modes are not found by name or ID'
            # The main screen has a button for each, in that order.
            Assert-That ((@($script:Ui.ModeList.Children | ForEach-Object { $_.Uid }) -join ',') -eq ($ModeNames -join ',')) 'The main screen shows other modes'
            # Version 4 can still read the two it knows, and which apps they open.
            $saved = Get-Content -LiteralPath $SettingsFile -Raw -Encoding UTF8 | ConvertFrom-Json
            $obs = @($saved.apps | Where-Object { $_.key -eq 'OBS' })[0]
            Assert-That ($saved.modes.VR -and $saved.modes.Monitor -and $obs.vr -and $obs.monitor -eq $false -and $saved.version -eq 4) 'An older version could not read these settings'
            # Cancel keeps nothing.
            Open-Setup
            Invoke-Click $script:Ui.ModeTabs.Children[0]
            Invoke-Click $script:Ui.DeleteModeButton
            Assert-That ($script:DraftOrder.Count -eq 3) 'Delete did nothing'
            Invoke-Click $script:Ui.CancelButton
            Assert-That ($ModeNames.Count -eq 4 -and $script:Ui.ModeList.Children.Count -eq 4) 'Cancel still deleted a mode'
            # Deleting the one in use, and all but one.
            Set-LastMode $new
            Open-Setup
            Assert-That ($script:SetupMode -eq $new) 'Setup did not open on the mode in use'
            foreach ($i in 1..3) { Invoke-Click $script:Ui.DeleteModeButton }
            Assert-That ($script:DraftOrder.Count -eq 1 -and -not $script:Ui.DeleteModeButton.IsEnabled) 'The last mode can be deleted'
            Invoke-Click $script:Ui.SaveButton
            Assert-That ($ModeNames.Count -eq 1 -and (Get-LastMode) -eq '') "Left: $($ModeNames -join ','), in use: $(Get-LastMode)"
            # No more than fits.
            Open-Setup
            foreach ($i in 1..20) { Add-ModeDraft }
            Assert-That ($script:DraftOrder.Count -eq $MaxModes -and -not $script:Ui.CopyModeButton.IsEnabled) "Modes: $($script:DraftOrder.Count)"
            Assert-That (@($script:Ui.ModeTabs.Children | Where-Object { $_.Uid -eq '+' }).Count -eq 0) 'A new one is still offered'
            $script:Window.UpdateLayout()
            Update-Ui
            Assert-That ($script:Ui.AppScroll.ActualHeight -ge 60) 'The most modes leave no room for the apps'
            Save-Picture (Join-Path $stResults 'most-modes-setup.png')
            # The most there can be in Setup, in the shortest window.
            $keepExtra = $script:Extra
            foreach ($id in $script:DraftOrder) { $script:Drafts[$id].Name = 'WWWWWWWWWW WWWWWWWWWWW' }
            Build-ModeTabs
            $script:ScreenList = @(New-FakeScreens 4)
            $script:MultiScreen = $true
            Show-ModeDraft $script:DraftOrder[-1]
            Set-WindowShape $script:Scale $MinExtra.Setup
            $script:Window.UpdateLayout()
            Update-Ui
            Save-Picture (Join-Path $stResults 'most-modes-short.png')
            Assert-That ($script:Ui.AppScroll.ActualHeight -ge 30) "Room for the apps: $($script:Ui.AppScroll.ActualHeight)"
            Assert-That ($script:Ui.Surface.ActualHeight * $script:Scale -le $script:Window.Height + 1) "Setup needs $($script:Ui.Surface.ActualHeight), the window has $($script:Window.Height)"
            Assert-That ($script:Ui.TabScroll.VerticalOffset -gt 0) 'The mode picked is not in view'
            Set-WindowShape $script:Scale $keepExtra
            $script:MultiScreen = $false
            Invoke-Click $script:Ui.SaveButton
            Assert-That ($script:Ui.NewCard.Visibility -eq 'Collapsed') 'New mode is still on the main screen'
            Save-Picture (Join-Path $stResults 'most-modes.png')
            Reset-Screens
            Remove-Item -LiteralPath $SettingsFile -Force
            Clear-Settings
            Update-Cards
        }

        Invoke-Case 'Race Mode inside VR: the picture, the mouse, and leaving no trace without SteamVR' {
            Assert-That ((Get-FileHash -LiteralPath $VrDll -Algorithm SHA256).Hash -eq '5D2AB20DB40A68D5042AE52B1CAAEABE55E9DF09FFE9445AE07E1A3969EF7135') 'openvr_api.dll is not the one from Valve'
            Start-VrPanel
            Assert-That (-not $script:VrOn -and $script:Ui.StatusText.Text -like 'SteamVR is not running*') "It says: $($script:Ui.StatusText.Text)"
            Add-Type -TypeDefinition $VrCode -ReferencedAssemblies 'System.Drawing', 'WindowsBase', 'PresentationCore'
            # Straight ahead, and turned a quarter to the left.
            $place = [RaceVr]::GetPlace([single[]](1, 0, 0, 0, 0, 1, 0, 1.2, 0, 0, 1, 0), $true, 1.2, 0.1)
            Assert-That ([math]::Abs($place[11] + 1.2) -lt 0.001 -and [math]::Abs($place[7] - 1.1) -lt 0.001 -and $place[0] -eq 1) "Ahead: $($place -join ' ')"
            $place = [RaceVr]::GetPlace([single[]](0, 0, 1, 0.5, 0, 1, 0, 1.2, -1, 0, 0, 0.3), $true, 1.2, 0.1)
            Assert-That ([math]::Abs($place[3] + 0.7) -lt 0.001 -and $place[2] -eq 1) "Left: $($place -join ' ')"
            $script:Window.Topmost = $true
            $script:Ui.StatusText.Text = 'Pick a mode'
            Update-Ui
            Wait-Seconds 1
            try {
                $size = [RaceVr]::Take((Get-WindowHandle), 1400)
                Assert-That $size 'No picture was taken'
                $file = Join-Path $stResults 'in-vr.png'
                [RaceVr]::Save($file)
                $picture = [System.Drawing.Bitmap]::FromFile($file)
                try {
                    $seen = @{}
                    for ($x = 20; $x -lt $picture.Width; $x += 23) { for ($y = 20; $y -lt $picture.Height; $y += 19) { $seen[$picture.GetPixel($x, $y).ToArgb()] = $true } }
                    Assert-That ($picture.Width -ge 500 -and $seen.Count -ge 5) "The picture is empty: $($picture.Width) x $($picture.Height), $($seen.Count) colors"
                    # The mouse goes where a controller points: the middle of the panel is the middle of the window.
                    [RaceVr]::Point($picture.Width / 2, $picture.Height / 2)
                    $mouse = [System.Windows.Forms.Cursor]::Position
                    $middle = $script:Window.PointToScreen((New-Object System.Windows.Point(($script:Window.ActualWidth / 2), ($script:Window.ActualHeight / 2))))
                    Assert-That ([math]::Abs($mouse.X - $middle.X) -le 3 -and [math]::Abs($mouse.Y - $middle.Y) -le 3) "Mouse: $mouse, middle: $middle"
                } finally { $picture.Dispose() }
                Assert-That ([RaceVr]::Take((Get-WindowHandle), 1400)) 'The mouse pointer is not in the picture'
                # Through the graphics card. The test PC has none, so Windows stands in for it.
                Assert-That ([RaceVr]::MakeTextureNow(0, 5)) 'No picture on the graphics card'
                foreach ($i in 1..50) { [void][RaceVr]::Take((Get-WindowHandle), 1400); [RaceVr]::FillTextureNow() }
                $clock = [Diagnostics.Stopwatch]::StartNew()
                foreach ($i in 1..20) { [void][RaceVr]::Take((Get-WindowHandle), 1400) }
                Write-Report "      One picture takes $([math]::Round($clock.Elapsed.TotalMilliseconds / 20, 1)) ms" 'DarkGray'
            } finally { [RaceVr]::Close(); $script:Window.Topmost = $false }
            $problem = [RaceVr]::Open($VrDll, 1.1)
            Assert-That $problem 'A panel without SteamVR?'
            Write-Report "      Without SteamVR it says: $problem" 'DarkGray'
            # Asked for twice: the second one closes the first and does not open.
            $VrSignalName = 'RaceModeInVR-test'
            $first = Test-VrSecond
            $signal = $script:VrSignal
            $second = Test-VrSecond
            Assert-That (-not $first -and $second -and $signal.WaitOne(0)) "First: $first, second: $second"
            $signal.Dispose()
            # The shortcut's keys: given back, and noticed when Windows only brings the window forward.
            [RaceVr]::Watch((Get-WindowHandle))
            Assert-That (-not [RaceVr]::Again) 'It was asked for before it was'
            Add-Type -Namespace RaceTest -Name Keys -MemberDefinition '[DllImport("user32.dll")] public static extern IntPtr SendMessage(IntPtr window, int message, IntPtr a, IntPtr b);'
            [void][RaceTest.Keys]::SendMessage((Get-WindowHandle), 0x112, [IntPtr]0xF150, [IntPtr]::Zero)
            Assert-That ([RaceVr]::Again) 'The keys were not noticed'
            [RaceVr]::Again = $false
            # The keys: what can be picked, and what is said about the rest.
            foreach ($try in @('V', 1, 1, 0, 'CTRL+ALT+V'), @('V', 1, 0, 0, ''), @('V', 0, 0, 0, ''), @('D7', 0, 1, 1, 'ALT+SHIFT+7'), @('F5', 0, 0, 0, ''), @('F5', 1, 0, 0, 'CTRL+F5'), @('F13', 0, 0, 0, 'F13'), @('F24', 0, 0, 1, 'SHIFT+F24'), @('Space', 1, 1, 0, ''), @('OemPlus', 1, 1, 0, '')) {
                $got = Get-KeyChoice $try[0] $try[1] $try[2] $try[3]
                Assert-That ($got -ceq $try[4]) "$($try -join ' ') gave '$got'"
                if ($got) { Assert-That (Test-Keys $got) "$got would not be read back" }
            }
            Open-Setup
            Invoke-Click $script:Ui.OptionsButton
            Assert-That ($script:Ui.VrKeyButton.Content -eq 'Ctrl + Alt + V') "The button says $($script:Ui.VrKeyButton.Content)"
            Invoke-Click $script:Ui.VrKeyButton
            Assert-That ($script:VrKeyWait) 'It does not wait for keys'
            Set-VrKeyPress 'LeftCtrl' $true $false $false
            Set-VrKeyPress 'Q' $true $false $false
            Assert-That ($script:VrKeyWait -and $script:VrKeyDraft -eq 'CTRL+ALT+V') 'Keys that cannot work were taken'
            Save-Picture (Join-Path $stResults 'keys.png')
            Set-VrKeyPress 'F13' $false $false $false
            Assert-That ($script:Ui.VrKeyButton.Content -eq 'F13' -and -not $script:VrKeyWait) "The button says $($script:Ui.VrKeyButton.Content)"
            Invoke-Click $script:Ui.OptionsDoneButton
            & { function Update-VrKeys { $script:stKeys = $script:VrKey }; $script:stKeys = ''; Invoke-Click $script:Ui.SaveButton }
            Assert-That ($script:VrKey -eq 'F13' -and $script:stKeys -eq 'F13' -and (Get-Content -LiteralPath $SettingsFile -Raw | ConvertFrom-Json).vrKey -eq 'F13') "Saved: $($script:VrKey)"
            Remove-Item -LiteralPath $SettingsFile -Force
            Clear-Settings
            Update-Cards
            # A job runs as usual when the panel is not there.
            $script:stRan = 0
            Invoke-VrJob { $script:stRan++ }
            Assert-That ($script:stRan -eq 1 -and $script:Window.IsVisible) 'A job did not run once'
        }

        Invoke-Case 'A mode you make gets a desktop icon, which follows its name and goes with it' {
            $shell = New-Object -ComObject WScript.Shell
            $desk, $pins, $null = @(Get-ShortcutPlaces)
            Get-ChildItem -LiteralPath $desk, $pins -File | Remove-Item -Force
            function Get-Names { @(Get-ChildItem -LiteralPath $desk -Filter '*.lnk' | ForEach-Object { $_.BaseName } | Sort-Object) -join ', ' }
            try {
                Remove-Item -LiteralPath $SettingsFile -Force -ErrorAction SilentlyContinue
                Clear-Settings
                Open-Setup
                $script:Ui.AppList.Children.Clear()
                Select-NoScreenChange
                Invoke-Click $script:Ui.SaveButton
                Assert-That ((Get-Names) -eq '') "Icons nobody asked for: $(Get-Names)"
                Open-Setup
                Add-ModeDraft
                $id = $script:SetupMode
                $script:Ui.ModeNameBox.Text = 'Spa: 24h / wet?'
                Invoke-Click @($script:Ui.IconList.Children | Where-Object { $_.Uid -eq 'trophy' })[0]
                Invoke-Click $script:Ui.SaveButton
                Assert-That ((Get-Names) -eq 'Spa 24h wet') "Icons: $(Get-Names)"
                $link = $shell.CreateShortcut((Join-Path $desk 'Spa 24h wet.lnk'))
                Assert-That ("$($link.Arguments)" -like "*-Run $id" -and $link.IconLocation -like "*Mode trophy $IconTag.ico,0") "It runs $($link.Arguments), icon $($link.IconLocation)"
                # The button on the main screen makes them all, without a second one of what is there.
                New-DesktopShortcut
                Assert-That (@(Get-ChildItem -LiteralPath $desk).Count -eq 8) "Icons: $(Get-Names)"
                foreach ($pair in @('Race Mode', ''), @('VR Gaming', 'VR'), @('Monitor Gaming', 'Monitor'), @('Race Mode in VR', 'InVR'), @('Quiet PC', 'Quiet'), @('Back to normal screen', 'Screen'), @('Close All Apps', 'Close')) {
                    $link = $shell.CreateShortcut((Join-Path $desk "$($pair[0]).lnk"))
                    Assert-That ((Get-ShortcutRun $link) -ceq $pair[1]) "$($pair[0]) runs '$(Get-ShortcutRun $link)'"
                    Assert-That (Test-Path -LiteralPath ($link.IconLocation -replace ',0$', '')) "$($pair[0]) has no picture"
                }
                $vrLink = Join-Path $desk 'Race Mode in VR.lnk'
                # Every kind of key goes into the file and stays a working shortcut.
                foreach ($keys in 'CTRL+ALT+K', 'F13', 'CTRL+F24', 'CTRL+ALT+SHIFT+7', '', 'CTRL+ALT+V') {
                    Set-ShortcutKeys $shell $vrLink $keys
                    Assert-That ((Get-FileKeyCode $vrLink) -eq (Get-KeyCode $keys) -and (Get-ShortcutRun $shell.CreateShortcut($vrLink)) -eq 'InVR') "Keys '$keys' became $(Get-FileKeyCode $vrLink)"
                }
                Assert-That ($shell.CreateShortcut((Join-Path $desk 'Race Mode in VR.lnk')).Hotkey -eq 'Alt+Ctrl+V') "Keys: $($shell.CreateShortcut((Join-Path $desk 'Race Mode in VR.lnk')).Hotkey)"
                # One pinned to the taskbar, one renamed by hand.
                Copy-Item -LiteralPath (Join-Path $desk 'Spa 24h wet.lnk') -Destination (Join-Path $pins 'Spa 24h wet.lnk')
                Move-Item -LiteralPath (Join-Path $desk 'VR Gaming.lnk') -Destination (Join-Path $desk 'My headset.lnk')
                Open-Setup
                Invoke-Click @($script:Ui.ModeTabs.Children | Where-Object { $_.Uid -eq $id })[0]
                $script:Ui.ModeNameBox.Text = 'Race Mode'
                Invoke-Click @($script:Ui.IconList.Children | Where-Object { $_.Uid -eq 'moon' })[0]
                Invoke-Click @($script:Ui.ModeTabs.Children | Where-Object { $_.Uid -eq 'VR' })[0]
                $script:Ui.ModeNameBox.Text = 'iRacing VR'
                Invoke-Click $script:Ui.SaveButton
                Assert-That ((Get-Names) -eq 'Back to normal screen, Close All Apps, Monitor Gaming, My headset, Quiet PC, Race Mode, Race Mode (2), Race Mode in VR') "After renaming: $(Get-Names)"
                Assert-That ((Get-ShortcutRun $shell.CreateShortcut((Join-Path $desk 'Race Mode.lnk'))) -ceq '') 'The icon that opens Race Mode was replaced'
                Assert-That ($shell.CreateShortcut((Join-Path $pins 'Spa 24h wet.lnk')).IconLocation -like '*Mode moon*') 'The pinned one did not get the new picture'
                # Deleting the mode.
                Open-Setup
                Invoke-Click @($script:Ui.ModeTabs.Children | Where-Object { $_.Uid -eq $id })[0]
                Invoke-Click $script:Ui.DeleteModeButton
                Invoke-Click $script:Ui.SaveButton
                Assert-That ((Get-Names) -eq 'Back to normal screen, Close All Apps, Monitor Gaming, My headset, Quiet PC, Race Mode, Race Mode in VR') "After deleting: $(Get-Names)"
                # An icon of your own with the same name is never touched, nor deleted with the mode.
                Get-ChildItem -LiteralPath $desk, $pins -File | Remove-Item -Force
                $mine = $shell.CreateShortcut((Join-Path $desk 'Discord.lnk'))
                $mine.TargetPath = Join-Path $env:SystemRoot 'notepad.exe'
                $mine.Save()
                $made = $shell.CreateShortcut((Join-Path $desk 'My own.lnk'))
                $start = Get-StartCommand '-Run "Monitor Gaming"'
                $made.TargetPath = $start.File
                $made.Arguments = $start.Arguments
                $made.Save()
                Open-Setup
                Add-ModeDraft
                $one = $script:SetupMode
                $script:Ui.ModeNameBox.Text = 'Discord'
                Add-ModeDraft
                $two = $script:SetupMode
                $script:Ui.ModeNameBox.Text = 'Practice'
                Invoke-Click $script:Ui.SaveButton
                Assert-That ((Get-Names) -eq 'Discord, Discord (2), My own, Practice') "Beside your own: $(Get-Names)"
                Assert-That ($shell.CreateShortcut((Join-Path $desk 'Discord.lnk')).TargetPath -like '*notepad.exe') 'Your own icon was replaced'
                # Two modes that swap names: each icon goes with its mode.
                Open-Setup
                Invoke-Click @($script:Ui.ModeTabs.Children | Where-Object { $_.Uid -eq $one })[0]
                $script:Ui.ModeNameBox.Text = 'Practice'
                Invoke-Click @($script:Ui.ModeTabs.Children | Where-Object { $_.Uid -eq $two })[0]
                $script:Ui.ModeNameBox.Text = 'Oval'
                Invoke-Click $script:Ui.SaveButton
                Assert-That ((Get-Names) -eq 'Discord, My own, Oval, Practice') "After new names: $(Get-Names)"
                Assert-That ((Get-ShortcutRun $shell.CreateShortcut((Join-Path $desk 'Practice.lnk'))) -eq $one -and (Get-ShortcutRun $shell.CreateShortcut((Join-Path $desk 'Oval.lnk'))) -eq $two) 'The icons do not go with their modes'
                Open-Setup
                foreach ($gone in $one, $two) { Invoke-Click @($script:Ui.ModeTabs.Children | Where-Object { $_.Uid -eq $gone })[0]; Invoke-Click $script:Ui.DeleteModeButton }
                Invoke-Click $script:Ui.SaveButton
                Assert-That ((Get-Names) -eq 'Discord, My own') "What is yours: $(Get-Names)"
                # A name Windows has no file letters for still gets an icon.
                Open-Setup
                Add-ModeDraft
                $script:Ui.ModeNameBox.Text = "$([char]0xD83C)$([char]0xDFC1) Spa $([char]0x4E2D)"
                Invoke-Click $script:Ui.SaveButton
                Assert-That ((Get-Names) -eq 'Discord, My own, Spa') "With an emoji: $(Get-Names)"
            } finally {
                Get-ChildItem -LiteralPath $desk, $pins -File | Remove-Item -Force
                Remove-Item -LiteralPath $SettingsFile, (Join-Path $SettingsDir 'shortcuts.txt') -Force -ErrorAction SilentlyContinue
                Set-PinHelp $false
                Set-HomeView 'Apps'
                Clear-Settings
                Update-Cards
            }
        }

        Invoke-Case 'Icons of the version before get their new names and pictures' {
            $shell = New-Object -ComObject WScript.Shell
            $desk, $pins, $null = @(Get-ShortcutPlaces)
            $power = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
            $script:Configured = $true
            foreach ($pair in @('Race Mode', ''), @('VR Gaming', ' -Run VR'), @('Monitor Gaming', ' -Run Monitor'), @('Switch VR to Monitor', ' -Run Screen'), @('Close All Apps', ' -Run Close')) {
                $link = $shell.CreateShortcut((Join-Path $desk "$($pair[0]).lnk"))
                $link.TargetPath = $power
                $link.Arguments = "-NoProfile -ExecutionPolicy Bypass -STA -WindowStyle Hidden -File `"$stApp`"$($pair[1])"
                $link.IconLocation = "$power,0"
                $link.Save()
            }
            try {
                Assert-That ((Update-Shortcuts) -eq 5) 'Not all five were changed'
                $names = @(Get-ChildItem -LiteralPath $desk -Filter '*.lnk' | ForEach-Object { $_.BaseName } | Sort-Object) -join ', '
                Assert-That ($names -eq 'Back to normal screen, Close All Apps, Monitor Gaming, Race Mode, VR Gaming') "Now: $names"
                foreach ($file in Get-ChildItem -LiteralPath $desk) { Assert-That ($shell.CreateShortcut($file.FullName).IconLocation -like "*$IconTag.ico,0") "$($file.BaseName) has the old picture" }
            } finally {
                Get-ChildItem -LiteralPath $desk, $pins -File | Remove-Item -Force
                Remove-Item -LiteralPath (Join-Path $SettingsDir 'shortcuts.txt') -Force -ErrorAction SilentlyContinue
            }
        }

        Invoke-Case 'Quiet PC: only when you turn it on, and off again by itself' {
            $keepApps = $QuietApps
            $quietExe = Join-Path $stTemp 'quiet\RaceModeQuiet.exe'
            $busyExe = Join-Path $stTemp 'quiet\RaceModeOther.exe'
            [void](New-Item -ItemType Directory -Path (Split-Path -Parent $quietExe) -Force)
            foreach ($file in $quietExe, $busyExe) { Copy-Item -LiteralPath $stDummy -Destination $file -Force }
            function Get-Quiet([string]$Name = 'RaceModeQuiet') { @(Get-Process -Name $Name -ErrorAction SilentlyContinue).Count }
            function Start-Both { foreach ($file in $quietExe, $busyExe) { if (-not (Get-Quiet (Get-ExeName $file))) { Start-Process -FilePath $file } }; Start-Sleep -Milliseconds 1200 }
            try {
                Set-Variable -Name QuietApps -Scope Script -Value ([ordered]@{
                    Good  = @{ Group = 'cloud'; Label = 'Good'; Yes = $true; Names = @('RaceModeQuiet'); Look = @() }
                    Other = @{ Group = 'daily'; Label = 'Other'; Yes = $false; Names = @('RaceModeOther'); Look = @() }
                })
                Remove-Item -LiteralPath (Get-QuietFile), (Get-QuietPickFile) -Force -ErrorAction SilentlyContinue
                Import-QuietPicks
                $script:stDnd = $QuietOff
                $Apps.Clear()
                $script:AppOrder = @()
                Reset-Screens
                $script:Configured = $true
                Set-LastMode ''
                Update-Cards
                Start-Both

                # A mode never turns it on.
                Invoke-Click (Get-ModeCard 'VR')
                Assert-That (-not (Test-QuietOn) -and (Get-Quiet) -eq 1 -and $script:stDnd -eq $QuietOff) 'A mode turned Quiet PC on'

                # The first press only shows what it would do.
                Invoke-Click $script:Ui.QuietCard
                Assert-That ($script:Ui.QuietPage.Visibility -eq 'Visible' -and -not (Test-QuietOn) -and (Get-Quiet) -eq 1) 'The first press did not show the list'
                $rows = @($script:Ui.QuietList.Children | Where-Object { $_.Tag })
                Assert-That ($rows.Count -eq 2 -and $rows[0].FindName('Pick').IsChecked -and -not $rows[1].FindName('Pick').IsChecked) 'The list has the wrong ones switched on'
                Save-Picture (Join-Path $stResults 'quiet.png')
                Invoke-Click $script:Ui.QuietBackButton
                Assert-That ($script:Ui.HomePage.Visibility -eq 'Visible' -and -not $script:QuietChosen -and -not (Test-QuietOn)) 'Cancel kept something'
                Invoke-Click $script:Ui.QuietCard
                Invoke-Click $script:Ui.QuietDoneButton
                Assert-That ((Test-QuietOn) -and (Get-Quiet) -eq 0) "Turn on did not close it: $($script:Ui.LogBox.Text)"
                Assert-That ((Get-Quiet 'RaceModeOther') -eq 1) 'A program that is not recommended was closed'
                Assert-That ($script:stDnd -eq $QuietOn) 'Do Not Disturb was not turned on'
                Assert-That ($script:Ui.QuietCard.Tag -eq 'On' -and $script:Ui.QuietState.Text -eq 'On' -and $script:Ui.StatusDetail.Text -like '*Quiet PC on') "The main screen does not show it: $($script:Ui.StatusDetail.Text)"
                Assert-That ((Get-ItemProperty -LiteralPath $QuietRunOnce).RaceModeQuiet -like '*-Run QuietEnd') 'Windows was not asked to put notifications back'
                Assert-That ($script:Ui.QuietNote.Visibility -eq 'Visible' -and $script:Ui.QuietNote.Text -eq 'Closed by Quiet PC: Good. Pop-ups are off.') "It says: $($script:Ui.QuietNote.Text)"
                Save-Picture (Join-Path $stResults 'quiet-on.png')
                # The list, opened from the main screen while it is on.
                Open-QuietPage
                Assert-That (@($script:Ui.QuietList.Children | Where-Object { $_.Tag -eq 'Good' })[0].FindName('PickNote').Text -like '*Closed now by Quiet PC') 'The list does not say what is closed now'
                Assert-That ($script:Ui.QuietDoneButton.Content -eq 'Done') 'It offers to turn on what is on'
                Invoke-Click $script:Ui.QuietDoneButton
                Assert-That ((Test-QuietOn) -and $script:Ui.HomePage.Visibility -eq 'Visible') 'Done turned it off'

                # Pressing the mode in use again is not a change of mode.
                Invoke-Click (Get-ModeCard 'VR')
                Assert-That (Test-QuietOn) 'Pressing the mode in use turned it off'

                # Each of these ends it, and everything comes back.
                function Assert-Back([string]$Why) {
                    Start-Sleep -Milliseconds 1200
                    Assert-That (-not (Test-QuietOn)) "$Why : still on"
                    Assert-That ((Get-Quiet) -eq 1) "$Why : the program was not opened again"
                    Assert-That ($script:stDnd -eq $QuietOff) "$Why : notifications are still off"
                    Assert-That (-not (Get-ItemProperty -LiteralPath $QuietRunOnce -ErrorAction SilentlyContinue).RaceModeQuiet) "$Why : the request to Windows is still there"
                    Assert-That ($script:Ui.QuietCard.Tag -ne 'On' -and $script:Ui.QuietState.Text -eq 'Off') "$Why : the button is still lit"
                }
                Invoke-Click $script:Ui.QuietCard
                Assert-Back 'Pressing it again'
                Invoke-Click $script:Ui.QuietCard
                Assert-That ((Test-QuietOn) -and (Get-Quiet) -eq 0) 'The second time takes more than one press'
                Invoke-Click (Get-ModeCard 'Monitor')
                Assert-Back 'Changing mode'
                Invoke-Click $script:Ui.QuietCard
                Invoke-Click $script:Ui.CloseCard
                Assert-Back 'Close All Apps'
                Invoke-Click $script:Ui.QuietCard
                & {
                    function Set-RigDisplay($Want) { return $true }
                    function Set-RigScreens([string]$ModeName) { return $true }
                    $Screens['Monitor'].Screen = '640,480,60'
                    Invoke-Click $script:Ui.SwitchCard
                }
                Assert-Back 'Back to normal screen'
                Assert-That ((Get-Quiet 'RaceModeOther') -eq 1) 'The other program was touched'

                # Together with a mode that has it ticked.
                $Screens['Monitor'].Quiet = $true
                Invoke-Click (Get-ModeCard 'VR')
                Assert-That (-not (Test-QuietOn)) 'A mode without the tick turned it on'
                Invoke-Click (Get-ModeCard 'Monitor')
                Assert-That ((Test-QuietOn) -and (Get-Quiet) -eq 0 -and $script:stDnd -eq $QuietOn) 'The mode with the tick did not turn it on'
                Invoke-Click (Get-ModeCard 'VR')
                Assert-Back 'Changing to a mode without the tick'
                Invoke-Click (Get-ModeCard 'Monitor')
                $Screens['VR'].Quiet = $true
                Invoke-Click (Get-ModeCard 'VR')
                Assert-That ((Test-QuietOn) -and (Get-Quiet) -eq 0 -and $script:stDnd -eq $QuietOn) 'Between two modes with the tick it did not stay on'
                $script:stChoice = 'Switch'
                $Screens['VR'].Screen = '800,600,60'
                & {
                    function Set-RigDisplay($Want) { return $true }
                    function Set-RigScreens([string]$ModeName) { return $true }
                    Invoke-Click $script:Ui.CloseCard
                }
                Assert-Back 'Close apps and put my normal screen back'
                $script:stChoice = 'Close'
                # Turned off by hand it stays off, until a mode with the tick is started again.
                Invoke-Click (Get-ModeCard 'Monitor')
                Assert-That (Test-QuietOn) 'It did not come on again with the mode'
                Invoke-Click $script:Ui.QuietCard
                Assert-Back 'Turning it off by hand in a mode with the tick'
                foreach ($id in 'VR', 'Monitor') { $Screens[$id].Quiet = $false; $Screens[$id].Screen = '' }

                # Do Not Disturb you turned on yourself stays on.
                $script:stDnd = $QuietOn
                Invoke-Click $script:Ui.QuietCard
                Invoke-Click $script:Ui.QuietCard
                Assert-That ($script:stDnd -eq $QuietOn) 'Your own Do Not Disturb was turned off'
                $script:stDnd = $QuietOff

                # Windows does not turn Do Not Disturb off: that is written down, and done the next time Race Mode opens.
                Invoke-Click $script:Ui.QuietCard
                Assert-That ($script:stDnd -eq $QuietOn) 'Do Not Disturb did not come on'
                & {
                    function Set-DoNotDisturb([string]$Id) { return $false }
                    Stop-Quiet
                }
                Assert-That (-not (Test-QuietOn) -and (Test-Path -LiteralPath (Get-QuietUndoFile)) -and (Get-ItemProperty -LiteralPath $QuietRunOnce).RaceModeQuiet) 'Nothing was written down for later'
                Repair-Quiet
                Assert-That ($script:stDnd -eq $QuietOff -and -not (Test-Path -LiteralPath (Get-QuietUndoFile)) -and -not (Get-ItemProperty -LiteralPath $QuietRunOnce -ErrorAction SilentlyContinue).RaceModeQuiet) 'It was not done later'
                # A damaged note counts as on, and notifications come back.
                $script:stDnd = $QuietOn
                [System.IO.File]::WriteAllBytes((Get-QuietFile), (New-Object byte[] 200))
                Assert-That ((Read-QuietState).On -and (Read-QuietState).Notify) 'A damaged note was not seen'
                Stop-Quiet
                Assert-That ($script:stDnd -eq $QuietOff -and -not (Test-QuietOn)) 'After a damaged note notifications stayed off'

                # Nothing picked yet: a mode with the tick does not close anything.
                $script:QuietChosen = $false
                Start-ModeQuiet
                Assert-That (-not (Test-QuietOn)) 'A mode closed programs you never saw'
                $script:QuietChosen = $true

                # Your racing apps are left alone, also when Quiet PC knows them.
                Start-Both
                $Apps['my_quiet'] = New-CustomEntry 'Rig' $quietExe
                $script:AppOrder = @('my_quiet')
                Start-Quiet
                Assert-That ((Get-Quiet) -eq 1) 'One of your racing apps was closed'
                Stop-Quiet
                $Apps.Clear()
                $script:AppOrder = @()

                # Switched on by hand, and a program of your own.
                Open-Setup
                Invoke-Click $script:Ui.QuietButton
                $script:Ui.QuietNotify.IsChecked = $false
                foreach ($row in @($script:Ui.QuietList.Children | Where-Object { $_.Tag })) { $row.FindName('Pick').IsChecked = ($row.Tag -eq 'Other') }
                Add-QuietFile $stDummy
                Assert-That (@($script:Ui.QuietList.Children | Where-Object { $_.Tag -like 'own_*' }).Count -eq 1) 'The added program does not show'
                Invoke-Click $script:Ui.QuietDoneButton
                Assert-That ($script:Ui.SetupPage.Visibility -eq 'Visible' -and -not (Test-QuietOn)) 'Done did not go back to Setup'
                Invoke-Click $script:Ui.CancelButton
                Import-QuietPicks
                Assert-That ($script:QuietChosen -and -not $script:QuietNotify -and $script:QuietPicks['Other'] -and -not $script:QuietPicks['Good'] -and @($script:QuietOwn).Count -eq 1) 'The choices were lost'
                Switch-Quiet
                Assert-That ((Get-Quiet) -eq 1 -and (Get-Quiet 'RaceModeOther') -eq 0 -and $script:stDnd -eq $QuietOff) 'The choices were not followed'
                Switch-Quiet
                Start-Sleep -Milliseconds 1200
                Assert-That ((Get-Quiet 'RaceModeOther') -eq 1) 'It was not opened again'

                # The PC was switched off with it on.
                $script:stDnd = $QuietOn
                Save-QuietState @{ On = $true; Notify = $true; Apps = @() }
                Repair-Quiet
                Assert-That (Test-QuietOn) 'It ended while you are still signed in'
                $old = Get-Content -LiteralPath (Get-QuietFile) -Raw
                Set-Content -LiteralPath (Get-QuietFile) -Value ($old -replace '"when":\s*"\d+"', "`"when`": `"$((Get-SignInTime).ToUniversalTime().AddMinutes(-5).Ticks)`"")
                Repair-Quiet
                Assert-That (-not (Test-QuietOn) -and $script:stDnd -eq $QuietOff) 'Notifications stayed off after the PC was switched off'
                # A damaged file.
                Set-Content -LiteralPath (Get-QuietFile) -Value '{ not json'
                Stop-Quiet
                Assert-That (-not (Test-QuietOn)) 'A damaged file keeps it on'
            } finally {
                Set-Variable -Name QuietApps -Scope Script -Value $keepApps
                foreach ($name in 'RaceModeQuiet', 'RaceModeOther', 'RaceModeDummy') { Stop-Dummy $name }
                Remove-Item -LiteralPath (Get-QuietFile), (Get-QuietPickFile) -Force -ErrorAction SilentlyContinue
                Import-QuietPicks
                $script:stDnd = $QuietOff
                $script:stChoice = 'Close'
                Reset-Screens
                Set-LastMode ''
                Update-Cards
                $script:Problems = 0
            }
        }

        Invoke-Case 'What Quiet PC recommends is safe' {
            $safe = 'OneDrive', 'GoogleDrive', 'Dropbox', 'iCloud', 'Epic', 'Ubisoft', 'GOG', 'BattleNet', 'Xbox', 'Teams', 'Slack', 'WhatsApp', 'PhoneLink', 'WallpaperEngine', 'Lively'
            $got = @($QuietApps.Keys | Where-Object { $QuietApps[$_].Yes })
            Assert-That (($got -join ',') -eq ($safe -join ',')) "Recommended: $($got -join ', ')"
            foreach ($key in $QuietApps.Keys) {
                $item = $QuietApps[$key]
                Assert-That ($QuietGroups.Contains($item.Group) -and $item.Label -and @($item.Names).Count) "$key is incomplete"
                foreach ($name in $BlockedNames + $GameProcesses + 'steam', 'steamwebhelper', 'vrserver', 'vrmonitor', 'SimHubWPF', 'CrewChiefV4', 'obs64', 'svchost', 'explorer', 'msedgewebview2') {
                    Assert-That (-not (Test-NameMatch $name $item.Names)) "$key would close $name"
                }
            }
        }

        Invoke-Case 'While a game runs, one app can be started but not closed' {
            $Apps.Clear()
            $Apps['my_dummy'] = New-CustomEntry 'Dummy' $stDummy
            $script:AppOrder = @('my_dummy')
            Reset-Screens
            $script:Configured = $true
            $script:stDone = @()
            function Get-RunningGame { New-Object PSObject -Property @{ ProcessName = 'acs' } }
            function Stop-AppList($List) { $script:stDone += 'close' }
            function Open-RigApps($Keys, $Targets, $ModeName) { $script:stDone += 'open' }
            try {
                Invoke-SingleApp 'my_dummy' 'Close'
                Invoke-SingleApp 'my_dummy' 'Restart'
                Assert-That ($script:stDone.Count -eq 0) "It did: $($script:stDone -join ', ')"
                Invoke-SingleApp 'my_dummy' 'Start'
                Assert-That (($script:stDone -join ',') -eq 'open') "It did: $($script:stDone -join ', ')"
            } finally { $script:Problems = 0 }
        }

        Invoke-Case 'SteamVR is asked to close before Steam is force closed' {
            $Apps.Clear()
            $Apps['Steam'] = New-AppEntry 'Steam' ''
            $Apps['my_dummy'] = New-CustomEntry 'Dummy' $stDummy
            $script:AppOrder = @('Steam', 'my_dummy')
            $script:stOrder = @()
            $script:stLeft = $true
            function Close-SteamVr { $script:stOrder += 'ask' }
            function Get-RigProcesses { if ($script:stLeft) { New-Object PSObject -Property @{ ProcessName = 'steam'; Id = 999999 } } }
            function Get-Process { }
            function Stop-Process { $script:stOrder += 'force'; $script:stLeft = $false }
            function Wait-Seconds { }
            try {
                Stop-AppList @('Steam')
                Assert-That (($script:stOrder -join ',') -eq 'ask,force') "Order was: $($script:stOrder -join ', ')"
                $script:stOrder = @()
                $script:stLeft = $true
                Stop-AppList @('my_dummy')
                Assert-That (($script:stOrder -join ',') -eq 'force') "Without Steam it did: $($script:stOrder -join ', ')"
            } finally { $script:Problems = 0 }
        }

        Invoke-Case 'Right after the PC starts nothing is closed, only when changing mode' {
            Remove-Item -LiteralPath $StateFile -Force -ErrorAction SilentlyContinue
            Assert-That (Test-FreshStart) 'No saved mode should count as a fresh start'
            # Going by when you signed in: Windows does not count a shutdown with Fast Startup as a restart.
            $signedIn = Get-SignInTime
            Assert-That ($signedIn -and $signedIn -le (Get-Date)) "Signed in at: $signedIn"
            Set-LastMode 'VR'
            Assert-That (-not (Test-FreshStart)) 'A mode chosen just now should not count as a fresh start'
            (Get-Item -LiteralPath $StateFile).LastWriteTime = $signedIn.AddMinutes(-5)
            Assert-That (Test-FreshStart) 'A mode from before you signed in should count as a fresh start'
            Set-ModeUsed
            Assert-That (-not (Test-FreshStart)) 'Using that mode again should end the fresh start'
            Assert-That ((Get-LastMode) -eq 'VR') 'The mode was lost'
            $Apps.Clear()
            $Apps['my_dummy'] = New-CustomEntry 'Dummy' $stDummy
            $Apps['my_dummy'].On['Monitor'] = $true
            $Apps['my_dummy'].CloseSwitch = $true
            $script:AppOrder = @('my_dummy')
            Reset-Screens
            $script:Configured = $true
            $script:stClosed = $null
            $script:stFresh = $true
            function Get-RunningGame { return $null }
            function Test-FreshStart { return $script:stFresh }
            function Get-LastMode { return 'VR' }
            function Set-LastMode([string]$Name) { }
            function Find-AppTarget($App) { return $stDummy }
            function Test-AppRunning($App, [string]$Target) { return $true }
            function Stop-AppList($List) { $script:stClosed = @($List) }
            function Set-RigScreens([string]$ModeName) { return $true }
            function Set-RigDisplay($Want) { return $true }
            function Open-RigApps($Keys, $Targets, $ModeName) { }
            try {
                $script:stAiCalls = 0
                Invoke-RigMode 'Monitor'
                Assert-That ($null -eq $script:stClosed) 'Something was closed right after the PC started'
                Assert-That ($script:stAiCalls -eq 1) 'AI apps were not closed right after the PC started'

                $script:stFresh = $false
                Invoke-RigMode 'Monitor'
                Assert-That (($script:stClosed -join ',') -eq 'my_dummy') 'Close on switch did nothing when changing mode'

                # The PC started and the mode it was shut down in is chosen again: nothing on the list is
                # closed, but the next change of mode has to be a normal one.
                function Get-LastMode { return 'Monitor' }
                $script:stFresh = $true
                $script:stClosed = $null
                $script:stAiCalls = 0
                (Get-Item -LiteralPath $StateFile).LastWriteTime = $signedIn.AddMinutes(-5)
                Invoke-RigMode 'Monitor'
                Assert-That ($null -eq $script:stClosed) 'Going on with the same mode closed something'
                Assert-That ($script:stAiCalls -eq 1) 'AI apps were left open when going on with the same mode'
                Assert-That ((Get-Item -LiteralPath $StateFile).LastWriteTime -ge $signedIn) 'The next change of mode would close nothing'
                $script:stFresh = $false
                $script:stAiCalls = 0
                Invoke-RigMode 'Monitor'
                Assert-That ($script:stAiCalls -eq 0 -and $null -eq $script:stClosed) 'Pressing the mode in use should close nothing'
            } finally {
                $script:Problems = 0
                Remove-Item -LiteralPath $StateFile -Force -ErrorAction SilentlyContinue
            }
        }

        Invoke-Case 'Start minimized minimizes a real window' {
            $window = Join-Path $stTemp 'dummy\RaceModeDummyWin.exe'
            $code = 'public static class RaceModeDummyWin { [System.STAThread] public static void Main(string[] args) { try { System.IO.File.WriteAllLines(System.Reflection.Assembly.GetExecutingAssembly().Location + ".args", args); } catch { } var form = new System.Windows.Forms.Form(); form.Text = "Race Mode test window"; System.Windows.Forms.Application.Run(form); } }'
            Add-Type -TypeDefinition $code -OutputAssembly $window -OutputType WindowsApplication -ReferencedAssemblies 'System', 'System.Windows.Forms'
            function Test-Minimized {
                for ($i = 0; $i -lt 100; $i++) {
                    Update-MinimizeWatch
                    $ids = [int[]]@(Get-Process -Name 'RaceModeDummyWin' -ErrorAction SilentlyContinue | ForEach-Object { $_.Id })
                    $found = @(if ($ids.Count) { [RaceWindows]::Find($ids) })
                    if ($found.Count -and [RaceWindows]::IsMinimized($found[0])) { return $true }
                    Start-Sleep -Milliseconds 100
                    Update-Ui
                }
                return $false
            }
            function Stop-TestWindow {
                Stop-Dummy 'RaceModeDummyWin'
                $script:MinWatch.Clear()
            }
            $Apps.Clear()
            $Apps['my_window'] = New-CustomEntry 'Window' $window
            $Apps['my_window'].Minimized = $true
            $Apps['my_window'].MinArg = '-silent'
            try {
                # An app that ignores the request: opened normally, then caught by the watcher.
                Start-Process -FilePath $window
                Add-MinimizeWatch 'my_window' $window
                Assert-That (Test-Minimized) 'The window was not minimized'
                Stop-TestWindow
                Remove-Item -LiteralPath "$window.args" -Force -ErrorAction SilentlyContinue

                Start-RigApp 'my_window' $window @{ Start = @(); Live = @(); Names = @(); Notes = @() }
                Assert-That ($script:MinWatch.ContainsKey('my_window')) "The app is not being watched (still running from before: $(Test-AppRunning $Apps['my_window'] $window))"
                Assert-That (Test-Minimized) 'It did not start minimized'
                $got = @(Get-Content -LiteralPath "$window.args") -join '|'
                Assert-That ($got -ceq '-silent') "The program received: $got"
                Stop-TestWindow

                # A screen picked for an app that is not there: the window is not minimized and nothing fails.
                $Apps['my_window'].Minimized = $false
                $Apps['my_window'].Screen = 'test-screen-missing'
                Start-RigApp 'my_window' $window @{ Start = @(); Live = @(); Names = @(); Notes = @() }
                Assert-That ($script:MinWatch.ContainsKey('my_window')) 'The window is not being watched'
                for ($i = 0; $i -lt 200 -and $script:MinWatch.Count; $i++) { Update-MinimizeWatch; Start-Sleep -Milliseconds 100; Update-Ui }
                $ids = [int[]]@(Get-Process -Name 'RaceModeDummyWin' -ErrorAction SilentlyContinue | ForEach-Object { $_.Id })
                $found = @(if ($ids.Count) { [RaceWindows]::Find($ids) })
                Assert-That ($found.Count -and -not [RaceWindows]::IsMinimized($found[0])) 'The window should be open'
            } finally { Stop-TestWindow }
        }

        Invoke-Case 'A window you open yourself while the apps are starting stays open' {
            $window = Join-Path $stTemp 'dummy\RaceModeDummyWin.exe'
            Add-Type -Namespace RaceTest -Name Show -MemberDefinition '[DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr window, int command);'
            $signs = Get-OpenSigns 0
            Assert-That ($signs.Front -is [bool] -and $signs.Taskbar -is [bool] -and $signs.Idle -ge 0) "Windows' answers: $($signs.Front), $($signs.Taskbar), $($signs.Idle)"
            $script:stSigns = $null
            function Get-OpenSigns([long]$Window) { return $script:stSigns }
            function Get-TestWindow {
                $ids = [int[]]@(Get-Process -Name 'RaceModeDummyWin' -ErrorAction SilentlyContinue | ForEach-Object { $_.Id })
                if ($ids.Count) { [RaceWindows]::Find($ids) | Select-Object -First 1 }
            }
            function Step-Watch([int]$Times, $Until) {
                for ($i = 0; $i -lt $Times; $i++) {
                    Update-MinimizeWatch
                    if ($Until -and (& $Until)) { return $true }
                    Start-Sleep -Milliseconds 100
                    Update-Ui
                }
                return $false
            }
            $small = { $w = Get-TestWindow; $w -and [RaceWindows]::IsMinimized($w) }
            $Apps.Clear()
            $Apps['my_window'] = New-CustomEntry 'Window' $window
            $Apps['my_window'].Minimized = $true
            try {
                foreach ($try in @(
                    @{ Name = 'you opened it'; Style = 'Normal'; Signs = @{ Front = $true; Idle = 200; Taskbar = $false }; Stays = $true }
                    @{ Name = 'nobody at the PC'; Style = 'Normal'; Signs = @{ Front = $true; Idle = 60000; Taskbar = $false }; Stays = $false }
                    @{ Name = 'you opened it and another one right after'; Style = 'Normal'; Signs = @{ Front = $false; Idle = 200; Taskbar = $true }; Stays = $true }
                    @{ Name = 'not in front'; Style = 'Normal'; Signs = @{ Front = $false; Idle = 200; Taskbar = $false }; Stays = $false }
                    @{ Name = 'opened minimized, then opened from the taskbar'; Style = 'Minimized'; Signs = @{ Front = $true; Idle = 200; Taskbar = $true }; Stays = $true }
                    @{ Name = 'opened minimized, then showed itself'; Style = 'Minimized'; Signs = @{ Front = $true; Idle = 200; Taskbar = $false }; Stays = $false; Wait = 5 }
                    @{ Name = 'opened minimized, then opened with Alt+Tab a while later'; Style = 'Minimized'; Signs = @{ Front = $true; Idle = 200; Taskbar = $false }; Stays = $true; Wait = 55 })) {
                    $script:stSigns = @{ Front = $false; Idle = 60000; Taskbar = $false }
                    Start-Process -FilePath $window -WindowStyle $try.Style
                    Add-MinimizeWatch 'my_window' $window
                    Assert-That (Step-Watch 100 $small) "$($try.Name): it was not minimized at first"
                    [void](Step-Watch $(if ($try.Wait) { $try.Wait } else { 20 }))
                    $script:stSigns = $try.Signs
                    [void][RaceTest.Show]::ShowWindow([IntPtr](Get-TestWindow), 9)
                    Assert-That (-not (& $small)) "$($try.Name): the test could not open the window"
                    $again = Step-Watch 45 $small
                    Assert-That ($again -ne $try.Stays) "$($try.Name): minimized again = $again"
                    Assert-That ($script:MinWatch.ContainsKey('my_window') -ne $try.Stays) "$($try.Name): the watch did not end as it should"
                    Stop-Dummy 'RaceModeDummyWin'
                    $script:MinWatch.Clear()
                }
            } finally {
                Stop-Dummy 'RaceModeDummyWin'
                $script:MinWatch.Clear()
            }
        }

        Invoke-Case 'Start minimized also works for a window that has a hidden owner' {
            $owned = Join-Path $stTemp 'dummy\RaceModeDummyOwned.exe'
            $code = 'public static class RaceModeDummyOwned { [System.STAThread] public static void Main(string[] args) { var owner = new System.Windows.Forms.Form(); var handle = owner.Handle; var form = new System.Windows.Forms.Form(); form.Text = "Race Mode owned test window"; form.Owner = owner; System.Windows.Forms.Application.Run(form); } }'
            Add-Type -TypeDefinition $code -OutputAssembly $owned -OutputType WindowsApplication -ReferencedAssemblies 'System', 'System.Windows.Forms'
            $Apps.Clear()
            $Apps['my_owned'] = New-CustomEntry 'Owned' $owned
            $Apps['my_owned'].Minimized = $true
            try {
                Start-Process -FilePath $owned
                Add-MinimizeWatch 'my_owned' $owned
                $minimized = $false
                for ($i = 0; $i -lt 100 -and -not $minimized; $i++) {
                    Update-MinimizeWatch
                    $ids = [int[]]@(Get-Process -Name 'RaceModeDummyOwned' -ErrorAction SilentlyContinue | ForEach-Object { $_.Id })
                    $found = @(if ($ids.Count) { [RaceWindows]::Find($ids) })
                    if ($found.Count -and [RaceWindows]::IsMinimized($found[0])) { $minimized = $true }
                    Start-Sleep -Milliseconds 100
                    Update-Ui
                }
                Assert-That $minimized 'A window with a hidden owner was not minimized'
            } finally {
                Stop-Dummy 'RaceModeDummyOwned'
                $script:MinWatch.Clear()
            }
        }

        Invoke-Case 'Start minimized sends a tray app to the tray' {
            # Like Trading Paints: X hides the window and the program keeps running.
            $tray = Join-Path $stTemp 'dummy\RaceModeDummyTray.exe'
            $code = 'public static class RaceModeDummyTray { [System.STAThread] public static void Main(string[] args) { var form = new System.Windows.Forms.Form(); form.Text = "Race Mode tray test window"; form.FormClosing += delegate(object s, System.Windows.Forms.FormClosingEventArgs e) { e.Cancel = true; form.Hide(); }; System.Windows.Forms.Application.Run(form); } }'
            Add-Type -TypeDefinition $code -OutputAssembly $tray -OutputType WindowsApplication -ReferencedAssemblies 'System', 'System.Windows.Forms'
            Assert-That (New-AppEntry 'Paints' $tray).ToTray 'Trading Paints is not marked as a tray app'
            $Apps.Clear()
            $Apps['my_tray'] = New-CustomEntry 'Tray' $tray
            $Apps['my_tray'].Minimized = $true
            $Apps['my_tray'].ToTray = $true
            try {
                foreach ($style in 'Normal', 'Minimized') {
                    Start-Process -FilePath $tray -WindowStyle $style
                    Add-MinimizeWatch 'my_tray' $tray
                    $shown = $false
                    $hidden = $false
                    for ($i = 0; $i -lt 150 -and -not $hidden; $i++) {
                        $ids = [int[]]@(Get-Process -Name 'RaceModeDummyTray' -ErrorAction SilentlyContinue | ForEach-Object { $_.Id })
                        $found = @(if ($ids.Count) { [RaceWindows]::Find($ids) })
                        if ($found.Count) { $shown = $true } elseif ($shown) { $hidden = $true }
                        Update-MinimizeWatch
                        Start-Sleep -Milliseconds 100
                        Update-Ui
                    }
                    Assert-That $hidden "Opened ${style}: the window did not go away"
                    Assert-That (Get-Process -Name 'RaceModeDummyTray' -ErrorAction SilentlyContinue) "Opened ${style}: the program closed"
                    Stop-Dummy 'RaceModeDummyTray'
                    $script:MinWatch.Clear()
                }

                # A window that shows up just before the watch ends still goes to the tray.
                Start-Process -FilePath $tray
                $found = @()
                for ($i = 0; $i -lt 100 -and -not $found.Count; $i++) {
                    Start-Sleep -Milliseconds 100
                    $ids = [int[]]@(Get-Process -Name 'RaceModeDummyTray' -ErrorAction SilentlyContinue | ForEach-Object { $_.Id })
                    $found = @(if ($ids.Count) { [RaceWindows]::Find($ids) })
                }
                Assert-That $found.Count 'The late window never opened'
                Add-MinimizeWatch 'my_tray' $tray
                $script:MinWatch['my_tray'].Until = (Get-Date).AddSeconds(1)
                for ($i = 0; $i -lt 100 -and $found.Count; $i++) {
                    Update-MinimizeWatch
                    Start-Sleep -Milliseconds 100
                    Update-Ui
                    $found = @([RaceWindows]::Find($ids))
                }
                Assert-That (-not $found.Count) 'A window that showed late did not go to the tray'
                Stop-Dummy 'RaceModeDummyTray'
                $script:MinWatch.Clear()

                # Overlays and programs you added yourself stay on the taskbar, and SteamVR is never closed.
                $Apps['my_tray'].ToTray = $false
                Assert-That (-not (Test-ToTray 'my_tray')) 'An app set to Taskbar should only be minimized'
                foreach ($key in 'Kneeboard', 'RaceLab', 'GOFast', 'iOverlay') {
                    Assert-That (-not (New-AppEntry $key '').ToTray) "$key is an overlay and must stay on the taskbar"
                }
                $Apps['my_tray'].ToTray = $true
                $Apps['SteamVR'] = New-AppEntry 'SteamVR' ''
                $Apps['SteamVR'].Minimized = $true
                Assert-That (-not (Test-ToTray 'SteamVR')) 'SteamVR must never have its X clicked'
                foreach ($key in @($Catalog.Keys | Where-Object { -not $Catalog[$_].Manual })) {
                    Assert-That (-not (New-AppEntry $key '').Minimized) "$key should start with Start minimized unticked"
                }

                # A program that X really quits is opened again and only minimized from then on.
                Add-MinimizeWatch 'my_tray' $stDummy @{ Start = @('-kept'); Live = @(); Names = @(); Notes = @() }
                $script:MinWatch['my_tray'].Names = @('RaceModeNothingRunning')
                $script:MinWatch['my_tray'].ClosedAt = Get-Date
                $script:stAgain = 0
                $script:stWith = ''
                function Start-RigApp($Key, $Target, $Choice) { $script:stAgain++; $script:stWith = @($Choice.Start) -join ' ' }
                Update-MinimizeWatch
                Assert-That ($script:stAgain -eq 1) 'It was not opened again'
                Assert-That ($script:stWith -eq '-kept') 'It was opened again without what it was first started with'
                Assert-That (-not (Test-ToTray 'my_tray')) 'It was not remembered'

                # Closed by another Race Mode window: that is not X quitting it.
                Remove-Item -LiteralPath (Get-XQuitsFile) -Force
                Add-MinimizeWatch 'my_tray' $stDummy
                $script:MinWatch['my_tray'].Names = @('RaceModeNothingRunning')
                $script:MinWatch['my_tray'].ClosedAt = Get-Date
                Start-Sleep -Milliseconds 100
                Set-ClosingNow
                Update-MinimizeWatch
                Assert-That ($script:stAgain -eq 1) 'It was opened again after being closed on purpose'
                Assert-That (Test-ToTray 'my_tray') 'Closing it on purpose was taken for X quitting it'
            } finally {
                Stop-Dummy 'RaceModeDummyTray'
                $script:MinWatch.Clear()
                Remove-Item -LiteralPath (Get-XQuitsFile) -Force -ErrorAction SilentlyContinue
                $script:Problems = 0
            }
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

                Invoke-Click (Get-ModeCard 'VR')
                $first = Get-DummyId
                Assert-That $first 'VR Gaming did not open it'
                Assert-That ($script:Problems -eq 0) 'VR Gaming reported a problem'
                Assert-That ((Get-LastMode) -eq 'VR') 'VR was not remembered'
                Assert-That ((Get-ModeCard 'VR').FindName('Badge').Visibility -eq 'Visible') 'VR badge is missing'
                Assert-That ((Get-ModeCard 'VR').Tag -eq 'On') 'The VR card is not lit'
                Assert-That ($script:Ui.StatusText.Text -eq 'VR Gaming is ready') "It says: $($script:Ui.StatusText.Text)"

                Invoke-Click (Get-ModeCard 'VR')
                Assert-That ((Get-DummyId) -eq $first) 'Pressing the same mode restarted it'

                # Back to normal screen closes the apps first and then changes the screen. When the sim closed by
                # itself it is only the screen. The screen calls are stand-ins: the real screen is never switched here.
                $script:stVrCalls.Clear()
                $stWanted = New-Object System.Collections.Generic.List[string]
                try {
                    & {
                        function Set-RigDisplay($Want) { $script:stOpenThen = [bool](Get-Process -Name 'RaceModeDummy' -ErrorAction SilentlyContinue); $stWanted.Add([string]$Want.Screen); return $true }
                        function Set-RigScreens([string]$ModeName) { return $true }
                        Invoke-SwitchScreen -ByItself
                        Assert-That ($script:Problems -eq 0 -and (Get-DummyId) -eq $first) 'By itself, with nothing saved, it did more than leave things alone'
                        Set-LastMode 'VR'
                        Invoke-SwitchScreen
                        Assert-That (-not (Get-DummyId)) 'With nothing saved it should still close the apps'
                        Assert-That ($script:Problems -eq 1) 'With no Monitor screen settings it should say so'
                        Assert-That ($stWanted.Count -eq 0) 'The screen was changed with nothing saved'
                        $script:Problems = 0
                        $Screens['VR'].Screen = '800,600,60'
                        $Screens['Monitor'].Screen = '640,480,60'
                        Invoke-RigMode 'VR'
                        $first = Get-DummyId
                        Assert-That $first 'VR Gaming did not open it again'
                        $script:stVrCalls.Clear()
                        Invoke-SwitchScreen -ByItself
                        Assert-That ($script:Problems -eq 0) 'The normal screen by itself reported a problem'
                        Assert-That ($stWanted[$stWanted.Count - 1] -eq '640,480,60') 'The Monitor screen settings were not used'
                        Assert-That ((Get-DummyId) -eq $first) 'The normal screen by itself opened or closed an app'
                        Assert-That ((Get-LastMode) -eq 'VR') 'The apps should still count as VR apps'
                        Assert-That (Test-ScreenOnly) 'The screen-only switch was not remembered'
                        Invoke-RigMode 'VR'
                        Assert-That ($stWanted[$stWanted.Count - 1] -eq '800,600,60') 'VR Gaming did not bring the VR screen back'
                        Assert-That ((Get-DummyId) -eq $first) 'Going back to VR restarted the app'
                        Assert-That (-not (Test-ScreenOnly)) 'The screen-only switch was not forgotten'
                        Assert-That ($script:stVrCalls.Count -eq 0) 'VR apps were closed by a screen switch or by VR Gaming'

                        # The button, in VR: everything closes, and only then the screen changes.
                        $stWanted.Clear()
                        Invoke-Click $script:Ui.SwitchCard
                        Assert-That ($script:Problems -eq 0) 'Back to normal screen reported a problem'
                        Assert-That (-not (Get-DummyId)) 'Back to normal screen did not close the app'
                        Assert-That ($script:stVrCalls -contains 'CloseAll') 'Back to normal screen did not close VR apps'
                        Assert-That ($stWanted.Count -eq 1 -and $stWanted[0] -eq '640,480,60') "The screen was set to: $($stWanted -join ' / ')"
                        Assert-That (-not $script:stOpenThen) 'The screen changed before the apps were closed'
                        Assert-That ((Get-LastMode) -eq '' -and (Test-ScreenOnly) -and -not (Test-AwayFromNormal)) 'It does not count as back to normal'
                        Assert-That ((Get-ModeCard 'VR').Tag -ne 'On' -and (Get-ModeCard 'Monitor').Tag -ne 'On') 'A card is still lit after Back to normal screen'
                        Assert-That ($script:Ui.StatusText.Text -eq 'All closed, normal screen is on') "It says: $($script:Ui.StatusText.Text)"

                        # In the normal mode: the same, and the screen stays that of the normal mode.
                        Invoke-Click (Get-ModeCard 'Monitor')
                        Assert-That (Get-DummyId) 'Monitor Gaming did not open it after Back to normal screen'
                        $stWanted.Clear()
                        Invoke-Click $script:Ui.SwitchCard
                        Assert-That (-not (Get-DummyId)) 'In Monitor mode it did not close the app'
                        Assert-That (-not @($stWanted | Where-Object { $_ -ne '640,480,60' }).Count) 'In Monitor mode it chose another screen'

                        # Another normal mode picked in Setup: that one's screen.
                        $script:NormalMode = 'VR'
                        $stWanted.Clear()
                        Invoke-Click $script:Ui.SwitchCard
                        Assert-That ($stWanted[$stWanted.Count - 1] -eq '800,600,60') 'The normal mode picked in Setup was not used'
                        $script:NormalMode = ''

                        # While a game runs nothing is touched.
                        Invoke-RigMode 'VR'
                        $kept = Get-DummyId
                        $stWanted.Clear()
                        & {
                            function Get-RunningGame { return @{ ProcessName = 'acs' } }
                            Invoke-SwitchScreen
                        }
                        Assert-That ($kept -and (Get-DummyId) -eq $kept -and $stWanted.Count -eq 0) 'It did something while a game was running'
                        $script:Problems = 0
                    }
                } finally { $script:NormalMode = ''; Reset-Screens }

                Invoke-Click (Get-ModeCard 'Monitor')
                $second = Get-DummyId
                Assert-That $second 'Monitor Gaming did not reopen it'
                Assert-That ($second -ne $first) 'Monitor Gaming did not close it first'
                Assert-That ($script:stVrCalls -contains 'CloseSwitch') 'Monitor Gaming did not close VR apps'

                Stop-Process -Id $second -Force
                Wait-Seconds 1
                Invoke-Click (Get-ModeCard 'Monitor')
                Assert-That (Get-DummyId) 'A missing app was not reopened'

                Invoke-Click $script:Ui.CloseCard
                Assert-That (-not (Get-Process -Name 'RaceModeDummy' -ErrorAction SilentlyContinue)) 'Close All Apps did not close it'
                Assert-That ($script:stVrCalls -contains 'CloseAll') 'Close All Apps did not close VR apps'
                Assert-That ((Get-ModeCard 'VR').Tag -ne 'On' -and (Get-ModeCard 'Monitor').Tag -ne 'On') 'A card is still lit'

                Invoke-Click $script:Ui.CheckButton
                Assert-That ($script:Ui.LogBox.Text -cnotmatch 'ERROR:') 'The app log shows an error'
            }

            Invoke-Case 'Running status shows, starts, restarts and closes one app' {
                $Apps.Clear()
                $Apps['my_dummy'] = New-CustomEntry 'Dummy' $stDummy
                $script:AppOrder = @('my_dummy')
                Reset-Screens
                $script:Configured = $true
                Set-LastMode ''
                $script:Closing = @('my_dummy')
                $others = @(Get-RigProcesses | Where-Object { $_.ProcessName -ne 'RaceModeDummy' })
                Assert-That ($others.Count -eq 0) 'Stopped for safety: other programs matched the dummy'
                Set-HomeView 'Apps'
                Update-Cards
                Assert-That ($script:Ui.StatusList.Children.Count -eq 1) "Tiles: $($script:Ui.StatusList.Children.Count)"
                $tile = $script:Ui.StatusList.Children[0]
                Assert-That (-not $tile.Tag.Running) 'It shows as running before it was started'
                Assert-That ($tile.FindName('Stop').Visibility -eq 'Hidden') 'Close is offered for a closed app'

                Invoke-Click $tile.FindName('Go')
                $first = Get-DummyId
                Assert-That $first 'Start did not open it'
                Update-Status
                $tile = $script:Ui.StatusList.Children[0]
                Assert-That $tile.Tag.Running 'The dot did not light'
                Assert-That ($script:Ui.AppsTab.Content -eq 'Apps  1/1') "Tab: $($script:Ui.AppsTab.Content)"
                if ($stStyle -eq 'Minimalist') { Assert-That ($tile.CornerRadius.TopLeft -eq 22) 'The running tile did not change shape' }
                Save-Picture (Join-Path $stResults 'status.png')

                Invoke-Click $tile.FindName('Go')
                $second = Get-DummyId
                Assert-That ($second -and $second -ne $first) 'Restart did not restart it'

                Update-Status
                Invoke-Click $script:Ui.StatusList.Children[0].FindName('Stop')
                Assert-That (-not (Get-Process -Name 'RaceModeDummy' -ErrorAction SilentlyContinue)) 'Close did not close it'
                Assert-That ($script:Problems -eq 0) 'A problem was reported'
                Update-Status
                Assert-That (-not $script:Ui.StatusList.Children[0].Tag.Running) 'The dot stayed lit'

                Invoke-Click $script:Ui.LogTab
                Assert-That ($script:Ui.LogBox.Visibility -eq 'Visible' -and $script:Ui.StatusScroll.Visibility -eq 'Collapsed') 'Activity did not show'
                Invoke-Click $script:Ui.AppsTab
                Assert-That ($script:Ui.StatusScroll.Visibility -eq 'Visible') 'Apps did not show'
            }
        }

        Write-Report ''
        Write-Report 'App log:'
        foreach ($line in ($script:Ui.LogBox.Text -split '\r?\n')) { if ($line) { Write-Report "      $line" 'DarkGray' } }
        Write-Report ''

        Invoke-Case 'Dark by default; light and Match Windows preview, cancel and save' {
            $Apps.Clear()
            $script:AppOrder = @()
            Reset-Screens
            Remove-Item -LiteralPath $SettingsFile -Force -ErrorAction SilentlyContinue
            $script:Look = @{ Light = $false; Match = $false }
            Open-Setup
            Assert-That ($script:Theme -eq 'Dark') 'Dark is not the default'
            Assert-That (-not $script:Ui.LightBox.IsChecked -and -not $script:Ui.MatchBox.IsChecked) 'A box starts ticked'
            $script:Ui.LightBox.IsChecked = $true
            Invoke-Click $script:Ui.LightBox
            Assert-That ($script:Theme -eq 'Light') 'Light mode was not shown'
            Invoke-Click $script:Ui.CancelButton
            Assert-That ($script:Theme -eq 'Dark') 'Cancel kept the light colors'

            Open-Setup
            $script:Ui.LightBox.IsChecked = $true
            Invoke-Click $script:Ui.LightBox
            Select-NoScreenChange
            Invoke-Click $script:Ui.SaveButton
            Assert-That ($script:Theme -eq 'Light' -and $script:Look.Light) 'Light mode was not saved'

            Open-Setup
            $script:Ui.MatchBox.IsChecked = $true
            Invoke-Click $script:Ui.MatchBox
            $want = $(if (Get-WindowsLight) { 'Light' } else { 'Dark' })
            Assert-That ($script:Theme -eq $want) 'Match Windows did not follow Windows'
            Assert-That (-not $script:Ui.LightBox.IsEnabled) 'The Light mode box should be grayed out'
            Invoke-Click $script:Ui.SaveButton
            Assert-That $script:Look.Match 'Match Windows was not saved'

            Set-Content -LiteralPath $SettingsFile -Encoding UTF8 -Value '{ "version": 3, "modes": { "VR": {}, "Monitor": {} }, "apps": [] }'
            Import-Settings
            Reset-Look
            Assert-That ($script:Theme -eq 'Dark') 'Settings from 2.0 should open in dark mode'
        }

        Invoke-Case 'The window fits every common resolution and scaling' {
            function Get-ScreenList { New-FakeScreens 4 }
            $stSizes = @('1024x768@100', '1280x720@100', '1280x720@150', '1280x1024@125', '1366x768@100', '1366x768@125',
                '1600x900@125', '1920x1080@100', '1920x1080@125', '1920x1080@150', '1920x1080@175', '1920x1080@200',
                '1920x1200@150', '2560x1080@125', '2560x1440@100', '2560x1440@150', '2560x1440@200', '3440x1440@100',
                '3440x1440@175', '3840x2160@100', '3840x2160@150', '3840x2160@250', '3840x2160@300', '3840x2160@350',
                '5120x1440@100', '7680x2160@200', '1080x1920@150')
            $homeParts = 'MinButton', 'CloseButton', 'UpdateButton', 'StylePick', 'ModeList', 'NewCard', 'QuietCard', 'SwitchCard', 'CloseCard', 'StatusDetail', 'AppsTab', 'LogTab', 'StatusScroll', 'SetupButton', 'CheckButton', 'ShortcutButton'
            $setupParts = 'QuietAuto', 'QuietButton', 'OptionsButton', 'ModeTabs', 'ModeNameBox', 'HeadsetBox', 'IconList', 'ModeSim', 'ModeScreen', 'ModeScale', 'ModeScreens', 'NumbersButton', 'UseNowButton', 'MainTick', 'HelpButton', 'FindButton', 'AddButton', 'AppScroll', 'CopyModeButton', 'DeleteModeButton', 'MoveUpButton', 'MoveDownButton', 'CancelButton', 'SaveButton'
            function Assert-Inside($Names, $Where) {
                foreach ($name in $Names) {
                    $part = $script:Ui[$name]
                    Assert-That ($part.ActualWidth -ge 20 -and $part.ActualHeight -ge $(if ($name -eq 'StatusDetail') { 13 } else { 16 })) "$Where : $name is squashed ($($part.ActualWidth) x $($part.ActualHeight))"
                    $box = $part.TransformToAncestor($script:Window).TransformBounds((New-Object System.Windows.Rect(0, 0, $part.ActualWidth, $part.ActualHeight)))
                    Assert-That ($box.Left -ge -1 -and $box.Top -ge -1 -and $box.Right -le ($script:Window.ActualWidth + 2) -and $box.Bottom -le ($script:Window.ActualHeight + 2)) "$Where : $name is cut off ($box)"
                }
            }
            Assert-That ((Get-FitScale 1920 1032) -eq 1) 'A large screen should not shrink the window'
            Assert-That ((Get-FitScale 7680 2112) -eq 1) 'A large screen should not enlarge the window'
            Assert-That ([math]::Abs((Get-FitScale 960 516) - (516 * 0.9 / 700)) -lt 0.0001) 'A small screen was not fitted'
            $Apps.Clear()
            $script:AppOrder = @('Steam', 'SteamVR', 'SimHub', 'Chief', 'RaceLab', 'Paints', 'Discord', 'Chrome', 'Spotify')
            foreach ($key in $script:AppOrder) {
                $file = $stDummy
                if ($key -eq 'SteamVR') { $file = '' }
                $Apps[$key] = New-AppEntry $key $file
            }
            Reset-Screens
            $script:Configured = $true
            try {
                $script:FitStamp = $null     # no refitting while other sizes are tried
                Show-Update @{ Version = '3.1'; Link = "https://github.com/$AppRepo/releases/latest" }
                foreach ($screen in $stSizes) {
                    $width, $height, $percent = $screen -split '[x@]'
                    $areaWidth = [double]$width * 100 / [double]$percent
                    $areaHeight = [double]$height * 100 / [double]$percent - 48     # the taskbar
                    $script:AreaOverride = @{ Width = $areaWidth; Height = $areaHeight }
                    $scale = Set-WindowSize $areaWidth $areaHeight
                    Assert-That ($script:Window.Width -le ($areaWidth * 0.9 + 0.01) -and $script:Window.Height -le ($areaHeight * 0.9 + 0.01)) "$screen : the window fills too much of the screen"
                    Show-SetupPart ''
                    $script:Ui.HomePage.Visibility = 'Visible'
                    Set-HomeView 'Apps'
                    Update-Cards
                    $script:Window.UpdateLayout()
                    Update-Ui
                    Assert-Inside $homeParts "$screen main screen"
                    Assert-That ($script:Ui.StatusScroll.ActualHeight -ge 110) "$screen : little room for the app dots ($($script:Ui.StatusScroll.ActualHeight))"
                    $picture = $screen -in '1280x720@150', '1920x1080@100', '1920x1080@200'
                    if ($picture) { Save-Picture (Join-Path $stResults "fit-$screen-main.png") }
                    Open-Setup
                    $script:Window.UpdateLayout()
                    Update-Ui
                    Assert-Inside $setupParts "$screen Setup"
                    Assert-That ($script:Window.Height -le ($areaHeight * 0.9 + 0.01)) "$screen : Setup is taller than the screen has room for ($($script:Window.Height) of $($areaHeight * 0.9), extra $($script:Extra), wanted $($script:SetupExtra), yours $($script:UserExtra.Setup), scale $($script:Scale))"
                    Assert-That ($script:Ui.AppScroll.ActualHeight -ge 100) "$screen : little room for the app list ($($script:Ui.AppScroll.ActualHeight))"
                    if ($picture) { Save-Picture (Join-Path $stResults "fit-$screen-setup.png") }
                    $rows = [math]::Floor(($script:Ui.AppScroll.ViewportHeight + 5) / 38)
                    Close-Setup
                    Assert-That ([math]::Abs($script:Window.Height - [math]::Floor(700 * $scale)) -lt 0.01) "$screen : the main screen did not go back to its own height"
                    Write-Report "      $screen   Setup shows $rows apps, drawn at $([math]::Round($scale * 100))%" 'DarkGray'
                }
                $script:AreaOverride = $null
                # After a change of screen the window sizes itself again without being asked.
                Set-WindowFit -Center
                $right = $script:Window.Width
                [void](Set-WindowSize 640 400)
                $script:FitStamp = @{ Main = 'another screen'; Here = 'another screen' }
                Update-WindowFit
                Assert-That ($script:Window.Width -eq $right) "The window was not refitted: $($script:Window.Width), expected $right"
            } finally {
                $script:AreaOverride = $null
                $script:Update = $null
                $script:Ui.UpdateButton.Visibility = 'Collapsed'
                Set-WindowFit -Center
            }
        }

        Invoke-Case 'Setup shows more apps where there is room, and dragging an edge changes that' {
            function Get-ScreenList { New-FakeScreens 4 }
            $Apps.Clear()
            $script:AppOrder = @('Steam', 'SteamVR', 'SimHub', 'Chief', 'RaceLab', 'Paints', 'GOFast', 'VNM', 'Discord', 'Chrome', 'Spotify')
            foreach ($key in $script:AppOrder) {
                $file = $stDummy
                if ($key -eq 'SteamVR') { $file = '' }
                $Apps[$key] = New-AppEntry $key $file
            }
            foreach ($key in 'SimHub', 'RaceLab', 'Paints') { $Apps[$key].Minimized = $true }
            Reset-Screens
            $script:Configured = $true
            $heights = Join-Path $SettingsDir 'window-height.txt'
            try {
                # A 1080p or larger screen, drawn a little smaller so that it fits the test's own screen.
                $script:AreaOverride = @{ Width = 1920; Height = 1032 }
                $script:UserScale = 0.8
                Set-WindowFit
                $script:Ui.StatusText.Text = 'Pick a mode'
                Set-HomeView 'Apps'
                Update-Cards
                $home1 = $script:Window.Height
                Open-Setup
                $script:Window.UpdateLayout()
                Update-Ui
                $row = $script:Ui.AppList.Children[0]
                $each = $row.Height + $row.Margin.Bottom
                $shown = ($script:Ui.AppScroll.ViewportHeight + $row.Margin.Bottom) / $each
                Assert-That ($shown -ge 7.9) "Setup shows only $([math]::Round($shown, 1)) apps"
                Assert-That ($script:Window.Height -gt $home1) 'Setup did not open taller'
                Save-Picture (Join-Path $stResults 'tall-setup.png')

                # The bottom edge: taller, but not wider or drawn larger.
                $was = @{ Width = $script:Window.Width; Height = $script:Window.Height; Scale = $script:Scale }
                $script:Drag = New-DragState 'B' 1920 1032
                Set-DragSize 1 2
                Stop-ResizeDrag
                Assert-That ($null -eq $script:UserExtra.Setup -and -not (Test-Path -LiteralPath $heights)) 'A click on the edge was taken for a drag'
                $script:Drag = New-DragState 'B' 1920 1032
                Set-DragSize 40 60
                Assert-That ($script:Window.Width -eq $was.Width -and $script:Scale -eq $was.Scale) 'The bottom edge changed more than the height'
                Assert-That ([math]::Abs($script:Window.Height - $was.Height - 60) -le 1) "Dragged 60 down, the height changed by $($script:Window.Height - $was.Height)"
                Set-DragSize 0 5000
                Assert-That ($script:Window.Height -le 1032 * 0.9 + 1) 'It can be dragged taller than the screen'
                Set-DragSize 0 -5000
                Assert-That ($script:Extra -eq $MinExtra.Setup) "At its shortest it is $($script:Extra)"
                $script:Window.UpdateLayout()
                Assert-That ($script:Ui.AppScroll.ActualHeight -ge 60) 'No room is left for the list at its shortest'
                Set-DragSize 0 20
                Stop-ResizeDrag
                Assert-That ((Get-Content -LiteralPath $heights -TotalCount 1) -like 'Setup *') 'The height was not kept'
                $kept = $script:UserExtra.Setup
                Assert-That ([math]::Abs((Read-WindowHeights).Setup - $kept) -le 1 -and $null -eq (Read-WindowHeights).Home) 'The height was not read back'

                # A corner: everything together, keeping the shape.
                $was = @{ Width = $script:Window.Width; Height = $script:Window.Height }
                $script:Drag = New-DragState 'BR' 1920 1032
                Set-DragSize -44 -40
                Assert-That ($script:Window.Width -lt $was.Width -and $script:Window.Height -lt $was.Height) 'The corner did not make it smaller'
                Assert-That ([math]::Abs($script:Window.Height / $script:Window.Width - $was.Height / $was.Width) -lt 0.01) 'The corner changed the shape'
                $script:Drag = $null
                Close-Setup
                Assert-That ([math]::Abs($script:Window.Height - [math]::Floor(700 * $script:Scale)) -lt 0.01) 'The height of Setup was used for the main screen'

                # The main screen has a height of its own.
                $script:UserScale = 0.8
                Set-WindowFit
                $script:Drag = New-DragState 'B' 1920 1032
                Set-DragSize 0 -300
                Assert-That ($script:Extra -eq 0) 'The main screen can be dragged too short'
                Set-DragSize 0 140
                $script:Drag = $null
                $script:Window.UpdateLayout()
                Save-Picture (Join-Path $stResults 'tall-main.png')

                # The check for words that do not fit has to notice some.
                Assert-That (-not @(Get-CutText $script:Ui.StatusDetail).Count) 'Words that fit were reported as cut off'
                $keepDetail = $script:Ui.StatusDetail.Text
                $script:Ui.StatusDetail.MaxHeight = 16
                $script:Ui.StatusDetail.Text = 'Words that go on and on ' * 20
                $script:Window.UpdateLayout()
                Assert-That (@(Get-CutText $script:Window.Content).Count -ge 1) 'Words that do not fit were not noticed'
                $script:Ui.StatusDetail.Text = $keepDetail
                $script:Ui.StatusDetail.MaxHeight = [double]::PositiveInfinity

                Reset-WindowSize
                Assert-That ($null -eq $script:UserScale -and $null -eq $script:UserExtra.Home -and $null -eq $script:UserExtra.Setup) 'Double-click did not reset the size'
                Assert-That (-not (Test-Path -LiteralPath $heights)) 'The kept height was not removed'
            } finally {
                $script:Drag = $null
                $script:AreaOverride = $null
                $script:UserScale = $null
                $script:UserExtra = @{ Home = $null; Setup = $null }
                if ($script:Ui.SetupPage.Visibility -eq 'Visible') { Close-Setup }
                Remove-Item -LiteralPath $heights -Force -ErrorAction SilentlyContinue
                Set-WindowFit -Center
            }
        }

        Invoke-Case 'Random clicks and window sizes: one screen at a time, nothing cut off, nothing crashes, Save and Cancel keep what they should' {
            # GitHub's test branches click much longer, with a new pattern each time.
            $clicks = 260
            if ($env:RACEMODE_CLICKS) { $clicks = [int]$env:RACEMODE_CLICKS }
            $seed = 100 + [Array]::IndexOf([string[]]$StyleOrder, $stStyle)
            if ($env:RACEMODE_SEED) { $seed += 100 * [int]$env:RACEMODE_SEED }
            if ($stPart -eq 'clicks') { $seed += 50 }      # another pattern than the other PC
            $random = New-Object System.Random($seed)
            $trail = New-Object System.Collections.Generic.List[string]
            # What would open, close or switch something for real only counts here.
            $fake = @{
                'Invoke-RigMode'      = { param($ModeName) Set-LastMode $ModeName; Write-Log "test: $ModeName" }
                'Invoke-SwitchScreen' = { Set-LastMode ''; Set-ScreenOnly }
                'Invoke-CloseAll'     = { Set-LastMode '' }
                'Invoke-SingleApp'    = { param($Key, $What) if ($What -eq 'Close') { Add-AdminBlocked $Key } }
                'Invoke-Check'        = { Write-Log 'test: check' }
                'New-DesktopShortcut' = { Write-Log 'test: shortcuts'; Set-PinHelp $true }
                'Update-ModeShortcuts' = { param($Added) }
                'Start-Quiet'         = { Set-Content -LiteralPath (Get-QuietFile) -Value '{}' }
                'Stop-Quiet'          = { Remove-Item -LiteralPath (Get-QuietFile) -Force -ErrorAction SilentlyContinue }
                'Add-QuietApp'        = { Add-QuietFile $stDummy; if ($stNotes.Count -and $stNotes[-1] -like '*so Quiet PC never closes it.') { $stNotes.Clear() } }
                'Find-QuietApps'      = { param($Items) $found = @{}; foreach ($item in $Items) { $found[$item.Key] = $(if ($item.Key.Length % 2 -or $item.Path) { 'Installed' } else { '' }) }; return $found }
                'New-ProblemReport'   = { throw 'not for the test' }
                'Switch-Style'        = { param($Name) $script:stSwitched++ }
                'Show-ScreenNumbers'  = { }
                'Add-FoundApps'       = { }
                'Select-NewApp'       = { param($Key) Add-AppRow ('my_' + [guid]::NewGuid().ToString('N').Substring(0, 8)) (New-CustomEntry 'Added' $stDummy); Close-FindPage }
                'Get-ScreenList'      = { if ($script:stScreens -eq 3) { New-FakeRow } else { New-FakeScreens $script:stScreens } }
                'Get-MonitorInches'   = { }
                'Read-LmuIniPlace'    = { return $script:stLmuPick }
                'Get-ScreenRate'      = { param($Screen) 60 }
                'Get-ScreenRates'     = { param($Screen, $Width, $Height) 60, 120, 240 }
                'Read-LineUp'         = { param($List, $Ids) @{ Ids = @($Ids[2], $Ids[1], $Ids[0]); Go = $true; Keep = $false } }
                'Read-Wizard'         = { return $false }
                'Read-TriplesCheck'   = { return '' }
                'Set-RowPlan'         = { param($Plan, $List) return '' }
                'Switch-LineUpScreens' = { param($On, $Off) return @(Get-ScreenList) }
                'Read-IrIniPlace'     = { return $script:stIrPlace }
                'Get-CurrentScreen'   = { '3840,2160,60' }
                'Get-SimStart'        = { param($SimId) @{ Id = $SimId; Name = 'x'; Target = 'x'; Running = @(); Choice = $false; Steam = $false; Why = '' } }
            }
            $real = @{}
            foreach ($name in $fake.Keys) { $real[$name] = (Get-Item "function:$name").ScriptBlock; Set-Item "function:script:$name" $fake[$name] }
            $script:stSwitched = 0
            $script:stShared = 0
            $script:stPlace = Join-Path $stTemp 'clicks.racemode'
            # LMU's file is there to be shown, and has to stay as it is: only changing mode may edit it.
            $script:stLmuPick = [System.IO.Path]::Combine($stTemp, 'clicks lmu', 'UserData', 'Config_DX11.ini')
            [void][System.IO.Directory]::CreateDirectory((Split-Path -Parent $script:stLmuPick))
            [System.IO.File]::WriteAllText($script:stLmuPick, $stIni)
            $script:LmuFolderOverride = $(if ($random.Next(2)) { Join-Path $stTemp 'clicks lmu' } else { Join-Path $stTemp 'no lmu' })
            $script:stIrPlace = [System.IO.Path]::Combine($stTemp, 'clicks iracing', 'rendererDX11Monitor.ini')
            [void][System.IO.Directory]::CreateDirectory((Split-Path -Parent $script:stIrPlace))
            [System.IO.File]::WriteAllText($script:stIrPlace, $stIrMonitor)
            $script:IrFolderOverride = $(if ($random.Next(2)) { Join-Path $stTemp 'clicks iracing' } else { Join-Path $stTemp 'no iracing' })
            $script:stScreens = 1 + $random.Next(4)
            $pages = 'HomePage', 'SetupPage', 'ProfilePage', 'OptionsPage', 'TriplesPage', 'QuietPage', 'FindPage', 'AdminPage', 'StylePage'
            $skip = 'CloseButton', 'MinButton', 'ReportButton', 'AdminShowButton', 'AdminFixButton', 'UpdateButton'
            function Get-Shown { @($pages | Where-Object { $script:Ui[$_].Visibility -eq 'Visible' }) -join ' and ' }
            function Find-Parts($Element, $List) {
                if ($Element -is [System.Windows.UIElement] -and (-not $Element.IsVisible -or -not $Element.IsEnabled)) { return }
                if ($Element -is [System.Windows.Controls.Primitives.ScrollBar]) { return }
                $ours = $Element -is [System.Windows.FrameworkElement] -and $skip -notcontains $Element.Name
                if ($Element -is [System.Windows.Controls.ComboBox]) { $List.Add($Element); return }
                if ($Element -is [System.Windows.Controls.TextBox]) { if (-not $Element.IsReadOnly) { $List.Add($Element) }; return }
                if ($Element -is [System.Windows.Controls.Primitives.ButtonBase]) { if ($ours) { $List.Add($Element) }; return }
                for ($i = 0; $i -lt [System.Windows.Media.VisualTreeHelper]::GetChildrenCount($Element); $i++) { Find-Parts ([System.Windows.Media.VisualTreeHelper]::GetChild($Element, $i)) $List }
            }
            # Everything Setup holds, as text. Names as they come out of Save.
            function Read-Form {
                Save-ModeDraft
                foreach ($row in $script:Ui.AppList.Children) {
                    $label = $row.FindName('AppName').Text.Trim()
                    if (-not $label) { $label = 'RaceModeDummy' }
                    $line = @($row.Tag.Key, $label, (@($script:DraftOrder | Where-Object { $row.Tag.On[$_] }) -join ','))
                    foreach ($name in 'Switch', 'All') { $line += [bool]$row.FindName($name).IsChecked }
                    $where = "$($row.Tag.Screen)"
                    if ($script:MultiScreen) { $where = Get-Choice $row.FindName('OpensOn') }
                    ($line + (@($script:DraftOrder | ForEach-Object { $row.Tag.Min[$_] }) -join ',') + $where) -join '|'
                }
                foreach ($name in 'LightBox', 'MatchBox', 'UpdateBox', 'AiBox', 'VrBox', 'LmuBox', 'GfxAc', 'GfxAcc', 'GfxR3e') { "$name=$([bool]$script:Ui[$name].IsChecked)" }
                $taken = @()
                foreach ($id in $script:DraftOrder) {
                    $draft = $script:Drafts[$id]
                    $name = Get-FreeName $draft.Name $taken
                    $taken += $name
                    "$id $name|$($draft.Icon)|$($draft.Headset)|$([bool]$draft.Quiet)|$($draft.Screen)|$($draft.Scale)|$($draft.Sim)|$([bool]($draft.SimStart -and $draft.Sim))|$([bool]$draft.Return)|$([bool]$draft.HideBar)|$($draft.SoundOut.Id)|$($draft.SoundIn.Id)|$(Format-ProfileSet $draft.Profiles)"
                    "$id triples=$([bool]($draft.Triples -and -not $draft.Headset))"
                    "$id screens=$(@($script:ScreenList | Select-Object -First 4 | ForEach-Object { $draft.Chips[$_.Id] }) -join ',')"
                }
                "triples=$(Format-ShareJson (Format-Triples $script:TriplesSaved))" -replace '"(told|iracingTold|stretchTold)": \w+', ''
                "order=$($script:DraftOrder -join ',') normal=$(@(@($script:DraftOrder) + $OwnScreen | Where-Object { $_ -eq $script:NormalDraft }) -join '')"
                if ($script:NormalOwn) { "main monitor=$($script:NormalOwn.Screen)|$($script:NormalOwn.Scale)|$(@($script:NormalOwn.Off) -join ',')" }
            }
            function Read-File { if (Test-Path -LiteralPath $SettingsFile) { Get-Content -LiteralPath $SettingsFile -Raw } }
            # A PC from a small laptop to an ultrawide, in the units Windows gives a window.
            $areas = @(3840, 1032), @(5120, 1392), @(2560, 1392), @(1920, 1032), @(1536, 816), @(1366, 720), @(1280, 672), @(1024, 728), @(1080, 1872), @(853, 432)
            $sized = 0
            $looked = 0
            # Words that do not fit. A name you typed yourself may be longer than any space for it.
            function Find-Cut { @(Get-CutText $script:Window.Content | Where-Object { $_ -notlike '*long name*' } | Select-Object -Unique) }
            $typed = '27', '60', '0,5', '24.5', 'My "profile" 1', '', '  spaces  ', 'VR.json', '3', ('long name ' * 12), '{0} & <b> %PATH%', "$([char]0xE9)$([char]0x4E2D)", 'sim'
            try {
                Remove-Item -LiteralPath $SettingsFile, $StateFile -Force -ErrorAction SilentlyContinue
                Reset-Screens
                $Apps.Clear()
                $script:AppOrder = @()
                foreach ($key in 'SimHub', 'Chief', 'VoiceAttack', 'OBS', 'FanControl', 'Afterburner', 'RaceLab', 'Beyond') { $Apps[$key] = New-AppEntry $key $stDummy; $script:AppOrder += $key }
                Open-Setup
                Invoke-Click $script:Ui.SaveButton
                $script:Window.UpdateLayout()
                $saved = 0
                $dropped = 0
                for ($step = 1; $step -le $clicks; $step++) {
                    $page = Get-Shown
                    if ($step -eq 1 -or $random.Next(100) -lt 12) {
                        $sized++
                        if ($step -eq 1 -or $random.Next(3) -eq 0) {
                            $area = $areas[$random.Next($areas.Count)]
                            $script:AreaOverride = @{ Width = $area[0]; Height = $area[1] }
                            Set-WindowFit
                            $trail.Add("screen $($area -join ' x ')")
                        } elseif ($random.Next(6) -eq 0) {
                            Reset-WindowSize
                            $trail.Add('usual size')
                        } else {
                            $way = ('T', 'B', 'L', 'R', 'TL', 'TR', 'BL', 'BR')[$random.Next(8)]
                            $script:Drag = New-DragState $way $area[0] $area[1]
                            foreach ($pull in 1..3) { Set-DragSize ($random.Next(-700, 700)) ($random.Next(-500, 500)); Update-Ui }
                            Stop-ResizeDrag
                            $trail.Add("drag $way to $([int]$script:Window.Width) x $([int]$script:Window.Height)")
                        }
                        $script:Window.UpdateLayout()
                        $last = @($trail | Select-Object -Last 8) -join ' > '
                        Assert-That ([math]::Abs($script:Window.ActualWidth - $script:Window.Width) -le 2 -and [math]::Abs($script:Window.ActualHeight - $script:Window.Height) -le 2) "Seed $seed, step ${step}: asked for $($script:Window.Width) x $($script:Window.Height), got $($script:Window.ActualWidth) x $($script:Window.ActualHeight). $last"
                        Assert-That ($script:Window.Width -le $area[0] * 0.9 + 1 -and $script:Window.Height -le $area[1] * 0.9 + 1) "Seed $seed, step ${step}: the window is too big for the screen. $last"
                        Assert-That ($script:Ui.Surface.ActualHeight -gt 500 -and [math]::Abs($script:Ui.Surface.ActualHeight * $script:Scale - $script:Window.Content.ActualHeight) -lt 24) "Seed $seed, step ${step}: the window does not fit its frame. $last"
                        Assert-That (-not $script:stCrashes.Count) "Seed $seed, step ${step}: $($script:stCrashes -join ' '). $last"
                        $cut = @(Find-Cut)
                        $looked++
                        Assert-That (-not $cut.Count) "Seed $seed, step ${step}: cut off on ${page} at $([math]::Round($script:Scale, 3)): $($cut -join ' ; '). $last"
                    }
                    $parts = New-Object System.Collections.Generic.List[object]
                    Find-Parts $script:Window.Content $parts
                    $moves = @($parts | Where-Object { $_ -is [System.Windows.Controls.Button] -and $_.Name -and $script:Ui[$_.Name] -eq $_ })
                    $pick = $parts[$random.Next($parts.Count)]
                    if ($moves.Count -and $random.Next(100) -lt 35) { $pick = $moves[$random.Next($moves.Count)] }
                    $what = "$page $($pick.GetType().Name) '$(if ($pick.Name) { $pick.Name } else { $pick.Content })'"
                    $trail.Add($what)
                    $form = $null
                    if ($page -eq 'SetupPage' -and $pick -eq $script:Ui.SaveButton) { $form = @(Read-Form) }
                    $file = Read-File
                    $choice = 0
                    if ($pick -is [System.Windows.Controls.ComboBox]) { $choice = $random.Next($pick.Items.Count); $pick.SelectedIndex = $choice; Update-Ui }
                    elseif ($pick -is [System.Windows.Controls.TextBox]) { $pick.Text = $typed[$random.Next($typed.Count)]; Update-Ui }
                    else {
                        if ($pick -is [System.Windows.Controls.Primitives.ToggleButton]) { $pick.IsChecked = -not $pick.IsChecked }
                        Invoke-Click $pick
                    }
                    # Backup and share say what they did.
                    if ($page -eq 'OptionsPage' -and $stNotes.Count -eq 1 -and $stNotes[0] -match '^(Backup saved|Saved in|Race Mode could not open that file)|is added\. Look it over|You already have 12 modes') { $script:stShared++; $stNotes.Clear() }
                    $script:Window.UpdateLayout()
                    $now = Get-Shown
                    $last = @($trail | Select-Object -Last 8) -join ' > '
                    Assert-That ($pages -contains $now) "Seed $seed, step ${step}: the screens showing are '$now'. $last"
                    Assert-That (-not $stNotes.Count -and -not $script:stCrashes.Count) "Seed $seed, step ${step}: $($stNotes -join ' ') $($script:stCrashes -join ' '). $last"
                    Assert-That (-not $script:Busy -and $script:Ui.Cards.IsEnabled -and $script:Ui.Tools.IsEnabled) "Seed $seed, step ${step}: the buttons stayed off. $last"
                    Assert-That (($script:Ui.StylePick.Visibility -eq 'Visible') -eq ($now -eq 'HomePage')) "Seed $seed, step ${step}: the Style button is wrong on $now. $last"
                    Assert-That (($script:Page -eq 'Setup') -eq (@('SetupPage', 'ProfilePage', 'OptionsPage', 'TriplesPage', 'QuietPage', 'FindPage') -contains $now)) "Seed $seed, step ${step}: the window has the height of $($script:Page) on $now. $last"
                    if ($now -ne $page -or $random.Next(10) -eq 0) {
                        $cut = @(Find-Cut)
                        $looked++
                        Assert-That (-not $cut.Count) "Seed $seed, step ${step}: cut off on ${now}: $($cut -join ' ; '). $last"
                    }
                    if ($form) {
                        $saved++
                        Assert-That ($now -eq 'HomePage') "Seed $seed, step ${step}: Save went to $now. $last"
                        Open-Setup
                        $again = @(Read-Form)
                        $wrong = @(Compare-Object $form $again | ForEach-Object { "$($_.SideIndicator) $($_.InputObject)" })
                        Assert-That (-not $wrong.Count) "Seed $seed, step ${step}: Save changed something: $($wrong -join ' ; '). $last"
                        Close-Setup
                    } elseif ($page -ne 'HomePage') {
                        if ($pick -eq $script:Ui.CancelButton) { $dropped++ }
                        Assert-That ((Read-File) -ceq $file) "Seed $seed, step ${step}: the settings were saved without Save. $last"
                    }
                    if ($now -eq 'HomePage' -and $page -ne $now) {
                        Assert-That (@($script:Ui.StatusList.Children).Count -eq @(Get-StatusKeys).Count) "Seed $seed, step ${step}: the app tiles do not match the apps. $last"
                        $script:stScreens = 1 + $random.Next(4)
                    }
                }
                Assert-That ([System.IO.File]::ReadAllText($script:stLmuPick) -ceq $stIni) "Seed ${seed}: LMU's file was changed by Setup"
                Assert-That ([System.IO.File]::ReadAllText($script:stIrPlace) -ceq $stIrMonitor) "Seed ${seed}: iRacing's file was changed by Setup"
                Write-Report "      $($trail.Count) random moves, $sized window sizes, $looked looks for cut off words, $saved times Save, $dropped times Cancel, $($script:stSwitched) styles picked, $($script:stShared) files saved or loaded" 'DarkGray'
            } finally {
                foreach ($name in $real.Keys) { Set-Item "function:script:$name" $real[$name] }
                $script:Drag = $null
                $script:AreaOverride = @{ Width = 1920; Height = 1032 }
                Reset-WindowSize
                $script:AreaOverride = $null
                $script:AdminBlocked = @()
                $script:Problems = 0
                foreach ($name in $pages) { $script:Ui[$name].Visibility = $(if ($name -eq 'HomePage') { 'Visible' } else { 'Collapsed' }) }
                Set-WindowPage 'Home'
                Clear-LeftAdmin
                Set-PinHelp $false
                Set-HomeView 'Apps'
                Remove-Item -LiteralPath $SettingsFile, $StateFile, (Get-ScreenOnlyFile), (Get-QuietFile), (Get-QuietPickFile) -Force -ErrorAction SilentlyContinue
                Import-QuietPicks
                $script:Ui.SetupTitle.Visibility = 'Collapsed'
                $script:Ui.HomeTitle.Visibility = 'Visible'
                Reset-Screens
                $Apps.Clear()
                $script:AppOrder = @()
                $script:Look = @{ Light = $false; Match = $false }
                $script:CheckUpdates = $true
                $script:CloseAi = $true
                $script:CloseVr = $true
                $script:LmuSwap = $false
                $script:Triples = New-Triples
                $script:LmuFolderOverride = Join-Path $stTemp 'no lmu'
                $script:IrFolderOverride = Join-Path $stTemp 'no iracing'
                $script:stIrPlace = ''
                Remove-Item -LiteralPath (Get-TriplesFile), (Get-TriplesStoreFile), (Get-IrStoreFile) -Force -ErrorAction SilentlyContinue
                foreach ($sim in @($SimGfx.Keys)) { $script:SimGfxOn[$sim] = $false }
                Reset-Look
            }
        }

        Invoke-Case 'Pictures of the main screens' {
            function Get-ScreenList { New-FakeScreens 4 }
            $Apps.Clear()
            $script:AppOrder = @('Steam', 'SteamVR', 'SimHub', 'Chief', 'RaceLab', 'Paints', 'Discord', 'Chrome')
            foreach ($key in $script:AppOrder) {
                $file = $stDummy
                if ($key -eq 'SteamVR') { $file = '' }
                $Apps[$key] = New-AppEntry $key $file
            }
            Reset-Screens
            $Screens['Monitor'].Screen = Get-CurrentScreen
            $Screens['VR'].Sim = 'iRacing'
            $Screens['Monitor'].Sim = 'LMU'
            $script:Configured = $true
            Set-LastMode 'VR'
            $script:Ui.LogBox.Clear()
            $script:Ui.StatusText.Text = 'Pick a mode'
            Update-Cards
            Save-Picture (Join-Path $stResults 'main.png')
            Open-Setup
            Save-Picture (Join-Path $stResults 'setup.png')
            Close-Setup
            # All three "Start minimized" choices at once, with several screens and with one.
            foreach ($key in 'Steam', 'SimHub', 'RaceLab', 'Discord') { $Apps[$key].Minimized = $true }
            $Apps['Paints'].Minimized = $true
            function Test-MinimizeRows([string]$Name) {
                Open-Setup
                $script:Window.UpdateLayout()
                Update-Ui
                $seen = @()
                foreach ($row in $script:Ui.AppList.Children) {
                    $box = $row.FindName('Min')
                    $seen += Get-Choice $box
                    Assert-That ($box.ActualWidth -ge 70 -and $box.ActualHeight -ge 24) "$($row.Tag.Key): Start minimized is $($box.ActualWidth) x $($box.ActualHeight)"
                    $screen = $row.FindName('OpensOn')
                    if ($screen.Visibility -eq 'Visible') {
                        $space = Get-TextRoom $screen
                        foreach ($word in @($screen.Items) + 'Unplugged') {
                            $wide = Get-TextWidth $screen "$word"
                            Assert-That ($null -ne $space -and $wide -le $space) "$Name : Opens on '$word' needs $wide wide, the drop-down has $space"
                        }
                    }
                    # The wheel must scroll the list, not change the choice.
                    $turn = New-Object System.Windows.Input.MouseWheelEventArgs([System.Windows.Input.Mouse]::PrimaryDevice, 0, -120)
                    $turn.RoutedEvent = [System.Windows.UIElement]::PreviewMouseWheelEvent
                    $before = $box.SelectedIndex
                    $box.RaiseEvent($turn)
                    Assert-That ($turn.Handled -and $box.SelectedIndex -eq $before) "$Name : the mouse wheel was not passed to the list"
                    $room = Get-TextRoom $box
                    foreach ($word in $box.Items) {
                        $wide = Get-TextWidth $box "$word"
                        Assert-That ($null -ne $room -and $wide -le $room) "$Name : '$word' needs $wide wide, the drop-down has $room"
                    }
                }
                Write-Report "      $Name : 'Taskbar' needs $([math]::Ceiling((Get-TextWidth $box 'Taskbar'))) of $([math]::Floor($room))" 'DarkGray'
                foreach ($choice in '', 'taskbar', 'tray') { Assert-That ($seen -contains $choice) "No row shows '$choice'" }
                Save-Picture (Join-Path $stResults "$Name.png")
                # The open list is a window of its own, so it gets its own picture.
                $box = $script:Ui.AppList.Children[$script:Ui.AppList.Children.Count - 1].FindName('Min')
                $box.IsDropDownOpen = $true
                Update-Ui
                Wait-Seconds 1
                $popup = $box.Template.FindName('PART_Popup', $box)
                if ($popup -and $popup.Child -and $popup.Child.ActualWidth -ge 1) {
                    $child = $popup.Child
                    $bitmap = [System.Windows.Media.Imaging.RenderTargetBitmap]::new([int]$child.ActualWidth, [int]$child.ActualHeight, 96, 96, [System.Windows.Media.PixelFormats]::Pbgra32)
                    $bitmap.Render($child)
                    $png = New-Object System.Windows.Media.Imaging.PngBitmapEncoder
                    $png.Frames.Add([System.Windows.Media.Imaging.BitmapFrame]::Create($bitmap))
                    $stream = [System.IO.File]::Create((Join-Path $stResults "$Name-list.png"))
                    try { $png.Save($stream) } finally { $stream.Dispose() }
                } else { Write-Report "WARN  The open list could not be pictured for $Name" 'Yellow' }
                $box.IsDropDownOpen = $false
                Update-Ui
                Close-Setup
            }
            Test-MinimizeRows 'startmin-screens'
            & {
                function Get-ScreenList { New-FakeScreens 1 }
                Test-MinimizeRows 'startmin-one'
            }
            Set-LastMode ''
            Update-Cards
            Save-Picture (Join-Path $stResults 'main-no-mode.png')
            # The picture the Style screen shows: sample screens, with a few apps running.
            & {
                function Get-Process { foreach ($key in 'Steam', 'SteamVR', 'SimHub', 'Chief', 'Paints') { New-Object psobject -Property @{ ProcessName = @($Apps[$key].Processes)[0] } } }
                $Screens['VR'].Screen = '3840,2160,60'
                $Screens['Monitor'].Screen = '7680,2160,240'
                Set-LastMode 'VR'
                Update-Cards
                Save-Picture (Join-Path $stResults 'preview.png')
            }
            $Screens['VR'].Screen = ''
            $Screens['Monitor'].Screen = Get-CurrentScreen
            Set-LastMode ''
            Update-Cards
            $script:Look = @{ Light = $true; Match = $false }
            Reset-Look
            Set-LastMode 'Monitor'
            Update-Cards
            Save-Picture (Join-Path $stResults 'main-light.png')
            Open-Setup
            Save-Picture (Join-Path $stResults 'setup-light.png')
            Close-Setup
            Test-MinimizeRows 'startmin-light'
        }
    } finally {
        Get-Process -Name 'RaceModeDummy', 'RaceModeDummyWin' -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
        $script:Busy = $false
        try { $script:Window.Close() } catch { }
        Start-Sleep -Milliseconds 500
        Remove-Item -LiteralPath $stTemp -Recurse -Force -ErrorAction SilentlyContinue
        Remove-Item -LiteralPath $QuietRunOnce -Recurse -Force -ErrorAction SilentlyContinue
    }
}

Write-Report ''
$stColor = 'Green'
if ($script:stFail) { $stColor = 'Red' }
Write-Report "$($script:stPass) passed, $($script:stFail) failed" $stColor
Set-Content -LiteralPath (Join-Path $stResults 'report.txt') -Value $stLines -Encoding UTF8
exit $script:stFail
