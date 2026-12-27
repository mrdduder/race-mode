# Builds RaceMode.exe and the installer. Runs on Windows, on GitHub or on your own PC.
#   powershell -ExecutionPolicy Bypass -File app\build.ps1
# Needs nothing but Windows for RaceMode.exe. The installer also needs Inno Setup 6 (free).
param([switch]$ExeOnly)
$ErrorActionPreference = 'Stop'
$source = Split-Path -Parent $PSScriptRoot
$out = Join-Path $PSScriptRoot 'out'
[void](New-Item -ItemType Directory -Path $out -Force)
$text = [System.IO.File]::ReadAllText((Join-Path $source 'RaceMode.ps1'))
if ($text -notmatch "(?m)^\`$AppVersion = '([\d.]+)'") { throw 'No version found in RaceMode.ps1' }
$version = $Matches[1]
$four = @($version.Split('.')) + '0', '0', '0'
$four = ($four[0..3]) -join '.'

# The program's icon is the Minimalist one, whatever its file is called in this version.
$icon = Get-ChildItem -LiteralPath (Join-Path $source 'Styles\Minimalist\Icons') -Filter 'Race Mode Minimalist*.ico' | Select-Object -First 1
Copy-Item -LiteralPath $icon.FullName -Destination (Join-Path $PSScriptRoot 'RaceMode.ico') -Force

$versionFile = Join-Path $out 'Version.cs'
Set-Content -LiteralPath $versionFile -Encoding UTF8 -Value "using System.Reflection; [assembly: AssemblyVersion(`"$four`")] [assembly: AssemblyFileVersion(`"$four`")] [assembly: AssemblyInformationalVersion(`"$version`")]"
$csc = Join-Path $env:SystemRoot 'Microsoft.NET\Framework64\v4.0.30319\csc.exe'
$exe = Join-Path $out 'RaceMode.exe'
& $csc /nologo /target:winexe /platform:anycpu /optimize+ /warnaserror+ "/out:$exe" "/win32icon:$(Join-Path $PSScriptRoot 'RaceMode.ico')" `
    "/win32manifest:$(Join-Path $PSScriptRoot 'RaceMode.manifest')" "/reference:$([psobject].Assembly.Location)" /reference:System.Windows.Forms.dll `
    (Join-Path $PSScriptRoot 'RaceMode.cs') $versionFile
if ($LASTEXITCODE) { throw "RaceMode.exe did not build (code $LASTEXITCODE)" }
Write-Host "Built $exe, version $four"
if ($ExeOnly) { return }

$places = @("${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe", "$env:ProgramFiles\Inno Setup 6\ISCC.exe", "$env:LOCALAPPDATA\Programs\Inno Setup 6\ISCC.exe")
$iscc = $places | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
if (-not $iscc) { throw 'Inno Setup 6 was not found. Get it from https://jrsoftware.org/isdl.php' }
& $iscc /Q "/DAppVersion=$version" "/DSource=$source" "/O$out" (Join-Path $PSScriptRoot 'installer.iss')
if ($LASTEXITCODE) { throw "The installer did not build (code $LASTEXITCODE)" }
Get-ChildItem -LiteralPath $out -Filter 'RaceMode-Setup-*.exe' | ForEach-Object { Write-Host "Built $($_.FullName), $([math]::Round($_.Length / 1MB, 1)) MB" }
