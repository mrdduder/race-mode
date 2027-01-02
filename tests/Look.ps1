# Takes a picture of every screen in one style, with made up modes and apps. Nothing on this PC is changed.
# powershell -NoProfile -ExecutionPolicy Bypass -STA -File tests\Look.ps1 -StyleName Dash
param([string]$StyleName = 'Minimalist')

$ErrorActionPreference = 'Stop'
$lkRoot = Split-Path -Parent $PSScriptRoot
$lkOut = [System.IO.Path]::Combine($PSScriptRoot, 'results', 'look', $StyleName)
$lkTemp = [System.IO.Path]::Combine([System.IO.Path]::GetTempPath(), "RaceModeLook-$PID")
[void][System.IO.Directory]::CreateDirectory($lkOut)
[void][System.IO.Directory]::CreateDirectory($lkTemp)
$lkCuts = New-Object System.Collections.Generic.List[string]

. (Join-Path $lkRoot 'RaceMode.ps1') -NoShow -StyleName $StyleName

# The helpers of the self-test that are of use here too.
$lkTree = [System.Management.Automation.Language.Parser]::ParseFile((Join-Path $PSScriptRoot 'SelfTest.ps1'), [ref]$null, [ref]$null)
foreach ($lkName in 'Get-CutText', 'New-FakeScreens', 'New-FakeRow') {
    $lkFound = $lkTree.Find({ param($node) $node -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $node.Name -eq $lkName }, $true)
    . ([scriptblock]::Create($lkFound.Extent.Text))
}

$lkIni = @('[COMPONENTS]', 'VideoResW=2560', 'VideoResH=1440', 'VideoRefreshRate=0', 'VideoMode=42', 'WindowedMode=0', 'Borderless=1', 'SubViews=0', 'UseSubViewParams=1',
    'ViewParams=(0.540, 0.340, 0.600, 15.000, 0.037) // screen width (m)', 'LeftView=(0.540, 0.340, 0.600, 15.000, 0.037)', 'RightView=(0.540, 0.340, 0.600, 15.000, 0.037)', 'CustomVidRes=(0, 0)')

function Save-Look([string]$Name) {
    $script:Window.UpdateLayout()
    Wait-Seconds 1
    foreach ($cut in @(Get-CutText $script:Window.Content | Select-Object -Unique)) { $lkCuts.Add("$StyleName, ${Name}: $cut") }
    $visual = $script:Window.Content
    # Drawn at twice the size, to see it as sharp as on a good screen.
    $bitmap = [System.Windows.Media.Imaging.RenderTargetBitmap]::new([int]$visual.ActualWidth * 2, [int]$visual.ActualHeight * 2, 192, 192, [System.Windows.Media.PixelFormats]::Pbgra32)
    $bitmap.Render($visual)
    $png = New-Object System.Windows.Media.Imaging.PngBitmapEncoder
    $png.Frames.Add([System.Windows.Media.Imaging.BitmapFrame]::Create($bitmap))
    $stream = [System.IO.File]::Create((Join-Path $lkOut "$Name.png"))
    try { $png.Save($stream) } finally { $stream.Dispose() }
}

function Show-Note([string]$Text) { $lkCuts.Add("$StyleName, a message showed: $Text") }
$SettingsDir = $lkTemp
$SettingsFile = Join-Path $lkTemp 'settings.json'
$StateFile = Join-Path $lkTemp 'lastmode.txt'
$script:AreaOverride = @{ Width = 2560; Height = 1392 }

$lkReal = ${function:Get-Process}
$lkOpen = @()
function Get-Process { foreach ($name in $lkOpen) { New-Object psobject -Property @{ ProcessName = $name; Id = 1; SessionId = 1; Path = '' } } }
function Find-QuietApps($Items) {
    $found = @{}
    foreach ($item in $Items) { $found[$item.Key] = '' }
    foreach ($key in 'OneDrive', 'Dropbox', 'Epic', 'Teams', 'Discord') { $found[$key] = 'Running now' }
    foreach ($key in 'CreativeCloud', 'EA', 'Xbox', 'WhatsApp', 'WallpaperEngine', 'Spotify', 'Chrome', 'Edge') { $found[$key] = 'Installed' }
    return $found
}

