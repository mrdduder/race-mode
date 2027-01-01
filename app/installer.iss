; The Race Mode installer (Inno Setup). Installs for you only, so Windows does not ask for an administrator.
; Built by build.ps1, which passes AppVersion and Source.
#ifndef AppVersion
  #define AppVersion "0.0"
#endif

[Setup]
AppId={{6E1F6B0B-6B5C-4E0B-9B37-52414345304D}
AppName=Race Mode
AppVersion={#AppVersion}
AppVerName=Race Mode {#AppVersion}
AppPublisher=Duder Racing
AppPublisherURL=https://github.com/mrdduder/race-mode
AppSupportURL=https://discord.gg/pzcnCEXQZT
VersionInfoVersion={#AppVersion}
VersionInfoDescription=Race Mode installer
; Next to your settings, where the zip version has always been.
DefaultDirName={userdocs}\RaceMode
UsePreviousAppDir=yes
DirExistsWarning=no
DisableProgramGroupPage=yes
DisableWelcomePage=yes
DisableReadyPage=yes
PrivilegesRequired=lowest
MinVersion=10.0
ArchitecturesInstallIn64BitMode=x64compatible
OutputBaseFilename=RaceMode-Setup-{#AppVersion}
SetupIconFile={#Source}\app\RaceMode.ico
UninstallDisplayIcon={app}\RaceMode.exe
UninstallDisplayName=Race Mode
WizardStyle=modern
Compression=lzma2/max
SolidCompression=yes
CloseApplications=force
RestartApplications=no
; Has Windows look at the icons again. It keeps the old picture of a program otherwise.
ChangesAssociations=yes

[InstallDelete]
; Icons and pictures carry the version in their names, so the ones of the last version would pile up.
Type: filesandordirs; Name: "{app}\Styles\Minimalist\Icons"
Type: filesandordirs; Name: "{app}\Styles\Lap Data\Icons"
Type: filesandordirs; Name: "{app}\Styles\Dash\Icons"
Type: filesandordirs; Name: "{app}\Styles\Telemetry\Icons"
Type: filesandordirs; Name: "{app}\Styles\Carbon\Icons"
Type: filesandordirs; Name: "{app}\Styles\Timing Tower\Icons"
Type: filesandordirs; Name: "{app}\Styles\80s Dash\Icons"
Type: filesandordirs; Name: "{app}\Styles\Flag Wave\Icons"
Type: filesandordirs; Name: "{app}\Styles\Tachometer\Icons"
Type: filesandordirs; Name: "{app}\Styles\Neon Night\Icons"
; This style got another font in 5.4.1.
Type: filesandordirs; Name: "{app}\Styles\Timing Tower\Fonts"

[Files]
Source: "{#Source}\app\out\RaceMode.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#Source}\RaceMode.ps1"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#Source}\Race Mode.bat"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#Source}\README.txt"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#Source}\LICENSE"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#Source}\VR\*"; DestDir: "{app}\VR"; Flags: ignoreversion
Source: "{#Source}\Styles\*"; DestDir: "{app}\Styles"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{userprograms}\Race Mode"; Filename: "{app}\RaceMode.exe"; WorkingDir: "{app}"; Comment: "One click switches between VR and monitor sim racing"

[Run]
; A normal install offers to open it. An update from inside Race Mode opens it again by itself.
Filename: "{app}\RaceMode.exe"; Description: "Open Race Mode"; WorkingDir: "{app}"; Flags: nowait postinstall skipifsilent
Filename: "{app}\RaceMode.exe"; Parameters: "-Updated"; WorkingDir: "{app}"; Flags: nowait; Check: ReopenAfterUpdate

[UninstallRun]
; Quiet PC may still be on: what it closed is opened again and Do Not Disturb goes off. Sims go back from triples.
Filename: "{app}\RaceMode.exe"; Parameters: "-Run QuietOff -ErrorFile ""{localappdata}\Temp\RaceModeUninstall.txt"""; WorkingDir: "{app}"; RunOnceId: "QuietOff"; Flags: waituntilterminated skipifdoesntexist

[UninstallDelete]
Type: dirifempty; Name: "{app}"

[Code]
function ReopenAfterUpdate: Boolean;
begin
  Result := WizardSilent and (ExpandConstant('{param:REOPEN|0}') = '1');
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
begin
  if CurUninstallStep <> usPostUninstall then exit;
  // Your settings stay unless you say so.
  if DirExists(ExpandConstant('{app}\Settings')) and not UninstallSilent then
    if MsgBox('Delete your Race Mode settings too?' + #13#10 + 'Choose No if you may install it again.', mbConfirmation, MB_YESNO or MB_DEFBUTTON2) = IDYES then
      DelTree(ExpandConstant('{app}\Settings'), True, True, True);
  RemoveDir(ExpandConstant('{app}'));
end;