try {
    $script:Window.WindowStartupLocation = 'Manual'
    $script:Window.Left = -4000
    $script:Window.ShowInTaskbar = $false
    $script:Started = $true
    $script:Window.Show()
    $script:Window.UpdateLayout()

    Clear-Settings
    $Apps.Clear()
    $script:ModeNames = @('VR', 'Monitor', 'm1', 'm2', 'm3')
    $Screens['VR'] = New-Mode 'iRacing VR' 'headset'
    $Screens['Monitor'] = New-Mode 'LMU Monitor' 'monitor'
    $Screens['m1'] = New-Mode 'iRacing Monitor' 'wheel'
    $Screens['m2'] = New-Mode 'League Night' 'flag'
    $Screens['m3'] = New-Mode 'Streaming' 'camera'
    $Screens['VR'].Screen = '3840,2160,60'
    $Screens['Monitor'].Screen = '7680,2160,240'
    $Screens['m1'].Screen = '7680,2160,240'
    $Screens['m2'].Screen = '3840,2160,120'
    $Screens['VR'].Sim = 'iRacing'
    $Screens['Monitor'].Sim = 'LMU'
    # Pretend speakers and microphones.
    function Get-SoundList { @(@{ Part = 'Out'; Id = 'a'; Name = 'Headphones (Bigscreen Beyond)' }, @{ Part = 'Out'; Id = 'b'; Name = 'Speakers (Realtek(R) Audio)' }, @{ Part = 'In'; Id = 'c'; Name = 'Microphone (Bigscreen Beyond)' }) }
    $Screens['VR'].SoundOut = @{ Id = 'a'; Name = 'Headphones (Bigscreen Beyond)' }
    $Screens['VR'].SoundIn = @{ Id = 'c'; Name = 'Microphone (Bigscreen Beyond)' }
    foreach ($key in 'Steam', 'SteamVR', 'SimHub', 'Chief', 'RaceLab', 'GoFast', 'Paints', 'VNM', 'Beyond') {
        if (-not $Catalog.Contains($key)) { continue }
        $Apps[$key] = New-AppEntry $key 'C:\Windows\System32\notepad.exe'
        if ($Catalog[$key].Url) { $Apps[$key].Path = '' }
        $script:AppOrder += $key
        foreach ($id in $ModeNames) { $Apps[$key].On[$id] = $true }
    }
    $script:Configured = $true
    Set-LastMode 'VR'
    $lkOpen = @($script:AppOrder | Select-Object -First 7 | ForEach-Object { @($Apps[$_].Processes)[0] })
    $script:Ui.StylePick.IsEnabled = $true
    Update-Cards
    $script:Ui.StatusText.Text = 'iRacing VR is ready'
    Save-Look '1 main'
    Open-StylePage
    Save-Look '1 styles'
    Close-StylePage
    Save-QuietState @{ On = $true; Notify = $false; Apps = @(foreach ($name in 'OneDrive', 'Dropbox', 'Epic Games Launcher', 'Microsoft Teams') { @{ Key = $name; Label = $name; File = ''; Arguments = ''; App = '' } }) }
    function Get-QuietNote { 'Closed by Quiet PC: Dropbox, Epic Games Launcher, Microsoft Teams, OneDrive. Pop-ups are off.' }
    Update-Cards
    $script:Ui.StatusText.Text = 'Quiet PC is on'
    Save-Look '1 main, Quiet PC on'
    Remove-Item -LiteralPath (Get-QuietFile)
    Update-Cards
    Set-HomeView 'Log'
    Write-Log '--- iRacing VR ---'
    Write-Log 'READY TO RACE.'
    Set-PinHelp $true
    Save-Look '2 activity'
    Set-PinHelp $false
    Set-HomeView 'Apps'
    Open-Setup
    $lkRoom = $script:Ui.AppScroll.ViewportHeight
    Save-Look '3 setup'
    Write-Host "      Setup: extra $($script:SetupExtra), list $lkRoom then $($script:Ui.AppScroll.ViewportHeight), window $($script:Window.Height), parts $(@($script:Ui.SetupPage.RowDefinitions | ForEach-Object { [math]::Round($_.ActualHeight, 1) }) -join ' ')"
    Open-OptionsPage
    Save-Look '4 options'
    Close-OptionsPage
    Open-QuietPage
    Save-Look '5 quiet'
    Exit-QuietPage
    Open-ProfilePage
    Save-Look '6 profiles'
    Close-ProfilePage
    Close-Setup
    & {
        function Get-ScreenList { New-FakeScreens 4 }
        Open-Setup
        Add-ModeDraft
        Save-Look '7 setup, four screens, a new mode'
        Open-OptionsPage
        $script:Ui.NormalSides.IsChecked = $true
        Set-NormalOwn '7680,2160,240' '200' (Get-SideIds)
        Save-Look '7 options, four screens, own main monitor'
        Close-OptionsPage
        Close-Setup
    }
    & {
        # Three screens in a row, with LMU's file there and then not there.
        function Get-ScreenList { New-FakeRow }
        $script:lkSays = @{ Name = 'LG ULTRAGEAR'; Code = ''; Inches = 26.97 }
        function Get-MonitorFacts($Screen) { return $script:lkSays }
        $script:LmuFolderOverride = Join-Path $lkTemp 'SteamLibrary\steamapps\common\Le Mans Ultimate'
        $script:IrFolderOverride = Join-Path $lkTemp 'Documents\iRacing'
        function Get-ScreenRate($Screen) { return $(if ($Screen.Main) { 240 } else { 60 }) }
        function Get-ScreenRates($Screen, [int]$Width, [int]$Height) { return 60, 120, 144, 240 }
        function Get-CurrentScreen { return '2560,1440,240' }
        # A box of its own, in the same place where the window is.
        function Save-Box($Box, [string]$Name) {
            $Box.Left = -4000
            $Box.WindowStartupLocation = 'Manual'
            if (-not $Box.IsVisible) { $Box.Show() }
            $Box.UpdateLayout()
            $lkWindow = $script:Window
            try { $script:Window = $Box; Save-Look $Name } finally { $script:Window = $lkWindow }
        }
        Open-Setup
        Open-TriplesPage
        Save-Look '7 triples, no file'
        [void][System.IO.Directory]::CreateDirectory((Join-Path $script:LmuFolderOverride 'UserData'))
        Set-Content -LiteralPath (Join-Path $script:LmuFolderOverride 'UserData\Config_DX11.ini') -Value $lkIni
        Set-Content -LiteralPath (Join-Path $script:LmuFolderOverride 'UserData\Config_DX11.ini_old') -Value $lkIni
        [void][System.IO.Directory]::CreateDirectory($script:IrFolderOverride)
        Set-Content -LiteralPath (Join-Path $script:IrFolderOverride 'rendererDX11Monitor.ini') -Value (@('[Display]') + @('windowedXPos', 'windowedYPos', 'windowedWidth', 'windowedHeight', 'fullScreen', 'border' | ForEach-Object { "$_=0" }) + '[MonitorSetup]' + @('NumMonitors', 'RenderViewPerMonitor', 'ViewingDist', 'MonitorWidth', 'ScreenWidth', 'ScreenAngles' | ForEach-Object { "$_=0" }))
        $script:lkSays = @{ Name = 'GO27Q24G'; Code = ''; Inches = 26.6 }
        Open-TriplesPage
        $script:Ui.TriplesAllow.IsChecked = $true
        $script:Ui.TriplesIrAllow.IsChecked = $true
        $script:Ui.TriplesDistance.Text = '24'
        Invoke-Safely { Close-TriplesPage }
        Save-Look '7 triples, a number missing'
        $script:Ui.TriplesAngle.Text = '55'
        $script:Ui.TriplesGap.Text = '0.31'
        Show-TriplesNote ''
        Save-Look '7 triples, own numbers'
        # The longest it can say: another one picked than the one it sees.
        $script:TriplesSeen = @{ Name = 'x'; Listed = @(Get-MonitorList | Sort-Object -Property { $_.Title.Length } -Descending)[0]; Inches = 31.5 }
        Update-TriplesHint
        Save-Look '7 triples, another monitor'
        $script:TriplesSeen = Find-TriplesMonitor $script:TriplesList
        Use-MonitorNumbers (Get-PickedMonitor)
        Show-TriplesNote ''
        Save-Look '7 triples'
        $script:Ui.TriplesBorder.IsChecked = $true
        $script:Ui.TriplesBorder.RaiseEvent((New-Object System.Windows.RoutedEventArgs([System.Windows.Controls.Primitives.ButtonBase]::ClickEvent)))
        $script:Ui.TriplesStretch.IsChecked = $true
        Save-Look '7 triples, border'
        $script:Ui.TriplesBorder.IsChecked = $false
        Show-TriplesNote ''
        $lkGuide = New-TriplesGuideBox
        foreach ($lkTab in $GuideTabs.Keys) { Show-GuideTab $lkGuide $lkTab; Save-Box $lkGuide "8 guide, $lkTab" }
        $lkGuide.Close()
        $lkJob = New-LineUpBox $script:TriplesList (Get-RowOrder $script:TriplesList @()).Ids
        Save-Box $lkJob.Window '8 line up'
        $lkJob.Window.Close()
        # The wizard, every step, and what the check can say.
        $lkWizard = New-WizardBox
        foreach ($lkStep in @(Get-WizardSteps)) {
            Show-WizardStep $lkWizard $lkStep
            if ($lkStep -eq 'Angle') { $lkWizard.FindName('AcrossBox').Text = '49' }
            Save-Box $lkWizard "8 wizard, $lkStep"
        }
        $script:Ui.TriplesAllow.IsChecked = $false
        $script:Ui.TriplesIrAllow.IsChecked = $false
        foreach ($lkStep in 'Sim', 'Done') { Show-WizardStep $lkWizard $lkStep; Save-Box $lkWizard "8 wizard, another sim, $lkStep" }
        $lkWizard.Close()
        $script:Ui.TriplesAllow.IsChecked = $true
        $script:Ui.TriplesIrAllow.IsChecked = $true
        foreach ($lkSims in @('Other'), @('LMU', 'iRacing', 'Other')) { $lkSteps = New-TriplesHelpBox $lkSims; Save-Box $lkSteps "8 steps, $($lkSims.Count) sims"; $lkSteps.Close() }
        foreach ($lkPlace in 0, 1) { $lkLines = New-AlignBox $lkPlace 2560 1440; Save-Box $lkLines "8 lines, $(('left', 'center')[$lkPlace])"; $lkLines.Close() }
        $lkCheck = New-CheckBox
        Save-Box $lkCheck '8 check, not set up'
        $lkCheck.Close()
        & {
            $script:Triples = Copy-Triples $script:TriplesDraft
            $script:Triples.Allow = $true
            $script:Triples.IrAllow = $true
            $script:lkLast = 'm1'
            function Get-TriplesModeList { return 'm1' }
            function Get-LastMode { return $script:lkLast }
            function Get-RunningGame { }
            function Get-LmuProcess { return @() }
            $lkCheck = New-CheckBox
            Save-Box $lkCheck '8 check, things to fix'
            function Get-ScreenRate($Screen) { return 240 }
            Enter-LmuTriples
            $script:Triples.IrAllow = $false
            Update-CheckBox $lkCheck
            Save-Box $lkCheck '8 check, all right'
            # LMU is open, on two of the three screens, and then opened before it was set.
            function Get-LmuProcess { return @(@{ Id = 1 }) }
            function Get-RunningGame { return @{ ProcessName = 'Le Mans Ultimate' } }
            function Get-LmuWindow { return @{ Window = 1; X = -8; Y = -31; Width = 7696; Height = 1479; Framed = $true; In = @{ X = 0; Y = 0; Width = 7680; Height = 1440 } } }
            Update-CheckBox $lkCheck
            Save-Box $lkCheck '8 check, LMU on two screens'
            $script:Triples.Border = $true
            function Get-LmuWindow { return @{ Window = 1; X = -2568; Y = -31; Width = 7696; Height = 1479; Framed = $true; In = @{ X = -2560; Y = 0; Width = 7680; Height = 1440 } } }
            Update-CheckBox $lkCheck
            Save-Box $lkCheck '8 check, LMU still with its border'
            function Get-LmuWindow { return @{ Window = 1; X = 0; Y = 0; Width = 2560; Height = 1440; Framed = $false; In = @{ X = 0; Y = 0; Width = 2560; Height = 1440 } } }
            Set-Content -LiteralPath $script:TriplesFile -Value $lkIni
            Update-CheckBox $lkCheck
            Save-Box $lkCheck '8 check, LMU opened before'
            $lkCheck.Close()
            Set-Content -LiteralPath $script:TriplesFile -Value $lkIni
            $script:Triples = New-Triples
        }
        $script:Triples.Distance = 61
        $lkFov = New-FovBox
        Save-Box $lkFov '8 fov'
        $lkFov.Close()
        $script:Triples = New-Triples
        $lkUpdate = New-UpdateAsk @{ Version = '5.6'; Setup = @{ Name = 'x' } } 'Monitor Gaming'
        Save-Box $lkUpdate '8 update before a mode'
        $lkUpdate.Close()
        $lkUpdate = New-UpdateAsk @{ Version = '5.6'; Setup = @{ Name = 'x' } } ''
        Save-Box $lkUpdate '8 update after a mode'
        $lkUpdate.Close()
        $lkKeep = New-KeepBox
        Save-Box $lkKeep '8 keep'
        $lkKeep.Close()
        $lkAsk = New-AskBox
        Save-Box $lkAsk '8 ask Claude'
        $lkAsk.Close()
        $script:Look = @{ Light = $true; Match = $false }
        Reset-Look
        Save-Look '9 triples, light'
        $lkGuide = New-TriplesGuideBox 'Nvidia'
        Save-Box $lkGuide '9 guide, light'
        $lkGuide.Close()
        $lkWizard = New-WizardBox
        Show-WizardStep $lkWizard 'Angle'
        Save-Box $lkWizard '9 wizard, light'
        $lkWizard.Close()
        $lkCheck = New-CheckBox
        Save-Box $lkCheck '9 check, light'
        $lkCheck.Close()
        $lkFov = New-FovBox
        Save-Box $lkFov '9 fov, light'
        $lkFov.Close()
        $lkAsk = New-AskBox
        Save-Box $lkAsk '9 ask Claude, light'
        $lkAsk.Close()
        $script:Look = @{ Light = $false; Match = $false }
        Reset-Look
        $lkHelp = New-TriplesHelpBox
        $lkHelp.Left = -4000
        $lkHelp.WindowStartupLocation = 'Manual'
        $lkHelp.Show()
        $lkHelp.UpdateLayout()
        $lkWindow = $script:Window
        try { $script:Window = $lkHelp; Save-Look '7 triples, the first time' } finally { $script:Window = $lkWindow }
        $lkHelp.Close()
        Set-TriplesJoined $true
        Update-TriplesHint
        Save-Look '7 triples, Surround'
        Set-TriplesJoined $false
        Close-TriplesPage
        Save-Look '7 triples, the new mode in setup'
        Close-Setup
        $script:LmuFolderOverride = ''
        $script:IrFolderOverride = ''
    }
    $script:Look = @{ Light = $true; Match = $false }
    Reset-Look
    Update-Cards
    Save-Look '8 main, light'
    Open-Setup
    Save-Look '9 setup, light'
    Close-Setup
} finally {
    ${function:Get-Process} = $null
    Set-Content -LiteralPath (Join-Path $lkOut 'cut.txt') -Value $lkCuts -Encoding UTF8
    $lkCuts | ForEach-Object { Write-Host "CUT   $_" -ForegroundColor Yellow }
    $script:Busy = $false
    try { $script:Window.Close() } catch { }
    Remove-Item -LiteralPath $lkTemp -Recurse -Force -ErrorAction SilentlyContinue
}
Write-Host "Pictures of $StyleName saved."
