# Race Mode 3.0 - one click switches between VR and monitor sim racing.
# It closes your racing apps, sets your screen, and opens everything again.
#
# Nothing in this file needs editing. Use the Setup button in the app.
# Your settings are kept in the Settings folder next to this file.
#
# -Run VR, -Run Monitor or -Run Close does that action straight away (used by the desktop shortcuts).
# -NoShow loads everything without opening the window (used by the self-test).
param([string]$Run = '', [switch]$NoShow)

$ErrorActionPreference = 'Stop'

# Compared with the newest release on GitHub. Releases are tagged like v3.0 or v3.1.
$AppVersion = '3.0'
$AppRepo = 'mrdduder/race-mode'

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName PresentationFramework
Add-Type -AssemblyName PresentationCore
Add-Type -AssemblyName WindowsBase

# The console is hidden, so show startup errors in a message box.
trap {
    if ($NoShow) { break }          # let the self-test report it
    [void][System.Windows.Forms.MessageBox]::Show("$($_.Exception.Message)`n$($_.InvocationInfo.PositionMessage)", 'Race Mode error')
    exit 1
}

Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;

public static class RaceDisplay
{
    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
    public struct DEVMODE
    {
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string dmDeviceName;
        public short dmSpecVersion, dmDriverVersion, dmSize, dmDriverExtra;
        public int dmFields;
        public int dmPositionX, dmPositionY, dmDisplayOrientation, dmDisplayFixedOutput;
        public short dmColor, dmDuplex, dmYResolution, dmTTOption, dmCollate;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string dmFormName;
        public short dmLogPixels;
        public int dmBitsPerPel, dmPelsWidth, dmPelsHeight, dmDisplayFlags, dmDisplayFrequency;
        public int dmICMMethod, dmICMIntent, dmMediaType, dmDitherType;
        public int dmReserved1, dmReserved2, dmPanningWidth, dmPanningHeight;
    }

    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    static extern bool EnumDisplaySettingsW(string device, int mode, ref DEVMODE dm);

    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    static extern int ChangeDisplaySettingsW(ref DEVMODE dm, int flags);

    public static DEVMODE Current()
    {
        DEVMODE dm = new DEVMODE();
        dm.dmSize = (short)Marshal.SizeOf(typeof(DEVMODE));
        if (!EnumDisplaySettingsW(null, -1, ref dm)) throw new Exception("Could not read the main display.");
        return dm;
    }

    // Every mode Windows reports for the main display, as "width,height,hz".
    public static string[] Modes()
    {
        var list = new System.Collections.Generic.List<string>();
        DEVMODE dm = new DEVMODE();
        dm.dmSize = (short)Marshal.SizeOf(typeof(DEVMODE));
        for (int i = 0; EnumDisplaySettingsW(null, i, ref dm); i++)
        {
            if (dm.dmBitsPerPel != 32 || dm.dmPelsWidth < 1024) continue;
            string text = dm.dmPelsWidth + "," + dm.dmPelsHeight + "," + dm.dmDisplayFrequency;
            if (!list.Contains(text)) list.Add(text);
        }
        return list.ToArray();
    }

    // Returns 0 on success. Changes resolution and refresh rate of the main display.
    public static int SetMode(int width, int height, int hz)
    {
        DEVMODE dm = Current();
        dm.dmPelsWidth = width;
        dm.dmPelsHeight = height;
        dm.dmDisplayFrequency = hz;
        dm.dmFields = 0x80000 | 0x100000 | 0x400000;   // width, height, frequency
        int test = ChangeDisplaySettingsW(ref dm, 2);  // test only
        if (test != 0) return test;
        return ChangeDisplaySettingsW(ref dm, 1);      // apply and save
    }
}

public static class RaceScale
{
    // Windows has no documented call for display scaling. Types -3 (read) and -4 (set)
    // are the ones the Settings app uses, as documented by the open-source SetDPI project.
    [StructLayout(LayoutKind.Sequential)]
    public struct Header { public int type; public uint size; public uint adapterLow; public int adapterHigh; public uint id; }

    [StructLayout(LayoutKind.Sequential)]
    public struct ScaleGet { public Header header; public int minRel, curRel, maxRel; }

    [StructLayout(LayoutKind.Sequential)]
    public struct ScaleSet { public Header header; public int rel; }

    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
    public struct SourceName
    {
        public Header header;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string name;
    }

    [DllImport("user32.dll")]
    static extern int GetDisplayConfigBufferSizes(uint flags, out uint paths, out uint modes);
    [DllImport("user32.dll")]
    static extern int QueryDisplayConfig(uint flags, ref uint paths, IntPtr pathArray, ref uint modes, IntPtr modeArray, IntPtr topology);
    [DllImport("user32.dll", EntryPoint = "DisplayConfigGetDeviceInfo", CharSet = CharSet.Unicode)]
    static extern int GetName(ref SourceName info);
    [DllImport("user32.dll", EntryPoint = "DisplayConfigGetDeviceInfo")]
    static extern int GetScale(ref ScaleGet info);
    [DllImport("user32.dll", EntryPoint = "DisplayConfigSetDeviceInfo")]
    static extern int SetScale(ref ScaleSet info);

    static readonly int[] Steps = { 100, 125, 150, 175, 200, 225, 250, 300, 350, 400, 450, 500 };

    static Header Find(string gdiName)
    {
        uint paths, modes;
        if (GetDisplayConfigBufferSizes(2, out paths, out modes) != 0) throw new Exception("Could not list displays.");
        IntPtr p = Marshal.AllocHGlobal((int)paths * 72);
        IntPtr m = Marshal.AllocHGlobal((int)modes * 64);
        try
        {
            if (QueryDisplayConfig(2, ref paths, p, ref modes, m, IntPtr.Zero) != 0) throw new Exception("Could not query displays.");
            for (int i = 0; i < paths; i++)
            {
                SourceName n = new SourceName();
                n.header.type = 1;
                n.header.size = (uint)Marshal.SizeOf(typeof(SourceName));
                n.header.adapterLow = (uint)Marshal.ReadInt32(p, i * 72);
                n.header.adapterHigh = Marshal.ReadInt32(p, i * 72 + 4);
                n.header.id = (uint)Marshal.ReadInt32(p, i * 72 + 8);
                if (GetName(ref n) == 0 && n.name == gdiName) return n.header;
            }
        }
        finally { Marshal.FreeHGlobal(p); Marshal.FreeHGlobal(m); }
        throw new Exception("Main display not found for scaling.");
    }

    static ScaleGet Read(Header source)
    {
        ScaleGet g = new ScaleGet();
        g.header = source;
        g.header.type = -3;
        g.header.size = (uint)Marshal.SizeOf(typeof(ScaleGet));
        if (GetScale(ref g) != 0) throw new Exception("Could not read display scaling.");
        return g;
    }

    public static int Current(string gdiName)
    {
        ScaleGet g = Read(Find(gdiName));
        int rel = Math.Max(g.minRel, Math.Min(g.maxRel, g.curRel));
        return Steps[rel - g.minRel];   // -minRel is the index of the recommended value
    }

    public static bool Set(string gdiName, int percent)
    {
        Header source = Find(gdiName);
        ScaleGet g = Read(source);
        int index = Array.IndexOf(Steps, percent);
        if (index < 0) return false;
        int rel = index + g.minRel;
        if (rel < g.minRel || rel > g.maxRel) return false;
        ScaleSet s = new ScaleSet();
        s.header = source;
        s.header.type = -4;
        s.header.size = (uint)Marshal.SizeOf(typeof(ScaleSet));
        s.rel = rel;
        return SetScale(ref s) == 0;
    }
}

// Used for "Start minimized": finds an app's ordinary windows and minimizes them.
public static class RaceWindows
{
    delegate bool EnumProc(IntPtr window, IntPtr data);

    [DllImport("user32.dll")]
    static extern bool EnumWindows(EnumProc proc, IntPtr data);
    [DllImport("user32.dll")]
    static extern uint GetWindowThreadProcessId(IntPtr window, out uint processId);
    [DllImport("user32.dll")]
    static extern bool IsWindowVisible(IntPtr window);
    [DllImport("user32.dll")]
    static extern bool IsIconic(IntPtr window);
    [DllImport("user32.dll")]
    static extern IntPtr GetWindow(IntPtr window, uint command);
    [DllImport("user32.dll", EntryPoint = "GetWindowLongW")]
    static extern int GetWindowLong(IntPtr window, int index);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    static extern int GetWindowTextLengthW(IntPtr window);
    [DllImport("user32.dll")]
    static extern bool ShowWindowAsync(IntPtr window, int command);

    // Only windows with a minimize button. Overlays (always on top, click-through or tool
    // windows), splash screens and pop-up questions are left alone.
    public static long[] Find(int[] processIds)
    {
        var found = new System.Collections.Generic.List<long>();
        EnumWindows(delegate(IntPtr window, IntPtr data)
        {
            uint id;
            GetWindowThreadProcessId(window, out id);
            if (Array.IndexOf(processIds, (int)id) < 0) return true;
            if (!IsWindowVisible(window) || GetWindow(window, 4) != IntPtr.Zero) return true;   // 4 = owner
            if ((GetWindowLong(window, -16) & 0x00020000) == 0) return true;                    // minimize button
            if ((GetWindowLong(window, -20) & (0x08 | 0x20 | 0x80 | 0x08000000)) != 0) return true;
            if (GetWindowTextLengthW(window) == 0) return true;
            found.Add(window.ToInt64());
            return true;
        }, IntPtr.Zero);
        return found.ToArray();
    }

    public static bool IsMinimized(long window) { return IsIconic(new IntPtr(window)); }

    // 7 = minimize without taking the focus.
    public static void Minimize(long window) { ShowWindowAsync(new IntPtr(window), 7); }
}
'@

# ===================== KNOWN APPS =====================

# Only apps actually found on a PC are ever listed, so a long catalog costs the user nothing.
# Exe       = file names to accept.          Links = names in Windows' installed list or on shortcuts,
#                                             used when the file name is not certain.
# Places    = "root|folder" to search. PF = anywhere apps are usually installed: Program Files and drive
#             tops on every drive, AppData and Documents, then other top folders such as D:\Games.
# Folder    = name of the app's own folder. Anything running from it is closed with the app.
# Processes = process names that mean the app is running.   CloseAlso = helpers closed with it.
# Must      = the path must also match this (tells apart two products with the same file name).
# Portable  = often just unzipped, so folders with its name in Documents, Desktop and Downloads count.
# Where     = plain words for where it usually is, shown on the "Can't find one?" screen.
# Quit      = the app's own command for closing itself. It also works while the app runs as administrator.
# MinArg    = the app's own switch for starting out of the way, sent when "Start minimized" is ticked.
# Start     = starting toggles: Open in VR, Open in Monitor, Close on switch, Close All.
$Race       = @($true,  $true,  $true,  $true)
$VrOnly     = @($true,  $false, $true,  $true)
$Hardware   = @($true,  $true,  $false, $true)    # wheel and base software stays up across a switch
$Peripheral = @($true,  $true,  $false, $false)   # sound, mice and keyboards: never closed
$Personal   = @($false, $false, $false, $true)    # setup tools, motion and personal apps: not auto-opened
$Monitoring = @($false, $false, $false, $false)   # often run as administrator: untouched by default

$Catalog = [ordered]@{
    # ---- Core ----
    Steam      = @{ Label = 'Steam';      Processes = @('steam','steamwebhelper'); CloseAlso = @('vrmonitor','vrserver','vrcompositor','vrdashboard','vrwebhelper')
                    Exe = @('steam.exe'); Places = @('PF|Steam'); Folder = 'Steam'; Where = 'C:\Program Files (x86)\Steam'; MinArg = '-silent'; Start = $Race }
    SteamVR    = @{ Label = 'SteamVR';    Processes = @('vrmonitor'); CloseAlso = @('vrserver','vrcompositor','vrdashboard','vrwebhelper')
                    Url = 'steam://rungameid/250820'; Start = $VrOnly }
    SimHub     = @{ Label = 'SimHub';     Processes = @('SimHubWPF'); Exe = @('SimHubWPF.exe'); Places = @('PF|SimHub'); Folder = 'SimHub'; Where = 'C:\Program Files (x86)\SimHub'; Quit = '-exit'; Start = $Race }
    Chief      = @{ Label = 'CrewChief';  Processes = @('CrewChiefV4'); Exe = @('CrewChiefV4.exe'); Places = @('PF|Britton IT Ltd\CrewChiefV4','PF|CrewChiefV4'); Folder = 'CrewChiefV4'; Where = 'C:\Program Files (x86)\Britton IT Ltd\CrewChiefV4'; Start = $Race }

    # ---- Wheelbases, wheels and pedals ----
    Moza       = @{ Label = 'MOZA Pit House'; Processes = @('MOZA Pit House'); Exe = @('MOZA Pit House.exe'); Places = @('PF|MOZA Pit House'); Links = @('MOZA Pit House*'); Folder = 'MOZA Pit House'; Where = 'C:\Program Files (x86)\MOZA Pit House'; Start = $Hardware }
    Fanatec    = @{ Label = 'Fanatec App';    Processes = @('Fanatec','FanatecApp'); Exe = @('Fanatec.exe','FanatecApp.exe'); Places = @('PF|Fanatec\FanatecUI','PF|Fanatec\Fanatec Wheel\app'); Links = @('Fanatec App'); Folder = 'FanatecUI'; Where = 'C:\Program Files\Fanatec\FanatecUI\UI'; Start = $Hardware }
    FanaLab    = @{ Label = 'FanaLab';        Processes = @('FanaLab'); Exe = @('FanaLab.exe'); Places = @('PF|Fanatec\FanaLab'); Folder = 'FanaLab'; Where = 'C:\Program Files (x86)\Fanatec\FanaLab\Control'; Start = $Hardware }
    Simagic    = @{ Label = 'Simagic SimPro Manager'; Processes = @('simpro','simpro2','simpro3','SimPro Manager*'); Exe = @('simpro3.exe','simpro2.exe','simpro.exe','SimPro*.exe')
                    Places = @('PF|SIMAGIC\Simpro3','PF|SimPro Manager 3','PF|simpro3','PF|simpro2','PF|SimPro Manager','PF|simpro','PF|Simagic'); Links = @('SimPro*'); Where = 'C:\Program Files (x86)\SIMAGIC\Simpro3\bin  (SimPro 2: C:\Program Files\simpro2)'; Start = $Hardware }
    Simucube   = @{ Label = 'Simucube Tuner'; Processes = @('sc-tuner'); Exe = @('sc-tuner.exe'); Places = @('PF|SimucubeTuner'); Links = @('Simucube Tuner*'); Folder = 'SimucubeTuner'; Where = 'C:\Program Files\SimucubeTuner'; Start = $Hardware }
    TrueDrive  = @{ Label = 'Simucube True Drive'; Processes = @('*True Drive*','TrueDrive'); Exe = @('*True Drive*.exe','TrueDrive.exe'); Places = @('PF|Simucube 2 True Drive','PF|Simucube True Drive'); Links = @('*True Drive*'); Start = $Hardware }
    Asetek     = @{ Label = 'Asetek RaceHub'; Processes = @('*RaceHub*'); Exe = @('*RaceHub*.exe'); Places = @('PF|Asetek SimSports','PF|Asetek'); Links = @('*RaceHub*'); Where = 'C:\Program Files\Asetek SimSports  (open the RaceHub folder inside)'; Start = $Hardware }
    Conspit    = @{ Label = 'Conspit Link';   Processes = @('ConspitLink*'); Exe = @('ConspitLink*.exe'); Places = @('PF|Conspit Link 2.0','PF|ConspitLink2.0','PF|ConspitLink','PF|Conspit'); Links = @('Conspit*','CONSPIT*Link*'); Start = $Hardware }
    PXN        = @{ Label = 'PXN SimRacing';  Processes = @('PXN SimRacing','PXNSimRacing'); Exe = @('PXN*.exe'); Places = @('PF|PXN SimRacing','PF|PXN RACING','PF|PXN'); Links = @('PXN*'); Start = $Hardware }
    Cammus     = @{ Label = 'Cammus';         Processes = @('CAMMUS*'); Exe = @('CAMMUS*.exe'); Places = @('PF|CAMMUS'); Links = @('CAMMUS*'); Start = $Hardware }
    VRS        = @{ Label = 'VRS ONE';        Processes = @('VRS ONE','VRSOne','DirectForce*'); Exe = @('VRS ONE.exe','VRSOne.exe','DirectForce*.exe'); Places = @('PF|VRS ONE','PF|VRS'); Links = @('VRS ONE*','VRS DirectForce*','DirectForce*'); Start = $Personal }
    Heusinkveld = @{ Label = 'Heusinkveld SmartControl'; Processes = @('HE SmartControl*','SmartControl'); Exe = @('*SmartControl*.exe'); Places = @('PF|Heusinkveld','PF|HE SmartControl'); Links = @('*SmartControl*','Heusinkveld*'); Must = 'Heusinkveld|\\HE[ _-]'; Portable = $true; Where = 'wherever you saved it (it runs from any folder)'; Start = $Personal }
    CubeSet    = @{ Label = 'Cube Controls CubeSet'; Processes = @('CubeSet*'); Exe = @('CubeSet*.exe'); Places = @('PF|CubeSet','PF|Cube Controls'); Links = @('CubeSet*'); Portable = $true; Where = 'the folder you unzipped it to, often in Documents'; Start = $Personal }
    Ascher     = @{ Label = 'Ascher Racing Control Center'; Processes = @('Ascher*'); Exe = @('Ascher*.exe'); Places = @('PF|Ascher Racing','PF|Ascher'); Links = @('Ascher*'); Start = $Personal }
    VNM        = @{ Label = 'VNM SimCenter';  Processes = @('*SimCenter*'); Exe = @('*SimCenter*.exe','VNM*.exe'); Places = @('DOCS|VNM','PF|VNM'); Links = @('VNM*'); Folder = 'VNM'; Where = 'Documents\VNM'; Start = $Race }

    SimLab     = @{ Label = 'Sim-Lab RaceDirector'; Processes = @('RaceDirector'); Exe = @('RaceDirector.exe'); Places = @('PF|RaceDirector','PF|Sim-Lab\RaceDirector','PF|Sim-Lab'); Links = @('RaceDirector*','Sim-Lab RaceDirector*'); Where = 'AppData\Roaming\RaceDirector, or the folder you installed it to'; Start = $Hardware }
    Simsonn    = @{ Label = 'SIMSONN Manager'; Processes = @('SIMSONN*','SimPedalsConfig*'); Exe = @('SIMSONN*.exe','SimPedalsConfig*.exe'); Places = @('PF|SIMSONN Manager','PF|SIMSONN'); Links = @('SIMSONN*'); Portable = $true; Start = $Personal }

    # ---- Motion and haptics (never opened unless you switch it on) ----
    SimCommander = @{ Label = 'SimXperience SimCommander'; Processes = @('SimCommander*'); Exe = @('SimCommander*.exe'); Places = @('PF|SimXperience'); Links = @('*SimCommander*'); Start = $Personal }
    RacingStudio = @{ Label = 'Sim Racing Studio'; Processes = @('SimRacingStudio*','Sim Racing Studio*'); Exe = @('SimRacingStudio*.exe','Sim Racing Studio*.exe'); Places = @('PF|SimRacingStudio','PF|Sim Racing Studio','PF|SimRacingStudio 2.0'); Links = @('Sim Racing Studio*','SimRacingStudio*'); Start = $Personal }

    NextLevel  = @{ Label = 'Next Level Racing Platform Manager'; Processes = @('PlatformManager','Platform Manager'); Exe = @('PlatformManager.exe','Platform Manager.exe'); Places = @('PF|Next Level Racing','PF|MotionSystems'); Links = @('*Platform Manager*'); Must = 'Next ?Level|Motion ?Systems|\\NLR'; Where = 'C:\Program Files (x86)\Next Level Racing'; Start = $Personal }
    DBox       = @{ Label = 'D-BOX HaptiSync Center'; Processes = @('HaptiSync*'); Exe = @('HaptiSync*.exe'); Places = @('PF|D-BOX'); Links = @('*HaptiSync*'); Where = 'C:\Program Files\D-BOX'; Start = $Personal }
    Qubic      = @{ Label = 'Qubic Manager';  Processes = @('QubicManager','Qubic Manager'); Exe = @('QubicManager.exe','Qubic Manager.exe'); Places = @('PF|QubicManager','PF|Qubic System'); Links = @('*QubicManager*','*Qubic Manager*'); Where = 'C:\Program Files\QubicManager'; Start = $Personal }
    ButtKicker = @{ Label = 'ButtKicker HaptiConnect'; Processes = @('bk-connect'); Exe = @('bk-connect.exe'); Places = @('PF|ButtKicker'); Links = @('*HaptiConnect*'); Where = 'C:\Program Files\ButtKicker'; Start = $Personal }

    # ---- Overlays and race tools ----
    RaceLab    = @{ Label = 'RaceLab';        Processes = @('Racelab*'); Exe = @('RacelabApps.exe','Racelab*.exe'); Places = @('LOCAL|racelabapps'); Folder = 'racelabapps'; Where = 'AppData\Local\racelabapps'; Start = $Race }
    iOverlay   = @{ Label = 'iOverlay';       Processes = @('iOverlay'); Exe = @('iOverlay.exe'); Places = @('PF|iOverlay'); Links = @('iOverlay*'); Folder = 'iOverlay'; Where = 'C:\Program Files\iOverlay'; Start = $Race }
    Kapps      = @{ Label = 'Kapps';          Processes = @('Kapps'); Exe = @('Kapps.exe'); Places = @('PF|Kapps'); Links = @('Kapps*'); Folder = 'kapps'; Where = 'AppData\Local\kapps'; Start = $Race }
    JRT        = @{ Label = 'Joel Real Timing'; Processes = @('timing'); Exe = @('timing.exe'); Places = @('PF|Joel Real Timing','PF|JRT'); Links = @('JRT server*'); Must = 'Joel|JRT'; Start = $Race }
    TinyPedal  = @{ Label = 'TinyPedal';      Processes = @('tinypedal'); Exe = @('tinypedal.exe'); Places = @('PF|TinyPedal'); Links = @('TinyPedal*'); Portable = $true; Start = $Race }
    GOFast     = @{ Label = 'GOFast';         Processes = @('GOFast*'); Exe = @('GOFast.App.exe'); Places = @('LOCAL|GOFast'); Folder = 'GOFast'; Where = 'AppData\Local\GOFast\current'; Start = $Race }
    Garage61   = @{ Label = 'Garage 61';      Processes = @('garage61*'); Exe = @('garage61*.exe'); Places = @('PF|Garage61','PF|garage61-agent'); Links = @('Garage 61*','Garage61*'); Start = $Race }
    Paints     = @{ Label = 'Trading Paints'; Processes = @('Trading Paints'); Exe = @('Trading Paints.exe'); Places = @('PF|Rhinode LLC\Trading Paints'); Folder = 'Trading Paints'; Where = 'C:\Program Files (x86)\Rhinode LLC\Trading Paints'; Start = $Race }

    # ---- Sound, voice and controls ----
    GHub       = @{ Label = 'Logitech G HUB'; Processes = @('lghub','lghub_agent'); CloseAlso = @('lghub_system_tray'); Exe = @('lghub.exe'); Places = @('PF|LGHUB'); Folder = 'LGHUB'; Where = 'C:\Program Files\LGHUB'; Start = $Peripheral }
    SteelSeries = @{ Label = 'SteelSeries GG'; Processes = @('SteelSeriesGG','SteelSeriesGGClient'); Exe = @('SteelSeriesGG.exe'); Places = @('PF|SteelSeries\GG'); Links = @('SteelSeries GG*'); Start = $Peripheral }
    Razer      = @{ Label = 'Razer Synapse';  Processes = @('RazerAppEngine','Razer Synapse*'); Exe = @('RazerAppEngine.exe','Razer Synapse 3.exe'); Places = @('PF|Razer\RazerAppEngine','PF|Razer\Synapse3'); Links = @('Razer Synapse*'); Where = 'C:\Program Files\Razer'; Start = $Peripheral }
    iCUE       = @{ Label = 'Corsair iCUE';   Processes = @('iCUE'); Exe = @('iCUE.exe'); Places = @('PF|Corsair\Corsair iCUE5 Software','PF|Corsair\CORSAIR iCUE 4 Software','PF|Corsair\CORSAIR iCUE Software'); Links = @('*iCUE*'); Where = 'C:\Program Files\Corsair\Corsair iCUE5 Software'; Start = $Peripheral }
    AudezeHQ   = @{ Label = 'Audeze HQ';      Processes = @('Audeze*'); Exe = @('Audeze*.exe'); Places = @('PF|Audeze','PF|Audeze HQ'); Links = @('Audeze*'); Start = $Peripheral }
    Voicemeeter = @{ Label = 'Voicemeeter';   Processes = @('voicemeeter*'); Exe = @('voicemeeter8x64.exe','voicemeeter8.exe','voicemeeterpro_x64.exe','voicemeeterpro.exe','voicemeeter_x64.exe','voicemeeter.exe'); Places = @('PF|VB\Voicemeeter'); Start = $Peripheral }
    WaveLink   = @{ Label = 'Elgato Wave Link'; Processes = @('WaveLink'); Exe = @('WaveLink.exe'); Places = @('PF|Elgato\WaveLink'); Links = @('Wave Link*','Elgato Wave Link*'); Start = $Peripheral }
    StreamDeck = @{ Label = 'Stream Deck';    Processes = @('StreamDeck'); Exe = @('StreamDeck.exe'); Places = @('PF|Elgato\StreamDeck'); Links = @('Stream Deck','Elgato Stream Deck*'); Start = $Peripheral }
    VoiceAttack = @{ Label = 'VoiceAttack';   Processes = @('VoiceAttack'); Exe = @('VoiceAttack.exe'); Places = @('PF|VoiceAttack','PF|Steam\steamapps\common\VoiceAttack','PF|Steam\steamapps\common\VoiceAttack 2','PF|SteamLibrary\steamapps\common\VoiceAttack','PF|SteamLibrary\steamapps\common\VoiceAttack 2'); Links = @('VoiceAttack*'); Start = $Race }
    Broadcast  = @{ Label = 'NVIDIA Broadcast'; Processes = @('NVIDIA Broadcast*'); Exe = @('NVIDIA Broadcast.exe'); Places = @('PF|NVIDIA Corporation\NVIDIA Broadcast'); Links = @('NVIDIA Broadcast*'); Start = $Peripheral }
    TeamSpeak  = @{ Label = 'TeamSpeak';      Processes = @('TeamSpeak','ts3client_win64'); Exe = @('TeamSpeak.exe','ts3client_win64.exe'); Places = @('PF|TeamSpeak','PF|TeamSpeak 3 Client'); Links = @('TeamSpeak*'); Start = $Personal }

    # ---- PC monitoring (listed, but left alone until you switch it on) ----
    Afterburner = @{ Label = 'MSI Afterburner'; Processes = @('MSIAfterburner'); Exe = @('MSIAfterburner.exe'); Places = @('PF|MSI Afterburner'); Start = $Monitoring }
    RTSS       = @{ Label = 'RivaTuner Statistics Server'; Processes = @('RTSS'); Exe = @('RTSS.exe'); Places = @('PF|RivaTuner Statistics Server'); Start = $Monitoring }
    HWiNFO     = @{ Label = 'HWiNFO';         Processes = @('HWiNFO64','HWiNFO32'); Exe = @('HWiNFO64.exe','HWiNFO32.exe'); Places = @('PF|HWiNFO64','PF|HWiNFO32'); Links = @('HWiNFO*'); Start = $Monitoring }
    CapFrameX  = @{ Label = 'CapFrameX';      Processes = @('CapFrameX'); Exe = @('CapFrameX.exe'); Places = @('PF|CapFrameX'); Links = @('CapFrameX*'); Start = $Monitoring }
    FanControl = @{ Label = 'Fan Control';    Processes = @('FanControl'); Exe = @('FanControl.exe'); Places = @('PF|FanControl'); Links = @('Fan Control*','FanControl*'); Portable = $true; Start = $Monitoring }
    AIDA64     = @{ Label = 'AIDA64';         Processes = @('aida64'); Exe = @('aida64.exe'); Places = @('PF|FinalWire\AIDA64 Extreme'); Links = @('AIDA64*'); Start = $Monitoring }
    HWMonitor  = @{ Label = 'HWMonitor';      Processes = @('HWMonitor*'); Exe = @('HWMonitor*.exe'); Places = @('PF|CPUID\HWMonitor'); Links = @('*HWMonitor','CPUID HWMonitor*'); Start = $Monitoring }
    LibreHM    = @{ Label = 'Libre Hardware Monitor'; Processes = @('LibreHardwareMonitor'); Exe = @('LibreHardwareMonitor.exe'); Places = @('PF|LibreHardwareMonitor'); Links = @('Libre*Hardware*Monitor*'); Portable = $true; Start = $Monitoring }
    NZXT       = @{ Label = 'NZXT CAM';       Processes = @('NZXT CAM'); Exe = @('NZXT CAM.exe'); Places = @('PF|NZXT CAM'); Links = @('NZXT CAM*'); Start = $Monitoring }

    # ---- VR ----
    VirtualDesktop = @{ Label = 'Virtual Desktop Streamer'; Processes = @('VirtualDesktop.Streamer'); Exe = @('VirtualDesktop.Streamer.exe'); Places = @('PF|Virtual Desktop Streamer'); Folder = 'Virtual Desktop Streamer'; Start = $VrOnly }
    MetaLink   = @{ Label = 'Meta Quest Link'; Processes = @('OculusClient'); Exe = @('OculusClient.exe'); Places = @('PF|Oculus\Support\oculus-client','PF|Meta Horizon\Support\oculus-client'); Folder = 'oculus-client'; Start = $VrOnly }
    Pimax      = @{ Label = 'Pimax Play';     Processes = @('PimaxClient'); Exe = @('PimaxClient.exe'); Places = @('PF|Pimax'); Links = @('Pimax Play*','PimaxPlay*'); Start = $VrOnly }
    Pico       = @{ Label = 'PICO Connect';   Processes = @('PICO Connect'); Exe = @('PICO Connect.exe'); Places = @('PF|PICO Connect'); Links = @('PICO Connect*'); Start = $VrOnly }
    Varjo      = @{ Label = 'Varjo Base';     Processes = @('VarjoBase'); Exe = @('VarjoBase.exe'); Places = @('PF|Varjo'); Links = @('Varjo Base*'); Start = $VrOnly }
    Kneeboard  = @{ Label = 'OpenKneeboard';  Processes = @('OpenKneeboardApp'); Exe = @('OpenKneeboardApp.exe'); Places = @('PF|OpenKneeboard'); Links = @('OpenKneeboard*'); Start = $VrOnly }

    # ---- Everyday ----
    Discord    = @{ Label = 'Discord';        Processes = @('Discord'); Exe = @('Discord.exe'); Places = @('LOCAL|Discord'); Start = $Personal }
    Chrome     = @{ Label = 'Chrome';         Processes = @('chrome'); Exe = @('chrome.exe'); Places = @('PF|Google\Chrome\Application','LOCAL|Google\Chrome\Application'); Graceful = $true; Start = $Personal }
    iRacingUI  = @{ Label = 'iRacing UI';     Processes = @('iRacingUI'); Exe = @('iRacingUI.exe'); Places = @('PF|iRacing\ui'); Start = $Personal }
    Content    = @{ Label = 'Content Manager'; Processes = @('Content Manager'); Exe = @('Content Manager.exe'); Places = @(); Links = @('Content Manager*'); Where = 'wherever you unzipped it (the folder with Content Manager.exe)'; Start = $Personal }
    OBS        = @{ Label = 'OBS Studio';     Processes = @('obs64'); Exe = @('obs64.exe'); Places = @('PF|obs-studio\bin\64bit'); Graceful = $true; Start = $Personal }
    Spotify    = @{ Label = 'Spotify';        Processes = @('Spotify'); CloseAlso = @('Spotify*'); Exe = @('Spotify.exe'); Places = @('ROAMING|Spotify'); Store = 'SpotifyAB.SpotifyMusic_*!*'; Where = 'AppData\Roaming\Spotify (Store version: use Find installed apps)'; Start = $Personal }

    # Browsers below are only listed if you add them.
    Edge       = @{ Label = 'Microsoft Edge'; Processes = @('msedge'); Graceful = $true; Manual = $true; Start = $Personal }
    Firefox    = @{ Label = 'Firefox';        Processes = @('firefox'); Graceful = $true; Manual = $true; Start = $Personal }
    Brave      = @{ Label = 'Brave';          Processes = @('brave'); Graceful = $true; Manual = $true; Start = $Personal }
}

# Installers, updaters and background helpers are never picked as "the app".
$HelperNames  = 'unins|update|setup|install|crash|helper|elevate|redist|firmware|flash|dfu'
# File names too common to be matched by a shortcut's title alone.
$GenericNames = '^(client|launcher|app|main|start|run|java|javaw|python|pythonw|node|electron)\.exe$'

# Race Mode does nothing while one of these games is running.
$GameProcesses = @('iRacingSim64DX11','Le Mans Ultimate','acs','acs_x86','AC2-Win64-Shipping','AssettoCorsaEVO','acr','rFactor2','AMS2','AMS2AVX','RRRE','RRRE64',
    'AMS','rFactor','pCARS2','pCARS2AVX','dirtrally2','RichardBurnsRally_SSE','F1_23','F1_24','F1_25','BeamNG.drive.x64')

# Never added to the list: closing these could upset Windows or Race Mode itself.
$BlockedNames = @('explorer','cmd','powershell','powershell_ise','pwsh','conhost','svchost','wscript','cscript','rundll32','msiexec','taskmgr','dwm','csrss','winlogon','lsass','services')

# ===================== SIMS AND PROFILES =====================

# The sim picked for a mode, and what each helper app calls it.
# Chief = CrewChief's -game value ('' = CrewChief has no confirmed one). Hub = SimHub's -switchgame code.
# Check = only sent once SimHub has a data folder of that name, so a wrong code is never sent.
$Sims = [ordered]@{
    iRacing  = @{ Name = 'iRacing';                    Chief = 'IRACING';       Hub = 'IRacing' }
    LMU      = @{ Name = 'Le Mans Ultimate';           Chief = 'LMU';           Hub = 'LMU' }
    AC       = @{ Name = 'Assetto Corsa';              Chief = 'ASSETTO_64BIT'; Hub = 'AssettoCorsa' }
    ACC      = @{ Name = 'Assetto Corsa Competizione'; Chief = 'ACC';           Hub = 'AssettoCorsaCompetizione' }
    ACEVO    = @{ Name = 'Assetto Corsa EVO';          Chief = 'ASSETTO_EVO';   Hub = 'AssettoCorsaEVO' }
    ACRally  = @{ Name = 'Assetto Corsa Rally';        Chief = '';              Hub = 'AssettoCorsaRally'; Check = $true }
    AMS2     = @{ Name = 'Automobilista 2';            Chief = 'AMS2';          Hub = 'Automobilista2' }
    RF2      = @{ Name = 'rFactor 2';                  Chief = 'RF2';           Hub = 'RFactor2' }
    RaceRoom = @{ Name = 'RaceRoom';                   Chief = 'RACE_ROOM';     Hub = 'RRRE' }
    PMR      = @{ Name = 'Project Motor Racing';       Chief = 'PMR';           Hub = @('ProjectMotorRacing','PMR'); Check = $true }
    F125     = @{ Name = 'F1 25';                      Chief = '';              Hub = 'F12025'; Check = $true }
    F124     = @{ Name = 'F1 24';                      Chief = '';              Hub = 'F12024' }
    F123     = @{ Name = 'F1 23';                      Chief = 'F1_2023';       Hub = 'F12023'; Check = $true }
    DR2      = @{ Name = 'DiRT Rally 2.0';             Chief = 'DIRT_2';        Hub = 'CodemastersDirtRally2' }
    RBR      = @{ Name = 'Richard Burns Rally';        Chief = 'RBR';           Hub = 'RBR'; Check = $true }
    BeamNG   = @{ Name = 'BeamNG.drive';               Chief = '';              Hub = 'BeamNgDrive'; Check = $true }
    PCARS2   = @{ Name = 'Project CARS 2';             Chief = 'PCARS2';        Hub = 'PCars2'; Check = $true }
    AMS1     = @{ Name = 'Automobilista';              Chief = 'AMS';           Hub = 'Automobilista'; Check = $true }
    RF1      = @{ Name = 'rFactor';                    Chief = 'RF1';           Hub = @('RFactor1','RFactor'); Check = $true }
}

# Profile choices, kept per mode. App = the app that is told. Arg = how it is told.
# Live = the app also accepts it while it is already running.
$ProfileFields = [ordered]@{
    ChiefProfile = @{ App = 'Chief';       Label = 'Profile name';          Arg = '-profile "{0}"' }
    VoiceProfile = @{ App = 'VoiceAttack'; Label = 'Profile name';          Arg = '-profile "{0}"' }
    ObsProfile   = @{ App = 'OBS';         Label = 'Profile name';          Arg = '--profile "{0}"' }
    ObsScenes    = @{ App = 'OBS';         Label = 'Scene collection name'; Arg = '--collection "{0}"' }
    FanConfig    = @{ App = 'FanControl';  Label = 'Config file, like VR.json'; Arg = '-c "{0}"'; Live = $true; Extension = '.json' }
    GpuProfile   = @{ App = 'Afterburner'; Label = 'Profile slot';          Arg = '-Profile{0}'; Choices = @('1','2','3','4','5') }
}

$ModeNames    = @('VR','Monitor')
# Settings are kept in a "Settings" folder next to the app, so everything stays together.
# If Windows will not let Race Mode write there, Documents is used, and AppData only as a
# last resort (see Initialize-SettingsFolder).
$DocumentsDir = [Environment]::GetFolderPath('MyDocuments')
if (-not $DocumentsDir) { $DocumentsDir = [System.IO.Path]::Combine($env:USERPROFILE, 'Documents') }
$SettingsDir    = [System.IO.Path]::Combine($PSScriptRoot, 'Settings')
$SettingsFile   = [System.IO.Path]::Combine($SettingsDir, 'settings.json')
$StateFile      = [System.IO.Path]::Combine($SettingsDir, 'lastmode.txt')
# The fallbacks, in order. Earlier builds also saved here.
$OtherSettingsDirs = @(
    [System.IO.Path]::Combine($DocumentsDir, 'Race Mode Settings'),
    [System.IO.Path]::Combine($env:APPDATA, 'RaceMode')
)

$Apps = @{}                 # the apps in use, filled by Import-Settings
$Screens = @{}              # per mode: Screen "w,h,hz", Scale, Sim ('' = leave alone), Profiles
$script:AppOrder = @()
$script:Configured = $false
$script:Closing = @()
$script:AdminBlocked = @()  # apps that could not be closed because they run as administrator
$script:CheckUpdates = $true
$script:Update = $null      # the newer release, once one has been found
$script:UpdateTask = $null
$script:MinWatch = @{}      # apps just started that still need minimizing
$script:Problems = 0

# ===================== BASICS =====================

# Lets the window redraw and respond while a job is running.
function Update-Ui {
    if ($script:Window) {
        [void]$script:Window.Dispatcher.Invoke([Action] { }, [System.Windows.Threading.DispatcherPriority]::Background)
    }
}

function Write-Log([string]$Text) {
    if ($script:Ui) {
        $script:Ui.LogBox.AppendText($Text + [Environment]::NewLine)
        $script:Ui.LogBox.ScrollToEnd()
        Update-Ui
    }
}

function Write-Problem([string]$Text) {
    $script:Problems++
    Write-Log $Text
}

function Wait-Seconds([int]$Seconds) {
    for ($i = 0; $i -lt ($Seconds * 20); $i++) {
        Start-Sleep -Milliseconds 50
        Update-Ui
        if ($script:Window -and ($i % 8) -eq 7) { Update-Background ($i % 40 -eq 39) }
    }
}

# What the window's timers do, for use while a job is waiting.
function Update-Background([bool]$Dots) {
    try {
        if ($script:MinWatch.Count) { Update-MinimizeWatch }
        if ($script:UpdateTask) { Complete-UpdateCheck }
        if ($Dots) { Update-WindowFit }        # a mode switch may just have changed the screen
        if ($Dots -and $script:Ui.StatusList.Children.Count) { Update-Status }
    } catch { }
}

function Get-ExeName([string]$Path) { return [System.IO.Path]::GetFileNameWithoutExtension($Path) }

# A plain loop, because searching a PC calls this thousands of times.
function Test-NameMatch([string]$Name, $Patterns) {
    foreach ($pattern in $Patterns) { if ($pattern -and $Name -like $pattern) { return $true } }
    return $false
}

# ===================== FINDING APPS =====================

# What Windows knows about this PC. Read once per search, then reused.
$script:OtherRoots = $null
$script:InstallRecords = $null
$script:ShortcutList = $null
$script:PortableRoots = $null
$script:StartAppIds = $null

# Forget what was read, so the next search sees newly installed apps.
function Reset-Search {
    $script:OtherRoots = $null
    $script:InstallRecords = $null
    $script:ShortcutList = $null
    $script:PortableRoots = $null
    $script:StartAppIds = $null
}

# Microsoft Store apps are opened through the Start menu's ID for them, not through their file.
# That ID stays the same when the app updates.
function Test-StorePath([string]$Path) { return $Path -like 'shell:AppsFolder\*' }

function Get-StartAppIds {
    if ($null -eq $script:StartAppIds) {
        $script:StartAppIds = @()
        try { $script:StartAppIds = @(Get-StartApps | ForEach-Object { $_.AppID }) }
        catch { Write-Log "Could not list Microsoft Store apps: $($_.Exception.Message)" }
    }
    return $script:StartAppIds
}

function Find-StoreApp([string]$Key) {
    $pattern = $Catalog[$Key].Store
    if (-not $pattern) { return $null }
    $id = @(Get-StartAppIds) | Where-Object { $_ -like $pattern } | Select-Object -First 1
    if ($id) { return "shell:AppsFolder\$id" }
    return $null
}

function Get-FixedDrives {
    foreach ($drive in [System.IO.DriveInfo]::GetDrives()) {
        if ($drive.DriveType -eq 'Fixed' -and $drive.IsReady) { $drive.RootDirectory.FullName }
    }
}

function Get-Roots([string]$Token) {
    if ($Token -eq 'LOCAL') { return @($env:LOCALAPPDATA) }
    if ($Token -eq 'ROAMING') { return @($env:APPDATA) }
    if ($Token -eq 'DOCS') { return @([Environment]::GetFolderPath('MyDocuments')) }
    $roots = @()
    foreach ($top in @(Get-FixedDrives)) {
        $roots += (Join-Path $top 'Program Files (x86)'), (Join-Path $top 'Program Files'), $top
    }
    # Installers that need no administrator rights use these.
    if ($env:LOCALAPPDATA) { $roots += (Join-Path $env:LOCALAPPDATA 'Programs'), $env:LOCALAPPDATA }
    $roots += $env:APPDATA, [Environment]::GetFolderPath('MyDocuments')
    return $roots
}

# Where people tend to unzip apps.
function Get-PortableRoots {
    if ($null -eq $script:PortableRoots) {
        $found = @([Environment]::GetFolderPath('MyDocuments'), [Environment]::GetFolderPath('Desktop'))
        if ($env:USERPROFILE) { $found += Join-Path $env:USERPROFILE 'Downloads' }
        $found += @(Get-FixedDrives)
        $script:PortableRoots = @($found | Where-Object { $_ })
    }
    return $script:PortableRoots
}

# Folders people make for their apps, such as D:\Games or E:\SimRacing\Tools.
function Get-OtherRoots {
    if ($null -eq $script:OtherRoots) {
        $found = @()
        $system = '^(Windows|Users|Program Files|ProgramData|Recovery|PerfLogs|System Volume|\$)'
        foreach ($top in @(Get-FixedDrives)) {
            foreach ($folder in @(Get-ChildItem -LiteralPath $top -Directory -ErrorAction SilentlyContinue)) {
                if ($folder.Name -match $system) { continue }
                $found += $folder.FullName
                if ($folder.Name -match 'game|sim|rac|app|program|tool|software') {
                    $found += @(Get-ChildItem -LiteralPath $folder.FullName -Directory -ErrorAction SilentlyContinue | ForEach-Object { $_.FullName })
                }
            }
        }
        $script:OtherRoots = @($found)
    }
    return $script:OtherRoots
}

# Windows' own list of installed programs, which records where each one was put.
function Get-InstallRecords {
    if ($null -eq $script:InstallRecords) {
        $found = @()
        foreach ($base in 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall',
                          'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall',
                          'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall') {
            foreach ($item in @(Get-ChildItem -LiteralPath $base -ErrorAction SilentlyContinue)) {
                try {
                    $name = "$($item.GetValue('DisplayName'))"
                    if (-not $name) { continue }
                    $found += New-Object PSObject -Property @{
                        Name   = $name
                        Folder = "$($item.GetValue('InstallLocation'))".Trim().Trim('"')
                        Icon   = ("$($item.GetValue('DisplayIcon'))" -replace ',\s*-?\d+\s*$', '').Trim().Trim('"')
                    }
                } catch { }
            }
        }
        $script:InstallRecords = @($found)
    }
    return $script:InstallRecords
}

# Start menu and desktop shortcuts point at apps wherever they were installed.
function Get-ShortcutList {
    if ($null -eq $script:ShortcutList) {
        $found = @()
        try {
            $shell = New-Object -ComObject WScript.Shell
            foreach ($place in 'CommonPrograms', 'Programs', 'CommonDesktopDirectory', 'DesktopDirectory') {
                $folder = [Environment]::GetFolderPath($place)
                if (-not $folder) { continue }
                foreach ($file in @(Get-ChildItem -LiteralPath $folder -Recurse -File -Filter '*.lnk' -ErrorAction SilentlyContinue)) {
                    try {
                        $target = $shell.CreateShortcut($file.FullName).TargetPath
                        if ($target -like '*.exe') { $found += New-Object PSObject -Property @{ Name = $file.BaseName; Target = $target } }
                    } catch { }
                }
            }
        } catch { }
        $script:ShortcutList = @($found)
    }
    return $script:ShortcutList
}

# Looks in the top of the folder first (fast), then deeper. Newest match wins.
function Find-ExeIn([string]$Folder, $Patterns) {
    foreach ($pattern in $Patterns) {
        foreach ($depth in @(0, 3)) {
            $hit = Get-ChildItem -LiteralPath $Folder -Recurse -Depth $depth -File -Filter '*.exe' -ErrorAction SilentlyContinue |
                Where-Object { $_.Name -like $pattern -and $_.Name -notmatch $HelperNames } |
                Sort-Object @{ Expression = { $_.FullName.Split('\').Count } }, @{ Expression = 'LastWriteTime'; Descending = $true } |
                Select-Object -First 1
            if ($hit) { return $hit.FullName }
        }
    }
    return $null
}

# Is this file really usable as the known app?
function Test-Candidate([string]$Key, [string]$Path) {
    if (-not $Path -or $Path -like '*\WindowsApps\*') { return $false }   # Store copies cannot be started from their file
    try {
        if ([System.IO.Path]::GetFileName($Path) -match $HelperNames) { return $false }
        if (Get-PickProblem $Path) { return $false }
        $must = $Catalog[$Key].Must
        if ($must -and $Path -notmatch $must) { return $false }
        return [bool](Test-Path -LiteralPath $Path -PathType Leaf)
    } catch { return $false }
}

function Find-InRoots([string]$Key, [switch]$OtherFolders) {
    $known = $Catalog[$Key]
    foreach ($place in $known.Places) {
        $token, $sub = $place.Split('|')
        if ($OtherFolders) {
            if ($token -ne 'PF') { continue }
            $roots = @(Get-OtherRoots)
        } else { $roots = @(Get-Roots $token) }
        foreach ($root in $roots) {
            if (-not $root) { continue }
            try {
                $folder = [System.IO.Path]::Combine($root, $sub)
                if (-not [System.IO.Directory]::Exists($folder)) { continue }
                $hit = Find-ExeIn $folder $known.Exe
            } catch { continue }
            if ($hit -and (Test-Candidate $Key $hit)) { return $hit }
        }
    }
    return $null
}

function Find-Registered([string]$Key) {
    $known = $Catalog[$Key]
    $records = @(Get-InstallRecords)
    foreach ($record in $records) {
        if ($record.Icon -like '*.exe' -and (Test-NameMatch ($record.Icon.Split('\')[-1]) $known.Exe) -and (Test-Candidate $Key $record.Icon)) { return $record.Icon }
    }
    $titles = @($known.Links) + "$($known.Label)*"
    foreach ($record in $records) {
        if (-not (Test-NameMatch $record.Name $titles)) { continue }
        # A whole drive is never searched.
        if ($record.Folder.TrimEnd('\').Length -gt 3) {
            try { $hit = Find-ExeIn $record.Folder $known.Exe } catch { $hit = $null }
            if ($hit -and (Test-Candidate $Key $hit)) { return $hit }
        }
        if ($known.Links -and (Test-NameMatch $record.Name $known.Links) -and $record.Icon -like '*.exe' -and
            $record.Icon.Split('\')[-1] -notmatch $GenericNames -and (Test-Candidate $Key $record.Icon)) { return $record.Icon }
    }
    return $null
}

function Find-Shortcut([string]$Key) {
    $known = $Catalog[$Key]
    $links = @(Get-ShortcutList)
    foreach ($link in $links) {
        if ((Test-NameMatch ($link.Target.Split('\')[-1]) $known.Exe) -and (Test-Candidate $Key $link.Target)) { return $link.Target }
    }
    if (-not $known.Links) { return $null }
    foreach ($link in $links) {
        if ($link.Name -match 'uninstall|update|manual|help|read ?me|firmware') { continue }
        if ((Test-NameMatch $link.Name $known.Links) -and $link.Target.Split('\')[-1] -notmatch $GenericNames -and
            (Test-Candidate $Key $link.Target)) { return $link.Target }
    }
    return $null
}

# Unzipped apps: only folders named after the app are looked in, never loose downloads.
function Find-Portable([string]$Key) {
    $known = $Catalog[$Key]
    if (-not $known.Portable) { return $null }
    $titles = @($known.Links) + "$($known.Label)*"
    foreach ($root in @(Get-PortableRoots)) {
        $folders = @(Get-ChildItem -LiteralPath $root -Directory -ErrorAction SilentlyContinue |
            Where-Object { Test-NameMatch $_.Name $titles } | Sort-Object LastWriteTime -Descending)
        foreach ($folder in $folders) {
            try { $hit = Find-ExeIn $folder.FullName $known.Exe } catch { continue }
            if ($hit -and (Test-Candidate $Key $hit)) { return $hit }
        }
    }
    return $null
}

# Where a known app is installed, on any drive, or $null. Most reliable clues go first.
function Find-Installed([string]$Key) {
    $known = $Catalog[$Key]
    if (-not $known.Exe) { return $null }
    # A copy that is running tells us exactly where it is.
    foreach ($proc in @(Get-Process -Name $known.Processes -ErrorAction SilentlyContinue)) {
        $file = $null
        try { $file = $proc.Path } catch { }
        if ($file -and (Test-NameMatch ($file.Split('\')[-1]) $known.Exe) -and (Test-Candidate $Key $file)) { return $file }
    }
    if ($Key -eq 'Steam') {
        $reg = (Get-ItemProperty -Path 'HKCU:\Software\Valve\Steam' -ErrorAction SilentlyContinue).SteamExe
        if ($reg) {
            $reg = $reg.Replace('/', '\')
            if (Test-Path -LiteralPath $reg) { return $reg }
        }
    }
    $hit = Find-InRoots $Key
    if (-not $hit) { $hit = Find-Registered $Key }
    if (-not $hit) { $hit = Find-Shortcut $Key }
    if (-not $hit) { $hit = Find-StoreApp $Key }
    if (-not $hit) { $hit = Find-InRoots $Key -OtherFolders }
    if (-not $hit) { $hit = Find-Portable $Key }
    return $hit
}

# Where to tell someone to look for an app by hand.
function Get-UsualPlace([string]$Key) {
    $known = $Catalog[$Key]
    if ($known.Where) { return $known.Where }
    $names = @{ PF = 'Program Files'; LOCAL = 'AppData\Local'; ROAMING = 'AppData\Roaming'; DOCS = 'Documents' }
    $list = @()
    foreach ($place in @($known.Places | Where-Object { $_ }) | Select-Object -First 2) {
        $token, $sub = $place.Split('|')
        $list += "$($names[$token])\$sub"
    }
    if ($known.Portable) { $list += 'the folder you unzipped it to' }
    if (-not $list.Count) { return 'the folder you installed it to' }
    return ($list -join '  or  ')
}

# The best folder to open a file picker in: the app's usual one if it exists.
function Get-BrowseFolder([string]$Key) {
    foreach ($place in $Catalog[$Key].Places) {
        $token, $sub = $place.Split('|')
        foreach ($root in @(Get-Roots $token)) {
            if (-not $root) { continue }
            $folder = [System.IO.Path]::Combine($root, $sub)
            if ([System.IO.Directory]::Exists($folder)) { return $folder }
        }
    }
    return "$env:ProgramFiles"
}

function Test-SteamVr {
    $steam = Find-Installed 'Steam'
    if (-not $steam) { return $false }
    $home1 = [System.IO.Path]::GetDirectoryName($steam)
    $libraries = @($home1)
    $list = Join-Path $home1 'steamapps\libraryfolders.vdf'
    if (Test-Path -LiteralPath $list) {
        foreach ($line in (Get-Content -LiteralPath $list)) {
            if ($line -match '"path"\s+"([^"]+)"') { $libraries += $Matches[1].Replace('\\', '\') }
        }
    }
    foreach ($library in $libraries) {
        try { if (Test-Path -LiteralPath (Join-Path $library 'steamapps\appmanifest_250820.acf')) { return $true } } catch { }
    }
    return $false
}

# The app's own folder: the part of the path ending in the expected folder name.
function Get-OwnFolder([string]$Leaf, [string]$Path) {
    if (-not $Leaf -or -not $Path) { return $null }
    $folder = [System.IO.Path]::GetDirectoryName($Path)
    while ($folder) {
        if ([System.IO.Path]::GetFileName($folder) -eq $Leaf) { return $folder }
        $folder = [System.IO.Path]::GetDirectoryName($folder)
    }
    return $null
}

function New-AppEntry([string]$Key, [string]$Path) {
    $known = $Catalog[$Key]
    $names = @($known.Processes)
    if ($Path -and -not (Test-StorePath $Path) -and -not (Test-NameMatch (Get-ExeName $Path) $names)) { $names += [WildcardPattern]::Escape((Get-ExeName $Path)) }
    return @{
        Label = $known.Label; Processes = $names; CloseAlso = $known.CloseAlso; Url = $known.Url; Path = $Path
        Folder = (Get-OwnFolder $known.Folder $Path); Graceful = [bool]$known.Graceful; Quit = $known.Quit; Custom = $false
        Minimized = $false; MinArg = $known.MinArg
        OnVR = $known.Start[0]; OnMonitor = $known.Start[1]; CloseSwitch = $known.Start[2]; CloseAll = $known.Start[3]
    }
}

function New-CustomEntry([string]$Label, [string]$Path) {
    return @{
        Label = $Label; Processes = @([WildcardPattern]::Escape((Get-ExeName $Path))); CloseAlso = $null; Url = $null; Path = $Path
        Folder = $null; Graceful = $false; Custom = $true
        Minimized = $false; MinArg = $null
        OnVR = $true; OnMonitor = $true; CloseSwitch = $true; CloseAll = $true
    }
}

# A known app that is installed on this PC, ready to list, or $null.
function Find-KnownApp([string]$Key) {
    $known = $Catalog[$Key]
    if ($known.Manual) { return $null }
    if ($known.Url) {
        if (Test-SteamVr) { return (New-AppEntry $Key '') }
        return $null
    }
    $path = Find-Installed $Key
    if ($path) { return (New-AppEntry $Key $path) }
    return $null
}

# Why a picked program cannot be used, or $null if it can.
function Get-PickProblem([string]$Path) {
    if ([System.IO.Path]::GetExtension($Path) -ne '.exe') { return 'Pick a program (.exe) or a desktop shortcut to one.' }
    if ($Path -like '*\WindowsApps\*' -and $Path -notlike '*\Microsoft\WindowsApps\*') { return 'That is a Microsoft Store app, so it cannot be added from its file. For Spotify, press Find installed apps.' }
    $name = Get-ExeName $Path
    if ($name -match '^(unins\d*|uninst.*)$') { return 'That removes the app. Pick the app''s own .exe instead.' }
    if ($name -eq 'Update') { return 'That is an updater, not the app. Pick the app''s own .exe, often inside a folder whose name starts with "app-".' }
    if ($GameProcesses -contains $name) { return 'Race Mode does not open or close games.' }
    if ($BlockedNames -contains $name -or $Path.StartsWith("$env:SystemRoot\", [StringComparison]::OrdinalIgnoreCase)) {
        return 'That is part of Windows, so Race Mode will not close it. Pick a different app.'
    }
    return $null
}

# Some apps move to a new "app-<version>" folder when they update.
function Resolve-AppPath([string]$Path) {
    if (-not $Path) { return $null }
    if (Test-StorePath $Path) {
        $ids = @(Get-StartAppIds)
        if ($ids.Count -and $ids -notcontains $Path.Substring($Path.IndexOf('\') + 1)) { return $null }
        return $Path
    }
    $folder = [System.IO.Path]::GetDirectoryName($Path)
    if ([System.IO.Path]::GetFileName($folder) -like 'app-*') {
        $file = [System.IO.Path]::GetFileName($Path)
        $newest = Get-ChildItem -LiteralPath ([System.IO.Path]::GetDirectoryName($folder)) -Directory -Filter 'app-*' -ErrorAction SilentlyContinue |
            Sort-Object LastWriteTime -Descending |
            ForEach-Object { Join-Path $_.FullName $file } |
            Where-Object { Test-Path -LiteralPath $_ } |
            Select-Object -First 1
        if ($newest) { return $newest }
    }
    if (Test-Path -LiteralPath $Path) { return $Path }
    return $null
}

function Find-AppTarget($App) {
    if ($App.Url) { return $App.Url }
    return (Resolve-AppPath $App.Path)
}

# ===================== SETTINGS =====================

function Get-CurrentScreen {
    $now = [RaceDisplay]::Current()
    return "$($now.dmPelsWidth),$($now.dmPelsHeight),$($now.dmDisplayFrequency)"
}

function Get-CurrentScale {
    try { return "$([RaceScale]::Current([System.Windows.Forms.Screen]::PrimaryScreen.DeviceName))" }
    catch { return '' }
}

function Clear-Settings {
    $Apps.Clear()
    $script:AppOrder = @()
    $script:Look = @{ Light = $false; Match = $false }
    $script:CheckUpdates = $true
    foreach ($name in $ModeNames) { $Screens[$name] = @{ Screen = ''; Scale = ''; Sim = ''; Profiles = @{} } }
}

# A profile entry made safe to put on a command line, or '' if there is nothing usable.
function Format-ProfileValue([string]$Id, [string]$Value) {
    $field = $ProfileFields[$Id]
    $clean = $Value.Replace('"', '').Trim().TrimEnd('\').Trim()
    if (-not $clean) { return '' }
    if ($field.Choices -and $field.Choices -notcontains $clean) { return '' }
    if ($field.Extension -and -not $clean.EndsWith($field.Extension, [StringComparison]::OrdinalIgnoreCase)) { $clean += $field.Extension }
    return $clean
}

# Settings saved by the first 2.0 release only held CrewChief's game.
function Get-SimFromChief([string]$Code) {
    foreach ($id in $Sims.Keys) { if ($Code -and $Sims[$id].Chief -eq $Code) { return $id } }
    return ''
}

# Reads saved settings. Without any, looks for installed apps to suggest in Setup.
function Import-Settings {
    $script:Configured = $false
    Clear-Settings
    Reset-Search
    if (Test-Path -LiteralPath $SettingsFile) {
        try {
            $saved = Get-Content -LiteralPath $SettingsFile -Raw -Encoding UTF8 | ConvertFrom-Json
            if (-not $saved.modes) { throw 'The settings file is empty or damaged.' }
            $script:Look = @{ Light = [bool]$saved.look.light; Match = [bool]$saved.look.matchWindows }
            # On unless it was switched off, so settings saved by earlier versions get it too.
            $script:CheckUpdates = ($saved.checkUpdates -ne $false)
            foreach ($name in $ModeNames) {
                $from = $saved.modes.$name
                $sim = "$($from.sim)"
                if (-not $sim) { $sim = Get-SimFromChief "$($from.chief)" }
                $profiles = @{}
                foreach ($id in $ProfileFields.Keys) {
                    $value = Format-ProfileValue $id "$($from.profiles.$id)"
                    if ($value) { $profiles[$id] = $value }
                }
                $Screens[$name] = @{ Screen = "$($from.screen)"; Scale = "$($from.scale)"; Sim = $sim; Profiles = $profiles }
            }
            foreach ($row in @($saved.apps)) {
                $key = "$($row.key)"
                $path = "$($row.path)"
                if (-not $key) { continue }
                if ($row.custom) {
                    if (-not $path -or (Get-PickProblem $path)) { continue }
                    $entry = New-CustomEntry "$($row.label)" $path
                } elseif ($Catalog.Contains($key)) {
                    if (-not $Catalog[$key].Url -and -not (Resolve-AppPath $path)) {
                        $found = Find-Installed $key
                        if ($found) { $path = $found }
                    }
                    $entry = New-AppEntry $key $path
                } else { continue }
                $entry.OnVR        = [bool]$row.vr
                $entry.OnMonitor   = [bool]$row.monitor
                $entry.CloseSwitch = [bool]$row.closeOnSwitch
                $entry.CloseAll    = [bool]$row.closeAll
                $entry.Minimized   = [bool]$row.startMinimized
                $Apps[$key] = $entry
                $script:AppOrder += $key
            }
            $script:Configured = $true
        } catch {
            Clear-Settings
            Write-Log "Could not read your saved settings. Please run Setup again. $($_.Exception.Message)"
        }
    }
    if (-not $script:Configured) {
        foreach ($key in $Catalog.Keys) {
            try {
                $entry = Find-KnownApp $key
                if ($entry) { $Apps[$key] = $entry; $script:AppOrder += $key }
            } catch { Write-Log "Could not look for $($Catalog[$key].Label): $($_.Exception.Message)" }
            Update-Ui
        }
        # Start Monitor mode on what the screen is doing now, so switching back from VR restores it.
        $Screens['Monitor'].Screen = Get-CurrentScreen
        $Screens['Monitor'].Scale = Get-CurrentScale
    }
}

function Set-SettingsFolder([string]$Folder) {
    $script:SettingsDir  = $Folder
    $script:SettingsFile = [System.IO.Path]::Combine($Folder, 'settings.json')
    $script:StateFile    = [System.IO.Path]::Combine($Folder, 'lastmode.txt')
}

# Runs once at startup: picks the first settings folder that can be written to, and moves
# over any settings that an earlier build saved in one of the others.
function Initialize-SettingsFolder {
    $places = @($SettingsDir) + @($OtherSettingsDirs)
    $use = -1
    for ($i = 0; $i -lt $places.Count -and $use -lt 0; $i++) {
        try {
            [void][System.IO.Directory]::CreateDirectory($places[$i])
            $probe = [System.IO.Path]::Combine($places[$i], 'write-test.tmp')
            Set-Content -LiteralPath $probe -Value 'ok'
            Remove-Item -LiteralPath $probe -Force
            $use = $i
        } catch { }
    }
    if ($use -lt 0) {
        Write-Log 'Windows will not let Race Mode save settings. Move the Race Mode folder to Documents and open it again.'
        return
    }
    if ($use -gt 0) {
        Set-SettingsFolder $places[$use]
        Write-Log "Race Mode cannot save inside its own folder, so settings are kept in $($places[$use])"
    }
    foreach ($old in @($places | Select-Object -Skip ($use + 1))) {
        try {
            if (-not (Test-Path -LiteralPath $old)) { continue }
            foreach ($name in 'settings.json', 'lastmode.txt') {
                $from = Join-Path $old $name
                if (-not (Test-Path -LiteralPath $from)) { continue }
                $to = Join-Path $SettingsDir $name
                # The newer file wins.
                if ((Test-Path -LiteralPath $to) -and (Get-Item -LiteralPath $to).LastWriteTime -ge (Get-Item -LiteralPath $from).LastWriteTime) {
                    Remove-Item -LiteralPath $from -Force
                } else {
                    Move-Item -LiteralPath $from -Destination $to -Force
                }
            }
            if (-not @(Get-ChildItem -LiteralPath $old -Force).Count) { Remove-Item -LiteralPath $old -Force }
        } catch { Write-Log "Could not move your earlier settings: $($_.Exception.Message)" }
    }
}

function Save-Settings($Data) {
    [void][System.IO.Directory]::CreateDirectory($SettingsDir)
    $temp = "$SettingsFile.tmp"
    Set-Content -LiteralPath $temp -Value (ConvertTo-Json -InputObject $Data -Depth 5) -Encoding UTF8
    Move-Item -LiteralPath $temp -Destination $SettingsFile -Force
}

function Get-LastMode {
    try { return "$(Get-Content -LiteralPath $StateFile -TotalCount 1)".Trim() } catch { return '' }
}

function Set-LastMode([string]$Name) {
    try {
        [void][System.IO.Directory]::CreateDirectory($SettingsDir)
        Set-Content -LiteralPath $StateFile -Value $Name
    } catch { Write-Log "Could not save the current mode: $($_.Exception.Message)" }
}

# ===================== CLOSING =====================

# Everything running that belongs to the apps being closed ($script:Closing).
function Get-RigProcesses {
    $names = @()
    $folders = @()
    foreach ($key in $script:Closing) {
        $app = $Apps[$key]
        $names += $app.Processes
        if ($app.CloseAlso) { $names += $app.CloseAlso }
        if ($app.Folder) { $folders += $app.Folder.TrimEnd('\') + '\' }
    }
    Get-Process | Where-Object {
        $proc = $_
        if ($proc.Id -eq $PID -or $GameProcesses -contains $proc.ProcessName -or $BlockedNames -contains $proc.ProcessName) { return $false }
        $path = $null
        try { $path = $proc.Path } catch { }
        # Never close anything that belongs to Windows.
        if ($path -and $path.StartsWith("$env:SystemRoot\", [StringComparison]::OrdinalIgnoreCase)) { return $false }
        if (Test-NameMatch $proc.ProcessName $names) { return $true }
        # Skip other software installed in the Steam library.
        if (-not $path -or $path -like '*\steamapps\*') { return $false }
        return [bool]($folders | Where-Object { $path.StartsWith($_, [StringComparison]::OrdinalIgnoreCase) })
    }
}

# Asks an app to close its windows, like clicking X, so a browser does not ask to restore next time.
# Returns $false if a window is still open (for example a "Leave site?" question).
function Close-Politely($App) {
    if (-not (Get-Process -Name $App.Processes -ErrorAction SilentlyContinue)) { return $true }
    Write-Log "Closing $($App.Label) normally..."
    $quiet = 0
    for ($i = 0; $i -lt 15; $i++) {
        $all = @(Get-Process -Name $App.Processes -ErrorAction SilentlyContinue)
        if ($all.Count -eq 0) { return $true }
        $windows = @($all | Where-Object { $_.MainWindowHandle -ne 0 })
        if ($windows.Count) {
            $quiet = 0
            foreach ($w in $windows) { try { [void]$w.CloseMainWindow() } catch { } }
        } else {
            $quiet++
            if ($quiet -ge 5) { return $true }   # only background processes are left
        }
        Wait-Seconds 1
    }
    return (-not (Get-Process -Name $App.Processes -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne 0 }))
}

# The program to send an app's own close command to, or $null if that cannot be used.
function Get-QuitFile($App) {
    if (-not $App.Quit) { return $null }
    $file = [string](Find-AppTarget $App)
    if ($file -notlike '*.exe' -or -not (Test-NameMatch (Get-ExeName $file) $App.Processes)) { return $null }
    # With Windows' own "run as administrator" box ticked, sending it would bring up a prompt.
    if (@(Get-AdminFlags $file).Count) { return $null }
    return $file
}

# Asks an open app to close itself. Never sent to a closed app, because that would start it.
function Send-Quit($App) {
    if (-not $App.Quit -or -not (Get-Process -Name $App.Processes -ErrorAction SilentlyContinue)) { return $false }
    $file = Get-QuitFile $App
    if (-not $file) { return $false }
    try {
        Write-Log "Asking $($App.Label) to close..."
        Start-Process -FilePath $file -WorkingDirectory (Split-Path -Parent $file) -ArgumentList $App.Quit
        return $true
    } catch {
        Write-Log "Could not ask $($App.Label) to close: $($_.Exception.Message)"
        return $false
    }
}

# Gives the apps that were asked time to save and close. Anything still open is dealt with afterwards.
function Wait-Quit($Keys) {
    for ($i = 0; $i -lt 20; $i++) {
        if (-not @($Keys | Where-Object { Get-Process -Name $Apps[$_].Processes -ErrorAction SilentlyContinue }).Count) { return }
        Wait-Seconds 1
    }
}

# Closes the apps ticked for this kind of close: 'CloseSwitch' or 'CloseAll'.
function Stop-Apps([string]$Column) {
    Stop-AppList @($script:AppOrder | Where-Object { $Apps[$_].$Column })
}

# Apps with their own close command are asked first, then browsers are closed politely,
# and whatever is left is force closed.
function Stop-AppList($List) {
    $keys = @($List)
    foreach ($key in $keys) { $script:MinWatch.Remove($key) }
    $asked = @($keys | Where-Object { Send-Quit $Apps[$_] })
    foreach ($key in @($keys | Where-Object { $Apps[$_].Graceful })) {
        # An administrator program cannot be asked to close. It is reported below instead.
        $found = @(Get-Process -Name $Apps[$key].Processes -ErrorAction SilentlyContinue)
        if ($found.Count -and -not @($found | Where-Object { Get-ProcessFile $_ }).Count) { continue }
        if (-not (Close-Politely $Apps[$key])) {
            Write-Problem "$($Apps[$key].Label) is still open. Check it for a question, then close it yourself."
            $keys = @($keys | Where-Object { $_ -ne $key })
        }
    }
    if ($asked.Count) { Wait-Quit $asked }
    $script:Closing = $keys
    $running = @(Get-RigProcesses)
    if ($running.Count -eq 0) { Write-Log 'All closed.'; return }
    Write-Log "Closing: $(($running.ProcessName | Sort-Object -Unique) -join ', ')"
    # Later passes catch anything that was restarted by another process.
    for ($try = 1; $try -le 3; $try++) {
        Stop-Process -Id @($running.Id) -Force -ErrorAction SilentlyContinue
        Wait-Seconds 2
        $running = @(Get-RigProcesses)
        if ($running.Count -eq 0) { Write-Log 'All closed.'; return }
        # Only administrator programs left: trying again will not help.
        if ($try -ge 2 -and -not @($running | Where-Object { Get-ProcessFile $_ }).Count) { break }
    }
    $admin = @()
    $other = @()
    foreach ($proc in $running) {
        $owner = Get-AdminOwner $keys $proc
        if ($owner) { $admin += $owner } else { $other += $proc.ProcessName }
    }
    if ($other.Count) { Write-Problem "Could NOT close: $(($other | Sort-Object -Unique) -join ', ')" }
    $left = @(Get-LeftAdmin)
    foreach ($key in @($admin | Select-Object -Unique)) {
        $label = $Apps[$key].Label
        if ($left -contains $key) { Write-Log "${label}: runs as administrator, so close it yourself."; Set-HomeView 'Log' }
        else {
            Write-Problem "$label is running as administrator, so Race Mode could not close it."
            Add-AdminBlocked $key
        }
    }
}

# ===================== ADMINISTRATOR APPS =====================

# The program file of a running process. Windows hides it for one running as administrator.
function Get-ProcessFile($Process) {
    try { return $Process.Path } catch { return $null }
}

# Which app a process belongs to, if it is one Race Mode is not allowed to close.
function Get-AdminOwner($Keys, $Process) {
    if (Get-ProcessFile $Process) { return $null }
    foreach ($key in $Keys) {
        if (Test-NameMatch $Process.ProcessName (@($Apps[$key].Processes) + @($Apps[$key].CloseAlso))) { return $key }
    }
    return $null
}

function Add-AdminBlocked([string]$Key) {
    if ($script:AdminBlocked -notcontains $Key) { $script:AdminBlocked = @($script:AdminBlocked) + $Key }
}

# Apps the user chose to leave as administrator and close themselves.
function Get-LeftAdminFile { return [System.IO.Path]::Combine($SettingsDir, 'leave-admin.txt') }

function Get-LeftAdmin {
    return @(Get-Content -LiteralPath (Get-LeftAdminFile) -ErrorAction SilentlyContinue | Where-Object { $_ })
}

function Set-LeftAdmin($Keys) {
    $all = @(@(Get-LeftAdmin) + @($Keys) | Select-Object -Unique)
    [void][System.IO.Directory]::CreateDirectory($SettingsDir)
    Set-Content -LiteralPath (Get-LeftAdminFile) -Value $all -Encoding UTF8
}

function Clear-LeftAdmin { Remove-Item -LiteralPath (Get-LeftAdminFile) -Force -ErrorAction SilentlyContinue }

# Windows' "Run this program as an administrator" box is stored here, per program file.
$CompatLayers = 'Software\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers'

function Get-AdminFlags([string]$Path) {
    if (-not $Path) { return }
    foreach ($root in 'HKEY_CURRENT_USER', 'HKEY_LOCAL_MACHINE') {
        $value = [string][Microsoft.Win32.Registry]::GetValue("$root\$CompatLayers", $Path, $null)
        if ($value -match 'RUNAS(ADMIN|HIGHEST)') { @{ Root = $root; Path = $Path; Value = $value } }
    }
}

# The same setting without the administrator part, or '' if nothing else is left in it.
function Get-FlagsWithoutAdmin([string]$Value) {
    $rest = @($Value -split '\s+' | Where-Object { $_ -and $_ -notmatch '^RUNAS(ADMIN|HIGHEST)$' })
    if (-not @($rest | Where-Object { $_ -notmatch '^[~$#!]+$' }).Count) { return '' }
    return ($rest -join ' ')
}

# Turns that box off. The all-users one can only be changed after Windows asks permission.
function Remove-AdminFlag($Flag) {
    $new = Get-FlagsWithoutAdmin $Flag.Value
    if ($Flag.Root -eq 'HKEY_CURRENT_USER') {
        $store = [Microsoft.Win32.Registry]::CurrentUser.OpenSubKey($CompatLayers, $true)
        try {
            if ($new) { $store.SetValue($Flag.Path, $new) } else { $store.DeleteValue($Flag.Path, $false) }
        } finally { $store.Close() }
        return
    }
    $where = "HKLM\$CompatLayers"
    if ($new) { $line = "add `"$where`" /v `"$($Flag.Path)`" /t REG_SZ /d `"$new`" /f /reg:64" }
    else { $line = "delete `"$where`" /v `"$($Flag.Path)`" /f /reg:64" }
    $tool = [System.IO.Path]::Combine($env:SystemRoot, 'System32\reg.exe')
    Start-Process -FilePath $tool -ArgumentList $line -Verb RunAs -WindowStyle Hidden -Wait
}

# The text of the help box.
function Get-AdminHelp($Keys) {
    $keys = @($Keys)
    $it = 'it'
    $each = $Apps[$keys[0]].Label
    if ($keys.Count -gt 1) { $it = 'them'; $each = 'each app' }
    $lines = @(
        "Windows does not let Race Mode close a program that runs as administrator."
        ''
        'TO FIX IT'
        "1.  Open $each. In its own settings, turn off running as administrator, if it has that option."
        '2.  Exit it from its icon near the clock (right-click it, then Exit).'
        '3.  Still running as administrator? Press Show me the file, right-click it > Properties >'
        '     Compatibility, untick "Run this program as an administrator". Check "Change settings'
        '     for all users" there too.'
        "4.  Open it again. Race Mode can then close $it."
        ''
        'OR LEAVE IT AS IT IS'
        "Press Leave it as is and close $it yourself. Race Mode will stop warning you."
        'To be asked again, open Setup and press Save.'
    )
    if ($keys -contains 'SimHub') {
        $lines += ''
        $lines += 'About SimHub: Race Mode normally closes it with SimHub''s own exit command, even as'
        $lines += 'administrator, but that did not work this time. SimHub suggests running as'
        $lines += 'administrator if it does not detect a game.'
    }
    return ($lines -join [Environment]::NewLine)
}

# ===================== OPENING =====================

function Test-AppRunning($App, [string]$Target) {
    $names = @($App.Processes)
    if ($Target -like '*.exe') { $names += [WildcardPattern]::Escape((Get-ExeName $Target)) }
    return [bool](Get-Process -Name $names -ErrorAction SilentlyContinue)
}

# SimHub's code for a sim, or $null if it is not safe to send one.
function Get-HubCode($Sim, [string]$Target) {
    $codes = @($Sim.Hub)
    if (-not $Sim.Check) { return $codes[0] }
    if (-not $Target) { return $null }
    $data = Join-Path (Split-Path -Parent $Target) 'PluginsData'
    foreach ($code in $codes) {
        if (Test-Path -LiteralPath (Join-Path $data $code) -PathType Container) { return $code }
    }
    return $null
}

# What an app is told in a mode. Start = used when Race Mode starts it. Live = also taken while running.
function Get-StartChoices([string]$Key, [string]$ModeName, [string]$Target) {
    $choice = @{ Start = @(); Live = @(); Names = @(); Notes = @() }
    $mode = $Screens[$ModeName]
    if (-not $mode) { return $choice }     # no mode in use, so there is nothing to tell the app
    if ($mode.Sim -and $Sims.Contains($mode.Sim)) {
        $sim = $Sims[$mode.Sim]
        if ($Key -eq 'Chief') {
            if ($sim.Chief) { $choice.Start += "-game $($sim.Chief)"; $choice.Names += $sim.Name }
            else { $choice.Notes += "CrewChief has no setting for $($sim.Name), so its game is left as it is." }
        }
        if ($Key -eq 'SimHub') {
            $code = Get-HubCode $sim $Target
            if ($code) {
                $choice.Start += "-switchgame $code"
                $choice.Live += "-switchgame $code"
                $choice.Names += $sim.Name
            } elseif ($Target) { $choice.Notes += "Pick $($sim.Name) inside SimHub once. After that Race Mode can switch to it." }
        }
    }
    foreach ($id in $ProfileFields.Keys) {
        $field = $ProfileFields[$id]
        if ($field.App -ne $Key) { continue }
        $value = Format-ProfileValue $id "$($mode.Profiles[$id])"
        if (-not $value) { continue }
        $argument = $field.Arg -f $value
        $choice.Start += $argument
        if ($field.Live) { $choice.Live += $argument }
        if ($field.Choices) { $choice.Names += "profile $value" } else { $choice.Names += $value }
    }
    return $choice
}

# Windows hides the file of a program running as administrator from one that is not.
function Test-Elevated($App) {
    foreach ($proc in @(Get-Process -Name $App.Processes -ErrorAction SilentlyContinue)) {
        $file = $null
        try { $file = $proc.Path } catch { }
        if (-not $file) { return $true }
    }
    return $false
}

# An app that is already open is only told things it accepts while running, and never with a prompt.
function Send-ToRunning($App, [string]$Target, $Choice) {
    $label = $App.Label
    if (-not $Choice.Start.Count) { Write-Log "  ${label}: already running"; return }
    if (-not $Choice.Live.Count -or -not $Target) {
        $tip = ''
        if (-not $App.CloseSwitch) { $tip = ' Tick Close on switch to change it.' }
        Write-Log "  ${label}: already running, so it was not changed.$tip"
        return
    }
    if (Test-Elevated $App) { Write-Log "  ${label}: running as administrator, so change it inside the app."; return }
    try {
        Start-Process -FilePath $Target -WorkingDirectory (Split-Path -Parent $Target) -ArgumentList ($Choice.Live -join ' ')
        Write-Log "  ${label}: already running, switched to $($Choice.Names -join ', ')"
    } catch {
        Write-Problem "  ${label}: could not switch - $($_.Exception.Message)"
    }
}

function Start-RigApp([string]$Key, [string]$Target, $Choice) {
    $app = $Apps[$Key]
    if (Test-AppRunning $app $Target) { Send-ToRunning $app $Target $Choice; return }
    if (-not $Target) { Write-Problem "  $($app.Label): NOT FOUND. Remove it in Setup and add it again."; return }
    try {
        $start = @{ FilePath = $Target }
        if ($Target -like '*.exe') { $start.WorkingDirectory = Split-Path -Parent $Target }
        $arguments = @($Choice.Start)
        if ($app.Minimized -and $app.MinArg) { $arguments += $app.MinArg }
        if ($arguments.Count) { $start.ArgumentList = $arguments -join ' ' }
        if ($app.Minimized -and $Target -like '*.exe') { $start.WindowStyle = 'Minimized' }
        if (Test-StorePath $Target) { $start = @{ FilePath = 'explorer.exe'; ArgumentList = $Target } }
        Start-Process @start
        # Many apps ignore the request above, so their window is also watched for.
        if ($app.Minimized) { Add-MinimizeWatch $Key $Target }
        $with = ''
        if ($Choice.Names.Count) { $with = " ($($Choice.Names -join ', '))" }
        Write-Log "  $($app.Label): started$with"
    } catch {
        Write-Problem "  $($app.Label): failed to start - $($_.Exception.Message)"
    }
}

# SteamVR needs the Steam client up first. Gives up after 30 seconds.
function Wait-Steam {
    for ($i = 0; $i -lt 30; $i++) {
        if (Get-Process -Name 'steamwebhelper' -ErrorAction SilentlyContinue) { break }
        Wait-Seconds 1
    }
    Wait-Seconds 5
}

# Everything opens at once. Steam links such as SteamVR follow as soon as Steam is up.
function Open-RigApps($Keys, $Targets, [string]$ModeName) {
    $later = @($Keys | Where-Object { $Apps[$_].Url })
    foreach ($key in @($Keys | Where-Object { -not $Apps[$_].Url })) {
        $choice = Get-StartChoices $key $ModeName $Targets[$key]
        Start-RigApp $key $Targets[$key] $choice
        foreach ($note in $choice.Notes) { Write-Log "  $note" }
    }
    if ($later.Count) {
        Wait-Steam
        foreach ($key in $later) { Start-RigApp $key $Targets[$key] (Get-StartChoices $key $ModeName $Targets[$key]) }
    }
}

# ===================== START MINIMIZED =====================

# The process names that mean an app is running.
function Get-AppNames($App, [string]$Target) {
    $names = @($App.Processes)
    if ($Target -like '*.exe') { $names += [WildcardPattern]::Escape((Get-ExeName $Target)) }
    return @($names | Where-Object { $_ })
}

# Nothing waits for this: the other apps keep opening while a timer looks for the window.
function Add-MinimizeWatch([string]$Key, [string]$Target) {
    $script:MinWatch[$Key] = @{
        Names = @(Get-AppNames $Apps[$Key] $Target); Until = (Get-Date).AddSeconds(45); Done = @(); Found = $false
    }
    if ($script:MinTimer) { $script:MinTimer.Start() }
}

# Each window is minimized once, so one you open again yourself stays open.
function Update-MinimizeWatch {
    foreach ($key in @($script:MinWatch.Keys)) {
        $watch = $script:MinWatch[$key]
        if (-not $watch) { continue }
        $running = @(Get-Process -Name $watch.Names -ErrorAction SilentlyContinue)
        $ids = [int[]]@($running | ForEach-Object { $_.Id })
        if ($ids.Count) {
            foreach ($window in @([RaceWindows]::Find($ids))) {
                if ($watch.Done -contains $window) { continue }
                # Once the app has shown itself, only a little longer is needed.
                if (-not $watch.Found) {
                    $watch.Found = $true
                    $soon = (Get-Date).AddSeconds(15)
                    if ($soon -lt $watch.Until) { $watch.Until = $soon }
                }
                if ([RaceWindows]::IsMinimized($window)) { continue }
                # Windows hides every program file of an app that runs as administrator.
                if (-not @($running | Where-Object { Get-ProcessFile $_ }).Count) {
                    # Removed first: writing to the log lets the timer run again.
                    $script:MinWatch.Remove($key)
                    Write-Log "  $($Apps[$key].Label): runs as administrator, so use its own start minimized setting."
                    break
                }
                [RaceWindows]::Minimize($window)
                $watch.Done += $window
            }
        }
        if ((Get-Date) -ge $watch.Until) { $script:MinWatch.Remove($key) }
    }
    if (-not $script:MinWatch.Count -and $script:MinTimer) { $script:MinTimer.Stop() }
}

# Run after the window has closed: finishes minimizing, out of sight, then Race Mode exits.
function Complete-MinimizeWatch {
    while ($script:MinWatch.Count) {
        try { Update-MinimizeWatch } catch { break }
        Start-Sleep -Milliseconds 400
    }
}

# ===================== NEW VERSIONS =====================

# "v3.1" as a version number that can be compared, or $null.
function ConvertTo-Version([string]$Text) {
    if ($Text -notmatch '^\s*v?(\d{1,6}(\.\d{1,6}){0,3})\s*$') { return $null }
    $parts = @($Matches[1].Split('.'))
    while ($parts.Count -lt 4) { $parts += '0' }
    return [version]($parts -join '.')
}

# Reads GitHub's answer about the newest release. Returns Version and Link if it is newer, else $null.
function Get-UpdateInfo([string]$Json, [string]$Current) {
    try { $release = $Json | ConvertFrom-Json } catch { return $null }
    if (-not $release -or $release.draft -or $release.prerelease) { return $null }
    $new = ConvertTo-Version "$($release.tag_name)"
    $have = ConvertTo-Version $Current
    if (-not $new -or -not $have -or $new -le $have) { return $null }
    # The app zip itself if the release has one, so one click downloads it. Only ever from this project.
    $from = "https://github.com/$AppRepo/releases"
    $link = @($release.assets) | Where-Object {
        $_.name -like 'RaceMode*.zip' -and $_.name -notlike '*GitHub*' -and
        "$($_.browser_download_url)".StartsWith("$from/download/", [StringComparison]::OrdinalIgnoreCase)
    } | ForEach-Object { "$($_.browser_download_url)" } | Select-Object -First 1
    if (-not $link) { $link = "$from/latest" }
    return @{ Version = ("$($release.tag_name)".Trim() -replace '^v', ''); Link = $link }
}

# Asks in the background, so nothing waits for it. Without a connection it stays quiet.
function Start-UpdateCheck {
    if (-not $script:CheckUpdates -or $script:UpdateTask -or $script:Update) { return }
    try {
        Add-Type -AssemblyName System.Net.Http
        [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
        $client = New-Object System.Net.Http.HttpClient
        $client.Timeout = [TimeSpan]::FromSeconds(10)
        $client.DefaultRequestHeaders.UserAgent.ParseAdd("RaceMode/$AppVersion")
        $script:UpdateTask = $client.GetStringAsync("https://api.github.com/repos/$AppRepo/releases/latest")
        $script:UpdateTimer.Start()
    } catch { $script:UpdateTask = $null }
}

function Complete-UpdateCheck {
    $task = $script:UpdateTask
    if (-not $task) { $script:UpdateTimer.Stop(); return }
    if (-not $task.IsCompleted) { return }
    $script:UpdateTimer.Stop()
    $script:UpdateTask = $null
    if ($task.IsFaulted -or $task.IsCanceled -or -not $script:CheckUpdates) { return }
    $info = Get-UpdateInfo $task.Result $AppVersion
    if ($info) { Show-Update $info }
}

function Show-Update($Info) {
    $script:Update = $Info
    $script:Ui.UpdateButton.Content = "New version $($Info.Version) - Download"
    $script:Ui.UpdateButton.ToolTip = $Info.Link
    $script:Ui.UpdateButton.Visibility = 'Visible'
    Write-Log "Race Mode $($Info.Version) is available. Press the button at the top to download it."
}

# True the first time a new version is seen from a desktop shortcut, so the window stays
# open that once. After that, shortcuts close the window as usual.
function Test-NewNotice {
    if (-not $script:Update) { return $false }
    $file = [System.IO.Path]::Combine($SettingsDir, 'update-seen.txt')
    if ("$(Get-Content -LiteralPath $file -TotalCount 1 -ErrorAction SilentlyContinue)" -eq $script:Update.Version) { return $false }
    try { Set-Content -LiteralPath $file -Value $script:Update.Version } catch { return $false }
    return $true
}

# ===================== SCREEN =====================

function Format-Screen([string]$Screen) {
    $w, $h, $hz = $Screen.Split(',')
    return "$w x $h  at $hz Hz"
}

function Set-RigScale([int]$Percent) {
    try {
        $name = [System.Windows.Forms.Screen]::PrimaryScreen.DeviceName
        if ([RaceScale]::Current($name) -eq $Percent) { Write-Log "Scaling: already $Percent%"; return $true }
        if ([RaceScale]::Set($name, $Percent)) { Write-Log "Scaling: set to $Percent%"; Wait-Seconds 3; return $true }
    } catch { Write-Log "Scaling: $($_.Exception.Message)" }
    Write-Problem "Scaling: could NOT set $Percent%. Set it by hand."
    return $false
}

# Returns $true if the main screen ends up as the mode asks.
function Set-RigDisplay($Want) {
    if (-not $Want.Screen -and -not $Want.Scale) { Write-Log 'Screen: left as it is'; return $true }
    if ($Want.Screen) {
        $label = Format-Screen $Want.Screen
        if ((Get-CurrentScreen) -eq $Want.Screen) {
            Write-Log "Screen: already $label"
        } else {
            $w, $h, $hz = $Want.Screen.Split(',')
            $result = [RaceDisplay]::SetMode([int]$w, [int]$h, [int]$hz)
            if ($result -ne 0) {
                Write-Problem "Screen: could NOT set $label (code $result). Check Setup."
                return $false
            }
            Write-Log "Screen: set to $label"
            Wait-Seconds 5
        }
    }
    # Scaling goes second, because Windows can change it along with the resolution.
    if ($Want.Scale) { return (Set-RigScale ([int]$Want.Scale)) }
    return $true
}

# ===================== ACTIONS =====================

function Get-RunningGame { return (Get-Process -Name $GameProcesses -ErrorAction SilentlyContinue | Select-Object -First 1) }

function Test-Ready {
    if (-not $script:Configured) { Write-Problem 'Open Setup and press Save first. Nothing was changed.'; return $false }
    $game = Get-RunningGame
    if ($game) {
        Write-Problem "A game is running ($($game.ProcessName)). Close it first. Nothing was changed."
        return $false
    }
    return $true
}

function Invoke-RigMode([string]$ModeName) {
    if (-not (Test-Ready)) { return }
    Write-Log "--- $ModeName mode ---"
    $want = $Screens[$ModeName]
    $keys = @($script:AppOrder | Where-Object { $Apps[$_]."On$ModeName" })

    # Find every program before closing anything, so they can all be opened back to back.
    $targets = @{}
    foreach ($key in $keys) { $targets[$key] = Find-AppTarget $Apps[$key] }

    # Already in this mode: close nothing and leave the screen alone. Only open what is not running.
    if ((Get-LastMode) -eq $ModeName -and (-not $want.Screen -or (Get-CurrentScreen) -eq $want.Screen)) {
        $missing = @($keys | Where-Object { -not (Test-AppRunning $Apps[$_] $targets[$_]) })
        if ($missing.Count -eq 0) { Write-Log "Already in $ModeName mode. Nothing to do."; return }
        Write-Log "Already in $ModeName mode. Opening only what is not running:"
        Open-RigApps $missing $targets $ModeName
        return
    }
    Set-LastMode ''

    Stop-Apps 'CloseSwitch'
    $screenOk = Set-RigDisplay $want
    if (-not $screenOk) { Write-Log 'Opening your apps anyway.' }

    if ($keys.Count) { Write-Log 'Opening apps:' }
    Open-RigApps $keys $targets $ModeName
    if ($screenOk) { Set-LastMode $ModeName }

    if ($script:Problems) { Write-Log "Finished with $($script:Problems) problem(s). See above." }
    else { Write-Log 'READY TO RACE.' }
}

# End of session: close the apps and leave them closed. Screen and PC are left alone.
function Invoke-CloseAll {
    if (-not (Test-Ready)) { return }
    Write-Log '--- Close all apps ---'
    Set-LastMode ''
    Stop-Apps 'CloseAll'
}

# The buttons beside one app: 'Start', 'Restart' or 'Close'. Starting is allowed while a game
# runs, to bring back an app that crashed. Closing is not.
function Invoke-SingleApp([string]$Key, [string]$What) {
    $app = $Apps[$Key]
    if (-not $script:Configured -or -not $app) { return }
    if ($What -ne 'Start') {
        $game = Get-RunningGame
        if ($game) { Write-Problem "A game is running ($($game.ProcessName)). Nothing was closed."; return }
    }
    Write-Log "--- $What $($app.Label) ---"
    $target = Find-AppTarget $app
    if ($What -eq 'Restart' -and -not $target) {
        Write-Problem "  $($app.Label): NOT FOUND, so it was not closed. Remove it in Setup and add it again."
        return
    }
    if ($What -ne 'Start') {
        Stop-AppList @($Key)
        if ($What -eq 'Close') { return }
        if (Test-AppRunning $app $target) { Write-Log "  $($app.Label): still open, so it was not restarted."; return }
    }
    # A Steam link such as SteamVR starts Steam by itself, so there is nothing to wait for.
    if ($app.Url) { Start-RigApp $Key $target (Get-StartChoices $Key (Get-LastMode) $target); return }
    Open-RigApps @($Key) @{ $Key = $target } (Get-LastMode)
}

function Invoke-Check {
    Write-Log '--- Check only, nothing is changed ---'
    $scale = Get-CurrentScale
    if ($scale) { $scale = "$scale%" } else { $scale = 'unknown' }
    Write-Log "Main screen: $(Format-Screen (Get-CurrentScreen)), scaling $scale"
    foreach ($name in $ModeNames) {
        $sim = $Screens[$name].Sim
        if ($sim -and $Sims.Contains($sim)) { Write-Log "$name mode sim: $($Sims[$sim].Name)" }
    }
    foreach ($key in $script:AppOrder) {
        $app = $Apps[$key]
        if ($app.Url -or -not ($app.OnVR -or $app.OnMonitor)) { continue }
        $target = Find-AppTarget $app
        if ($target) { Write-Log "  $($app.Label): found" } else { Write-Log "  $($app.Label): NOT FOUND" }
    }
    $script:Closing = @($script:AppOrder | Where-Object { $Apps[$_].CloseSwitch })
    $running = @(Get-RigProcesses)
    if ($running.Count) { Write-Log "Running now and closed on a switch: $(($running.ProcessName | Sort-Object -Unique) -join ', ')" }
    $left = @(Get-LeftAdmin)
    foreach ($key in $script:AppOrder) {
        $app = $Apps[$key]
        if (($app.CloseSwitch -or $app.CloseAll) -and (Test-Elevated $app)) {
            if (Get-QuitFile $app) { Write-Log "  $($app.Label): running as administrator. Race Mode can still ask it to close." }
            else {
                Write-Log "  $($app.Label): running as administrator, so Race Mode cannot close it."
                if ($left -notcontains $key) { Add-AdminBlocked $key }
            }
        }
    }
}

function New-DesktopShortcut {
    $shell = New-Object -ComObject WScript.Shell
    $base = "-NoProfile -ExecutionPolicy Bypass -STA -WindowStyle Hidden -File `"$PSCommandPath`""
    $shortcuts = [ordered]@{ 'Race Mode' = $base; 'VR Gaming' = "$base -Run VR"; 'Monitor Gaming' = "$base -Run Monitor"; 'Close All Apps' = "$base -Run Close" }
    foreach ($name in $shortcuts.Keys) {
        $link = $shell.CreateShortcut((Join-Path ([Environment]::GetFolderPath('Desktop')) "$name.lnk"))
        $link.TargetPath = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
        $link.Arguments = $shortcuts[$name]
        $link.WorkingDirectory = $PSScriptRoot
        $link.WindowStyle = 7
        $icon = Join-Path $PSScriptRoot "Icons\$name 3.1.ico"
        if (Test-Path -LiteralPath $icon) { $link.IconLocation = "$icon,0" }
        $link.Save()
    }
    Write-Log 'Four desktop shortcuts created. Keep the Race Mode folder where it is.'
}

# ===================== WINDOW =====================

$ThemeXaml = @{
    Dark = @'
<ResourceDictionary xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
  <SolidColorBrush x:Key="Back" Color="#FF080A09"/>
  <SolidColorBrush x:Key="Panel" Color="#FF12170F"/>
  <SolidColorBrush x:Key="ButtonBack" Color="#FF1D2516"/>
  <SolidColorBrush x:Key="Hover" Color="#FF2A371D"/>
  <SolidColorBrush x:Key="Line" Color="#FF333F28"/>
  <SolidColorBrush x:Key="Lime" Color="#FF8CBF05"/>
  <SolidColorBrush x:Key="Text" Color="#FFF4F7EF"/>
  <SolidColorBrush x:Key="Soft" Color="#FFAAB8A0"/>
  <SolidColorBrush x:Key="Ink" Color="#FF0A0C0B"/>
  <SolidColorBrush x:Key="DetailText" Color="#FFC4E86A"/>
  <SolidColorBrush x:Key="PlateInk" Color="#FF1D2A05"/>
  <SolidColorBrush x:Key="FieldBack" Color="#FF080A09"/>
  <SolidColorBrush x:Key="Track" Color="#FF2C3524"/>
  <SolidColorBrush x:Key="Knob" Color="#FF8C9884"/>
  <SolidColorBrush x:Key="OnKnob" Color="#FF0A0C0B"/>
  <SolidColorBrush x:Key="Thumb" Color="#FF46553E"/>
  <SolidColorBrush x:Key="LogText" Color="#FFCDE8AA"/>
  <SolidColorBrush x:Key="PlateFill" Color="#FF202918"/>
  <SolidColorBrush x:Key="Stripe" Color="#FF6F8260"/>
  <SolidColorBrush x:Key="ClosePlate" Color="#FF331818"/>
  <SolidColorBrush x:Key="CloseStripe" Color="#FFFF5A5A"/>
  <SolidColorBrush x:Key="CloseDetail" Color="#FFE3C4C4"/>
  <LinearGradientBrush x:Key="Accent" StartPoint="0,0" EndPoint="1,0"><GradientStop Color="#FF79A600" Offset="0"/><GradientStop Color="#FFF4F7EF" Offset="0.65"/><GradientStop Color="#FFC2C8BD" Offset="1"/></LinearGradientBrush>
  <LinearGradientBrush x:Key="Bright" StartPoint="0,0" EndPoint="1,0.4"><GradientStop Color="#FF8CBF05" Offset="0"/><GradientStop Color="#FFE9F5C8" Offset="1"/></LinearGradientBrush>
  <LinearGradientBrush x:Key="CardEdge" StartPoint="0,0" EndPoint="1,1"><GradientStop Color="#FF56664A" Offset="0"/><GradientStop Color="#FF222B1A" Offset="0.5"/><GradientStop Color="#FF56664A" Offset="1"/></LinearGradientBrush>
  <LinearGradientBrush x:Key="CardOnEdge" StartPoint="0,0" EndPoint="1,1"><GradientStop Color="#FFA9E015" Offset="0"/><GradientStop Color="#FF4D6A00" Offset="0.5"/><GradientStop Color="#FFF4F7EF" Offset="1"/></LinearGradientBrush>
  <LinearGradientBrush x:Key="CloseEdge" StartPoint="0,0" EndPoint="1,1"><GradientStop Color="#FFA33A3A" Offset="0"/><GradientStop Color="#FF3A1B1B" Offset="0.5"/><GradientStop Color="#FFA33A3A" Offset="1"/></LinearGradientBrush>
  <LinearGradientBrush x:Key="CardFill" StartPoint="0,0" EndPoint="0,1"><GradientStop Color="#FF192012" Offset="0"/><GradientStop Color="#FF0D100C" Offset="0.75"/></LinearGradientBrush>
  <LinearGradientBrush x:Key="CloseFill" StartPoint="0,0" EndPoint="0,1"><GradientStop Color="#FF241212" Offset="0"/><GradientStop Color="#FF100C0C" Offset="0.75"/></LinearGradientBrush>
  <RadialGradientBrush x:Key="CardOnFill" Center="0.5,0.28" GradientOrigin="0.5,0.28" RadiusX="0.85" RadiusY="0.65"><GradientStop Color="#FF35500A" Offset="0"/><GradientStop Color="#FF10150C" Offset="1"/></RadialGradientBrush>
  <RadialGradientBrush x:Key="TopGlow" Center="0.14,-0.04" GradientOrigin="0.14,-0.04" RadiusX="0.65" RadiusY="0.45"><GradientStop Color="#5779A600" Offset="0"/><GradientStop Color="#0079A600" Offset="1"/></RadialGradientBrush>
  <DrawingBrush x:Key="Weave" TileMode="Tile" Viewport="0,0,6,6" ViewportUnits="Absolute" Viewbox="0,0,6,6" ViewboxUnits="Absolute">
    <DrawingBrush.Drawing><GeometryDrawing Geometry="M 0,6 L 6,0"><GeometryDrawing.Pen><Pen Brush="#0AFFFFFF" Thickness="1.4"/></GeometryDrawing.Pen></GeometryDrawing></DrawingBrush.Drawing>
  </DrawingBrush>
</ResourceDictionary>
'@
    Light = @'
<ResourceDictionary xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
  <SolidColorBrush x:Key="Back" Color="#FFEEF1EB"/>
  <SolidColorBrush x:Key="Panel" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="ButtonBack" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="Hover" Color="#FFE4EFCB"/>
  <SolidColorBrush x:Key="Line" Color="#FFC5CEBB"/>
  <SolidColorBrush x:Key="Lime" Color="#FF4F6D00"/>
  <SolidColorBrush x:Key="Text" Color="#FF151A10"/>
  <SolidColorBrush x:Key="Soft" Color="#FF4D5645"/>
  <SolidColorBrush x:Key="Ink" Color="#FF0A0C0B"/>
  <SolidColorBrush x:Key="DetailText" Color="#FF4F6D00"/>
  <SolidColorBrush x:Key="PlateInk" Color="#FF1D2A05"/>
  <SolidColorBrush x:Key="FieldBack" Color="#FFF6F8F3"/>
  <SolidColorBrush x:Key="Track" Color="#FFC3CBBA"/>
  <SolidColorBrush x:Key="Knob" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="OnKnob" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="Thumb" Color="#FFAEB9A2"/>
  <SolidColorBrush x:Key="LogText" Color="#FF3D5400"/>
  <SolidColorBrush x:Key="PlateFill" Color="#FFE3E8DC"/>
  <SolidColorBrush x:Key="Stripe" Color="#FFA9B59C"/>
  <SolidColorBrush x:Key="ClosePlate" Color="#FFF8E1E1"/>
  <SolidColorBrush x:Key="CloseStripe" Color="#FFD64545"/>
  <SolidColorBrush x:Key="CloseDetail" Color="#FF8A3A3A"/>
  <LinearGradientBrush x:Key="Accent" StartPoint="0,0" EndPoint="1,0"><GradientStop Color="#FF4F6D00" Offset="0"/><GradientStop Color="#FF79A600" Offset="0.65"/><GradientStop Color="#FF7F8876" Offset="1"/></LinearGradientBrush>
  <LinearGradientBrush x:Key="Bright" StartPoint="0,0" EndPoint="1,0.4"><GradientStop Color="#FF8CBF05" Offset="0"/><GradientStop Color="#FFCBE47E" Offset="1"/></LinearGradientBrush>
  <LinearGradientBrush x:Key="CardEdge" StartPoint="0,0" EndPoint="1,1"><GradientStop Color="#FFC9D1C0" Offset="0"/><GradientStop Color="#FFDDE3D6" Offset="0.5"/><GradientStop Color="#FFC9D1C0" Offset="1"/></LinearGradientBrush>
  <LinearGradientBrush x:Key="CardOnEdge" StartPoint="0,0" EndPoint="1,1"><GradientStop Color="#FF79A600" Offset="0"/><GradientStop Color="#FF4F6D00" Offset="0.5"/><GradientStop Color="#FFA9C75A" Offset="1"/></LinearGradientBrush>
  <LinearGradientBrush x:Key="CloseEdge" StartPoint="0,0" EndPoint="1,1"><GradientStop Color="#FFDF9C9C" Offset="0"/><GradientStop Color="#FFF0CACA" Offset="0.5"/><GradientStop Color="#FFDF9C9C" Offset="1"/></LinearGradientBrush>
  <LinearGradientBrush x:Key="CardFill" StartPoint="0,0" EndPoint="0,1"><GradientStop Color="#FFFFFFFF" Offset="0"/><GradientStop Color="#FFF4F6F1" Offset="0.75"/></LinearGradientBrush>
  <LinearGradientBrush x:Key="CloseFill" StartPoint="0,0" EndPoint="0,1"><GradientStop Color="#FFFFF8F8" Offset="0"/><GradientStop Color="#FFFDEEEE" Offset="0.75"/></LinearGradientBrush>
  <RadialGradientBrush x:Key="CardOnFill" Center="0.5,0.28" GradientOrigin="0.5,0.28" RadiusX="0.85" RadiusY="0.65"><GradientStop Color="#FFEAF6C6" Offset="0"/><GradientStop Color="#FFFFFFFF" Offset="1"/></RadialGradientBrush>
  <RadialGradientBrush x:Key="TopGlow" Center="0.14,-0.04" GradientOrigin="0.14,-0.04" RadiusX="0.65" RadiusY="0.45"><GradientStop Color="#3879A600" Offset="0"/><GradientStop Color="#0079A600" Offset="1"/></RadialGradientBrush>
  <DrawingBrush x:Key="Weave" TileMode="Tile" Viewport="0,0,6,6" ViewportUnits="Absolute" Viewbox="0,0,6,6" ViewboxUnits="Absolute">
    <DrawingBrush.Drawing><GeometryDrawing Geometry="M 0,6 L 6,0"><GeometryDrawing.Pen><Pen Brush="#09000000" Thickness="1.4"/></GeometryDrawing.Pen></GeometryDrawing></DrawingBrush.Drawing>
  </DrawingBrush>
</ResourceDictionary>
'@
}

$MainXaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Race Mode" Width="880" Height="700" WindowStyle="None" AllowsTransparency="True"
        Background="Transparent" ResizeMode="CanMinimize" WindowStartupLocation="CenterScreen"
        FontFamily="Bahnschrift, Segoe UI" FontStretch="SemiCondensed" FontSize="13.5" UseLayoutRounding="True">
  <Window.Resources>
    <Style x:Key="Card" TargetType="Button">
      <Setter Property="Foreground" Value="{DynamicResource Text}"/>
      <Setter Property="Background" Value="{DynamicResource CardFill}"/>
      <Setter Property="BorderBrush" Value="{DynamicResource CardEdge}"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Grid x:Name="Root" Background="Transparent" Margin="5">
              <Canvas>
                <Path x:Name="Glow" Fill="#FF8CBF05" Visibility="Collapsed">
                  <Path.Effect><DropShadowEffect Color="#FF8CBF05" BlurRadius="22" ShadowDepth="0" Opacity="0.75"/></Path.Effect>
                </Path>
                <Path x:Name="Face" Fill="{TemplateBinding Background}" Stroke="{TemplateBinding BorderBrush}" StrokeThickness="2"/>
                <Path x:Name="Plate" Fill="{DynamicResource PlateFill}"/>
              </Canvas>
              <Rectangle x:Name="Stripe" Width="6" HorizontalAlignment="Left" Margin="2,40,0,114" Fill="{DynamicResource Stripe}"/>
              <ContentPresenter/>
            </Grid>
            <ControlTemplate.Triggers>
              <Trigger Property="Tag" Value="On">
                <Setter TargetName="Face" Property="Fill" Value="{DynamicResource CardOnFill}"/>
                <Setter TargetName="Face" Property="Stroke" Value="{DynamicResource CardOnEdge}"/>
                <Setter TargetName="Plate" Property="Fill" Value="{DynamicResource Bright}"/>
                <Setter TargetName="Stripe" Property="Fill" Value="#FFA9E015"/>
                <Setter TargetName="Glow" Property="Visibility" Value="Visible"/>
              </Trigger>
              <Trigger Property="IsMouseOver" Value="True">
                <Setter TargetName="Face" Property="StrokeThickness" Value="3"/>
                <Setter TargetName="Root" Property="Margin" Value="2"/>
              </Trigger>
              <Trigger Property="IsPressed" Value="True">
                <Setter TargetName="Root" Property="Margin" Value="7"/>
              </Trigger>
              <Trigger Property="IsEnabled" Value="False">
                <Setter TargetName="Root" Property="Opacity" Value="0.45"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>

    <Style x:Key="CloseCard" TargetType="Button">
      <Setter Property="Foreground" Value="{DynamicResource Text}"/>
      <Setter Property="Background" Value="{DynamicResource CloseFill}"/>
      <Setter Property="BorderBrush" Value="{DynamicResource CloseEdge}"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Grid x:Name="Root" Background="Transparent" Margin="5">
              <Canvas>
                <Path x:Name="Glow" Fill="#FF8CBF05" Visibility="Collapsed">
                  <Path.Effect><DropShadowEffect Color="#FF8CBF05" BlurRadius="22" ShadowDepth="0" Opacity="0.75"/></Path.Effect>
                </Path>
                <Path x:Name="Face" Fill="{TemplateBinding Background}" Stroke="{TemplateBinding BorderBrush}" StrokeThickness="2"/>
                <Path x:Name="Plate" Fill="{DynamicResource ClosePlate}"/>
              </Canvas>
              <Rectangle x:Name="Stripe" Width="6" HorizontalAlignment="Left" Margin="2,40,0,114" Fill="{DynamicResource CloseStripe}"/>
              <ContentPresenter/>
            </Grid>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True">
                <Setter TargetName="Face" Property="StrokeThickness" Value="3"/>
                <Setter TargetName="Root" Property="Margin" Value="2"/>
              </Trigger>
              <Trigger Property="IsPressed" Value="True">
                <Setter TargetName="Root" Property="Margin" Value="7"/>
              </Trigger>
              <Trigger Property="IsEnabled" Value="False">
                <Setter TargetName="Root" Property="Opacity" Value="0.45"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>

    <Style x:Key="Pill" TargetType="Button">
      <Setter Property="Foreground" Value="{DynamicResource Text}"/>
      <Setter Property="Background" Value="{DynamicResource ButtonBack}"/>
      <Setter Property="BorderBrush" Value="{DynamicResource Line}"/>
      <Setter Property="Padding" Value="18,0"/>
      <Setter Property="Height" Value="38"/>
      <Setter Property="FontSize" Value="15"/>
      <Setter Property="FontWeight" Value="SemiBold"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Grid x:Name="Root" Background="Transparent">
              <Canvas>
                <Path x:Name="Face" Fill="{TemplateBinding Background}" Stroke="{TemplateBinding BorderBrush}" StrokeThickness="1"/>
              </Canvas>
              <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center" Margin="{TemplateBinding Padding}"/>
            </Grid>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True">
                <Setter TargetName="Face" Property="Stroke" Value="{DynamicResource Lime}"/>
                <Setter TargetName="Face" Property="StrokeThickness" Value="2"/>
              </Trigger>
              <Trigger Property="IsPressed" Value="True">
                <Setter TargetName="Root" Property="Opacity" Value="0.7"/>
              </Trigger>
              <Trigger Property="IsEnabled" Value="False">
                <Setter TargetName="Root" Property="Opacity" Value="0.45"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>

    <Style x:Key="Primary" TargetType="Button" BasedOn="{StaticResource Pill}">
      <Setter Property="Background" Value="{DynamicResource Bright}"/>
      <Setter Property="BorderBrush" Value="{DynamicResource Bright}"/>
      <Setter Property="Foreground" Value="{DynamicResource Ink}"/>
      <Setter Property="FontSize" Value="17"/>
      <Setter Property="FontWeight" Value="Bold"/>
    </Style>

    <Style x:Key="Tab" TargetType="Button" BasedOn="{StaticResource Pill}">
      <Setter Property="Height" Value="24"/>
      <Setter Property="FontSize" Value="12.5"/>
      <Setter Property="Padding" Value="14,0"/>
      <Style.Triggers>
        <Trigger Property="Tag" Value="On">
          <Setter Property="Background" Value="{DynamicResource Bright}"/>
          <Setter Property="BorderBrush" Value="{DynamicResource Bright}"/>
          <Setter Property="Foreground" Value="{DynamicResource Ink}"/>
        </Trigger>
      </Style.Triggers>
    </Style>

    <Style x:Key="Tick" TargetType="CheckBox">
      <Setter Property="Foreground" Value="{DynamicResource Text}"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="CheckBox">
            <StackPanel Orientation="Horizontal" Background="Transparent">
              <Border x:Name="Box" Width="18" Height="18" CornerRadius="2" BorderThickness="1.5"
                      BorderBrush="{DynamicResource Lime}" Background="{DynamicResource FieldBack}">
                <Path x:Name="Mark" Data="M 2,7 L 6,11 13,3" Stroke="{DynamicResource Ink}" StrokeThickness="2.5" Visibility="Hidden"/>
              </Border>
              <ContentPresenter Margin="7,0,0,0" VerticalAlignment="Center"/>
            </StackPanel>
            <ControlTemplate.Triggers>
              <Trigger Property="IsChecked" Value="True">
                <Setter TargetName="Box" Property="Background" Value="{DynamicResource Bright}"/>
                <Setter TargetName="Mark" Property="Visibility" Value="Visible"/>
              </Trigger>
              <Trigger Property="IsKeyboardFocused" Value="True">
                <Setter TargetName="Box" Property="BorderThickness" Value="2.5"/>
              </Trigger>
              <Trigger Property="IsEnabled" Value="False">
                <Setter Property="Opacity" Value="0.45"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>

    <Style x:Key="Chrome" TargetType="Button">
      <Setter Property="Foreground" Value="{DynamicResource Soft}"/>
      <Setter Property="FontFamily" Value="Segoe UI"/>
      <Setter Property="Width" Value="36"/>
      <Setter Property="Height" Value="30"/>
      <Setter Property="FontSize" Value="16"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Border x:Name="Face" Background="Transparent" CornerRadius="8">
              <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True">
                <Setter TargetName="Face" Property="Background" Value="{DynamicResource Hover}"/>
                <Setter Property="Foreground" Value="{DynamicResource Text}"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>

    <Style TargetType="CheckBox">
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="VerticalAlignment" Value="Center"/>
      <Setter Property="HorizontalAlignment" Value="Center"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="CheckBox">
            <Grid Width="44" Height="24" Background="Transparent">
              <Path x:Name="Track" Data="M 0,1 L 44,1 44,23 0,23 Z" Fill="{DynamicResource Track}"/>
              <Path x:Name="Knob" Data="M 0,0 L 16,0 16,16 0,16 Z" Margin="3,0" Fill="{DynamicResource Knob}"
                    HorizontalAlignment="Left" VerticalAlignment="Center"/>
            </Grid>
            <ControlTemplate.Triggers>
              <Trigger Property="IsChecked" Value="True">
                <Setter TargetName="Track" Property="Fill" Value="{DynamicResource Accent}"/>
                <Setter TargetName="Knob" Property="HorizontalAlignment" Value="Right"/>
                <Setter TargetName="Knob" Property="Fill" Value="{DynamicResource OnKnob}"/>
              </Trigger>
              <Trigger Property="IsMouseOver" Value="True">
                <Setter TargetName="Track" Property="Opacity" Value="0.85"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>

    <Style TargetType="ComboBoxItem">
      <Setter Property="Foreground" Value="{DynamicResource Text}"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="ComboBoxItem">
            <Border x:Name="Row" Background="Transparent" Padding="12,6">
              <ContentPresenter/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsHighlighted" Value="True">
                <Setter TargetName="Row" Property="Background" Value="{DynamicResource Hover}"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>

    <Style TargetType="ComboBox">
      <Setter Property="Foreground" Value="{DynamicResource Text}"/>
      <Setter Property="Height" Value="30"/>
      <Setter Property="Margin" Value="0,3"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="ComboBox">
            <Grid>
              <ToggleButton Focusable="False" ClickMode="Press"
                            IsChecked="{Binding IsDropDownOpen, Mode=TwoWay, RelativeSource={RelativeSource TemplatedParent}}">
                <ToggleButton.Template>
                  <ControlTemplate TargetType="ToggleButton">
                    <Border x:Name="Box" Background="{DynamicResource FieldBack}" BorderBrush="{DynamicResource Line}" BorderThickness="1" CornerRadius="2">
                      <Path Data="M 0 0 L 4 4 L 8 0" Stroke="{DynamicResource Lime}" StrokeThickness="2"
                            HorizontalAlignment="Right" VerticalAlignment="Center" Margin="0,0,12,0"/>
                    </Border>
                    <ControlTemplate.Triggers>
                      <Trigger Property="IsMouseOver" Value="True">
                        <Setter TargetName="Box" Property="BorderBrush" Value="{DynamicResource Lime}"/>
                      </Trigger>
                    </ControlTemplate.Triggers>
                  </ControlTemplate>
                </ToggleButton.Template>
              </ToggleButton>
              <ContentPresenter IsHitTestVisible="False" Margin="12,0,28,0" VerticalAlignment="Center"
                                Content="{TemplateBinding SelectionBoxItem}"/>
              <Popup x:Name="PART_Popup" Placement="Bottom" AllowsTransparency="True" Focusable="False"
                     IsOpen="{TemplateBinding IsDropDownOpen}">
                <Border Background="{DynamicResource Panel}" BorderBrush="{DynamicResource Lime}" BorderThickness="1" CornerRadius="2" Padding="0,4"
                        MaxHeight="280" MinWidth="{Binding ActualWidth, RelativeSource={RelativeSource TemplatedParent}}">
                  <ScrollViewer VerticalScrollBarVisibility="Auto">
                    <ItemsPresenter/>
                  </ScrollViewer>
                </Border>
              </Popup>
            </Grid>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>

    <Style TargetType="ScrollBar">
      <Setter Property="Width" Value="10"/>
      <Setter Property="MinWidth" Value="10"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="ScrollBar">
            <Grid Background="Transparent">
              <Track x:Name="PART_Track" IsDirectionReversed="True">
                <Track.Thumb>
                  <Thumb>
                    <Thumb.Template>
                      <ControlTemplate TargetType="Thumb">
                        <Border Background="{DynamicResource Thumb}" CornerRadius="1" Margin="2,0"/>
                      </ControlTemplate>
                    </Thumb.Template>
                  </Thumb>
                </Track.Thumb>
              </Track>
            </Grid>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
  </Window.Resources>

  <Border Background="{DynamicResource Back}" BorderBrush="{DynamicResource Line}" BorderThickness="1" CornerRadius="20"
          TextElement.Foreground="{DynamicResource Text}">
    <Grid x:Name="Surface" RenderOptions.BitmapScalingMode="HighQuality">
    <Border Background="{DynamicResource Weave}" CornerRadius="19" IsHitTestVisible="False"/>
    <Border Background="{DynamicResource TopGlow}" CornerRadius="19" IsHitTestVisible="False"/>
    <Grid Margin="22,0,22,18">
      <Grid.RowDefinitions>
        <RowDefinition Height="70"/>
        <RowDefinition Height="*"/>
      </Grid.RowDefinitions>

      <Grid x:Name="TitleBar" Background="Transparent">
        <StackPanel Orientation="Horizontal" VerticalAlignment="Center" HorizontalAlignment="Left">
          <StackPanel Orientation="Horizontal" Margin="8,0,12,0" VerticalAlignment="Center">
            <StackPanel.RenderTransform><SkewTransform AngleX="-20"/></StackPanel.RenderTransform>
            <Rectangle Width="7" Height="28" Fill="#FF79A600"/>
            <Rectangle Width="5" Height="28" Fill="#FFB9D96A" Margin="4,0,0,0"/>
            <Rectangle Width="3" Height="28" Fill="{DynamicResource Stripe}" Margin="4,0,0,0"/>
          </StackPanel>
          <TextBlock FontSize="31" FontWeight="Bold" FontStyle="Italic" VerticalAlignment="Center">
            <Run Text="RACE "/><Run Text="MODE" Foreground="{DynamicResource Accent}"/>
          </TextBlock>
          <TextBlock Text="3.0" FontSize="14" FontWeight="SemiBold" Foreground="{DynamicResource Soft}" VerticalAlignment="Center" Margin="14,3,0,0"/>
        </StackPanel>
        <StackPanel Orientation="Horizontal" HorizontalAlignment="Right" VerticalAlignment="Center">
          <Button x:Name="UpdateButton" Style="{StaticResource Primary}" Height="30" FontSize="13.5" Margin="0,0,12,0" Visibility="Collapsed"/>
          <Button x:Name="MinButton" Style="{StaticResource Chrome}" Content="&#x2013;" ToolTip="Minimize"/>
          <Button x:Name="CloseButton" Style="{StaticResource Chrome}" Content="&#x2715;" ToolTip="Close"/>
        </StackPanel>
      </Grid>

      <!-- Home -->
      <Grid x:Name="HomePage" Grid.Row="1">
        <Grid.RowDefinitions>
          <RowDefinition Height="342"/>
          <RowDefinition Height="*"/>
          <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>

        <Grid x:Name="Cards" Margin="-5,0">
          <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="*"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
          <Button x:Name="VrCard" Grid.Column="0" Style="{StaticResource Card}">
            <Grid>
              <Grid.RowDefinitions><RowDefinition Height="34"/><RowDefinition Height="*"/><RowDefinition Height="108"/></Grid.RowDefinitions>
              <Border x:Name="VrBadge" Background="{DynamicResource Bright}" Padding="14,2" Margin="0,10,18,0"
                      HorizontalAlignment="Right" VerticalAlignment="Top" Visibility="Hidden">
                <Border.RenderTransform><SkewTransform AngleX="-14"/></Border.RenderTransform>
                <TextBlock Text="LAST USED" FontSize="11" FontWeight="Bold" Foreground="{DynamicResource Ink}"/>
              </Border>
              <Image x:Name="VrImage" Grid.Row="1" MaxHeight="172" Margin="18,2"/>
              <StackPanel Grid.Row="2" Margin="20,22,10,0">
                <Viewbox Height="42" StretchDirection="DownOnly" HorizontalAlignment="Left">
                  <TextBlock x:Name="VrTitle" Text="VR Gaming" FontSize="24" FontWeight="Bold" FontStyle="Italic" Padding="0,0,4,0"/>
                </Viewbox>
                <TextBlock x:Name="VrSimName" Height="20" FontSize="16" FontWeight="SemiBold" TextTrimming="CharacterEllipsis"/>
                <TextBlock x:Name="VrDetail" Foreground="{DynamicResource DetailText}" FontSize="13.5" TextTrimming="CharacterEllipsis"/>
              </StackPanel>
            </Grid>
          </Button>
          <Button x:Name="MonitorCard" Grid.Column="1" Style="{StaticResource Card}">
            <Grid>
              <Grid.RowDefinitions><RowDefinition Height="34"/><RowDefinition Height="*"/><RowDefinition Height="108"/></Grid.RowDefinitions>
              <Border x:Name="MonitorBadge" Background="{DynamicResource Bright}" Padding="14,2" Margin="0,10,18,0"
                      HorizontalAlignment="Right" VerticalAlignment="Top" Visibility="Hidden">
                <Border.RenderTransform><SkewTransform AngleX="-14"/></Border.RenderTransform>
                <TextBlock Text="LAST USED" FontSize="11" FontWeight="Bold" Foreground="{DynamicResource Ink}"/>
              </Border>
              <Image x:Name="MonitorImage" Grid.Row="1" MaxHeight="172" Margin="18,2"/>
              <StackPanel Grid.Row="2" Margin="20,22,10,0">
                <Viewbox Height="42" StretchDirection="DownOnly" HorizontalAlignment="Left">
                  <TextBlock x:Name="MonitorTitle" Text="Monitor Gaming" FontSize="24" FontWeight="Bold" FontStyle="Italic" Padding="0,0,4,0"/>
                </Viewbox>
                <TextBlock x:Name="MonitorSimName" Height="20" FontSize="16" FontWeight="SemiBold" TextTrimming="CharacterEllipsis"/>
                <TextBlock x:Name="MonitorDetail" Foreground="{DynamicResource DetailText}" FontSize="13.5" TextTrimming="CharacterEllipsis"/>
              </StackPanel>
            </Grid>
          </Button>
          <Button x:Name="CloseCard" Grid.Column="2" Style="{StaticResource CloseCard}">
            <Grid>
              <Grid.RowDefinitions><RowDefinition Height="34"/><RowDefinition Height="*"/><RowDefinition Height="108"/></Grid.RowDefinitions>
              <Image x:Name="CloseImage" Grid.Row="1" MaxHeight="112" MaxWidth="112" Margin="18,6"/>
              <StackPanel Grid.Row="2" Margin="20,22,10,0">
                <Viewbox Height="42" StretchDirection="DownOnly" HorizontalAlignment="Left">
                  <TextBlock Text="Close All Apps" FontSize="24" FontWeight="Bold" FontStyle="Italic" Padding="0,0,4,0"/>
                </Viewbox>
                <Border Height="20"/>
                <TextBlock Text="Done for the day" Foreground="{DynamicResource CloseDetail}" FontSize="14"/>
              </StackPanel>
            </Grid>
          </Button>
        </Grid>

        <Border x:Name="LogPanel" Grid.Row="1" Background="{DynamicResource Panel}" Margin="0,12,0,0">
          <DockPanel>
            <DockPanel DockPanel.Dock="Top" Margin="16,7,10,5">
              <StackPanel DockPanel.Dock="Right" Orientation="Horizontal">
                <Button x:Name="AppsTab" Style="{StaticResource Tab}" Content="Apps" Tag="On"/>
                <Button x:Name="LogTab" Style="{StaticResource Tab}" Content="Activity" Margin="6,0,0,0"/>
              </StackPanel>
              <Rectangle DockPanel.Dock="Left" Width="9" Height="9" Fill="{DynamicResource Lime}" Margin="0,1,10,0" VerticalAlignment="Center"/>
              <TextBlock x:Name="StatusText" Text="Pick a mode" Foreground="{DynamicResource Text}" FontSize="17" FontWeight="SemiBold"
                         VerticalAlignment="Center" TextTrimming="CharacterEllipsis" Margin="0,0,10,0"/>
            </DockPanel>
            <Grid DockPanel.Dock="Top" Height="3">
              <Rectangle Fill="{DynamicResource Accent}" Opacity="0.55"/>
              <ProgressBar x:Name="Progress" IsIndeterminate="True" Visibility="Hidden"
                           Background="{DynamicResource Track}" Foreground="{DynamicResource Lime}" BorderThickness="0"/>
            </Grid>
            <Grid>
              <ScrollViewer x:Name="StatusScroll" VerticalScrollBarVisibility="Auto" Margin="14,8,6,6">
                <StackPanel>
                  <UniformGrid x:Name="StatusList" Columns="3" VerticalAlignment="Top"/>
                  <TextBlock x:Name="StatusEmpty" Text="Your apps show here once they are added in Setup." Foreground="{DynamicResource Soft}" Margin="2,4,0,0"/>
                </StackPanel>
              </ScrollViewer>
              <TextBox x:Name="LogBox" Visibility="Collapsed" IsReadOnly="True" Background="Transparent" BorderThickness="0" Foreground="{DynamicResource LogText}"
                       FontFamily="Consolas" FontStretch="Normal" FontSize="12" TextWrapping="Wrap" VerticalScrollBarVisibility="Auto" Margin="12,6,8,8"/>
            </Grid>
          </DockPanel>
        </Border>

        <DockPanel x:Name="Tools" Grid.Row="2" Margin="0,14,0,0" LastChildFill="False">
          <Button x:Name="SetupButton" Style="{StaticResource Primary}" Content="Setup" Width="160"/>
          <Button x:Name="ShortcutButton" Style="{StaticResource Pill}" Content="Create desktop shortcuts" DockPanel.Dock="Right"/>
          <Button x:Name="CheckButton" Style="{StaticResource Pill}" Content="Check apps" DockPanel.Dock="Right" Margin="0,0,10,0"/>
        </DockPanel>
      </Grid>

      <!-- Setup -->
      <Grid x:Name="SetupPage" Grid.Row="1" Visibility="Collapsed">
        <Grid.RowDefinitions>
          <RowDefinition Height="Auto"/>
          <RowDefinition Height="Auto"/>
          <RowDefinition Height="Auto"/>
          <RowDefinition Height="Auto"/>
          <RowDefinition Height="*"/>
          <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>

        <DockPanel Margin="2,0,2,10">
          <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" Margin="16,0,0,0" VerticalAlignment="Top">
            <CheckBox x:Name="LightBox" Style="{StaticResource Tick}" Content="Light mode"/>
            <CheckBox x:Name="MatchBox" Style="{StaticResource Tick}" Content="Match Windows" Margin="18,0,0,0"
                      ToolTip="Switch between light and dark automatically, following the Windows app color setting"/>
          </StackPanel>
          <TextBlock x:Name="SetupIntro" Foreground="{DynamicResource Soft}" TextWrapping="Wrap" VerticalAlignment="Center"/>
        </DockPanel>

        <Grid Grid.Row="1">
          <Grid.ColumnDefinitions>
            <ColumnDefinition Width="*"/>
            <ColumnDefinition Width="14"/>
            <ColumnDefinition Width="*"/>
          </Grid.ColumnDefinitions>
          <Border x:Name="VrPanel" Background="{DynamicResource Panel}" BorderBrush="{DynamicResource Lime}" BorderThickness="5,0,0,0" Padding="14,10">
            <Grid>
              <Grid.ColumnDefinitions><ColumnDefinition Width="84"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
              <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
              <TextBlock Text="VR Gaming" Grid.ColumnSpan="2" FontSize="19" FontStyle="Italic" FontWeight="Bold" Foreground="{DynamicResource Lime}" Margin="0,0,0,4"/>
              <TextBlock Text="Screen" Grid.Row="1" Foreground="{DynamicResource Soft}" VerticalAlignment="Center"/>
              <ComboBox x:Name="VrScreen" Grid.Row="1" Grid.Column="1"/>
              <TextBlock Text="Scaling" Grid.Row="2" Foreground="{DynamicResource Soft}" VerticalAlignment="Center"/>
              <ComboBox x:Name="VrScale" Grid.Row="2" Grid.Column="1"/>
              <TextBlock Text="Sim" Grid.Row="3" Foreground="{DynamicResource Soft}" VerticalAlignment="Center"/>
              <ComboBox x:Name="VrSim" Grid.Row="3" Grid.Column="1"/>
              <TextBlock x:Name="VrSimHint" Grid.Row="4" Grid.Column="1" Foreground="{DynamicResource Soft}" FontSize="11" TextTrimming="CharacterEllipsis" Margin="2,0,0,0"/>
            </Grid>
          </Border>
          <Border x:Name="MonitorPanel" Grid.Column="2" Background="{DynamicResource Panel}" BorderBrush="{DynamicResource Lime}" BorderThickness="5,0,0,0" Padding="14,10">
            <Grid>
              <Grid.ColumnDefinitions><ColumnDefinition Width="84"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
              <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
              <TextBlock Text="Monitor Gaming" Grid.ColumnSpan="2" FontSize="19" FontStyle="Italic" FontWeight="Bold" Foreground="{DynamicResource Lime}" Margin="0,0,0,4"/>
              <TextBlock Text="Screen" Grid.Row="1" Foreground="{DynamicResource Soft}" VerticalAlignment="Center"/>
              <ComboBox x:Name="MonitorScreen" Grid.Row="1" Grid.Column="1"/>
              <TextBlock Text="Scaling" Grid.Row="2" Foreground="{DynamicResource Soft}" VerticalAlignment="Center"/>
              <ComboBox x:Name="MonitorScale" Grid.Row="2" Grid.Column="1"/>
              <TextBlock Text="Sim" Grid.Row="3" Foreground="{DynamicResource Soft}" VerticalAlignment="Center"/>
              <ComboBox x:Name="MonitorSim" Grid.Row="3" Grid.Column="1"/>
              <TextBlock x:Name="MonitorSimHint" Grid.Row="4" Grid.Column="1" Foreground="{DynamicResource Soft}" FontSize="11" TextTrimming="CharacterEllipsis" Margin="2,0,0,0"/>
            </Grid>
          </Border>
        </Grid>

        <DockPanel Grid.Row="2" Margin="0,14,0,8" LastChildFill="False">
          <TextBlock Text="Your apps" FontSize="19" FontStyle="Italic" FontWeight="Bold" Foreground="{DynamicResource Text}" VerticalAlignment="Center"/>
          <Button x:Name="AddButton" Style="{StaticResource Pill}" Content="+  Add app" DockPanel.Dock="Right" Height="34"/>
          <Button x:Name="FindButton" Style="{StaticResource Pill}" Content="Find installed apps" DockPanel.Dock="Right" Height="34" Margin="0,0,10,0"/>
          <Button x:Name="HelpButton" Style="{StaticResource Pill}" Content="Can't find one?" DockPanel.Dock="Right" Height="34" Margin="0,0,10,0"/>
          <Button x:Name="ProfilesButton" Style="{StaticResource Pill}" Content="App profiles" DockPanel.Dock="Right" Height="34" Margin="0,0,10,0" Visibility="Collapsed"/>
        </DockPanel>

        <Grid Grid.Row="3" Margin="14,0,30,4">
          <Grid.ColumnDefinitions>
            <ColumnDefinition Width="*"/><ColumnDefinition Width="90"/><ColumnDefinition Width="100"/>
            <ColumnDefinition Width="100"/><ColumnDefinition Width="80"/><ColumnDefinition Width="100"/><ColumnDefinition Width="32"/>
          </Grid.ColumnDefinitions>
          <TextBlock Text="App" Foreground="{DynamicResource Soft}" FontSize="12"/>
          <TextBlock Text="Open in VR" Grid.Column="1" Foreground="{DynamicResource Soft}" FontSize="12" HorizontalAlignment="Center"/>
          <TextBlock Text="Open on Monitor" Grid.Column="2" Foreground="{DynamicResource Soft}" FontSize="12" HorizontalAlignment="Center"/>
          <TextBlock Text="Close on switch" Grid.Column="3" Foreground="{DynamicResource Soft}" FontSize="12" HorizontalAlignment="Center"/>
          <TextBlock Text="Close All" Grid.Column="4" Foreground="{DynamicResource Soft}" FontSize="12" HorizontalAlignment="Center"/>
          <TextBlock Text="Start minimized" Grid.Column="5" Foreground="{DynamicResource Soft}" FontSize="12" HorizontalAlignment="Center"/>
        </Grid>

        <ScrollViewer x:Name="AppScroll" Grid.Row="4" VerticalScrollBarVisibility="Visible">
          <StackPanel x:Name="AppList"/>
        </ScrollViewer>

        <DockPanel Grid.Row="5" Margin="0,12,0,0" LastChildFill="False">
          <TextBlock Text="Apps set to close are force closed. Save your work first." Foreground="{DynamicResource Soft}" VerticalAlignment="Center"/>
          <Button x:Name="SaveButton" Style="{StaticResource Primary}" Content="Save" Width="140" DockPanel.Dock="Right"/>
          <Button x:Name="CancelButton" Style="{StaticResource Pill}" Content="Cancel" DockPanel.Dock="Right" Margin="0,0,10,0"/>
          <CheckBox x:Name="UpdateBox" Style="{StaticResource Tick}" Content="Check for new versions" DockPanel.Dock="Right" Margin="0,0,18,0" VerticalAlignment="Center"
                    ToolTip="Asks GitHub for the newest Race Mode release each time it opens"/>
        </DockPanel>
      </Grid>

      <!-- Profiles per mode -->
      <Grid x:Name="ProfilePage" Grid.Row="1" Visibility="Collapsed">
        <Grid.RowDefinitions>
          <RowDefinition Height="Auto"/>
          <RowDefinition Height="Auto"/>
          <RowDefinition Height="*"/>
          <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>
        <StackPanel Margin="2,0,2,12">
          <TextBlock Text="App profiles" FontSize="23" FontStyle="Italic" FontWeight="Bold" Foreground="{DynamicResource Lime}" Margin="0,0,0,4"/>
          <TextBlock Foreground="{DynamicResource Soft}" TextWrapping="Wrap"
                     Text="Optional. Pick what each app loads in each mode. Type names exactly as the app shows them, or leave a box empty to change nothing. It applies to apps that open in that mode; keep Close on switch ticked so they restart with it."/>
        </StackPanel>
        <Grid Grid.Row="1" Margin="14,0,30,4">
          <Grid.ColumnDefinitions><ColumnDefinition Width="220"/><ColumnDefinition Width="*"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
          <TextBlock Text="App" Foreground="{DynamicResource Soft}" FontSize="12"/>
          <TextBlock Text="VR Gaming" Grid.Column="1" Foreground="{DynamicResource Soft}" FontSize="12" Margin="6,0"/>
          <TextBlock Text="Monitor Gaming" Grid.Column="2" Foreground="{DynamicResource Soft}" FontSize="12" Margin="6,0"/>
        </Grid>
        <ScrollViewer Grid.Row="2" VerticalScrollBarVisibility="Visible">
          <StackPanel x:Name="ProfileList"/>
        </ScrollViewer>
        <DockPanel Grid.Row="3" Margin="0,12,0,0" LastChildFill="False">
          <TextBlock Text="Press Done, then Save." Foreground="{DynamicResource Soft}" VerticalAlignment="Center"/>
          <Button x:Name="ProfileDoneButton" Style="{StaticResource Primary}" Content="Done" Width="140" DockPanel.Dock="Right"/>
        </DockPanel>
      </Grid>

      <!-- An app runs as administrator -->
      <Grid x:Name="AdminPage" Grid.Row="1" Visibility="Collapsed">
        <Grid.RowDefinitions>
          <RowDefinition Height="Auto"/>
          <RowDefinition Height="*"/>
          <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>
        <TextBlock x:Name="AdminTitle" FontSize="23" FontStyle="Italic" FontWeight="Bold" Foreground="{DynamicResource Lime}" TextWrapping="Wrap" Margin="2,0,2,12"/>
        <Border x:Name="AdminPanel" Grid.Row="1" Background="{DynamicResource Panel}" Padding="18,14">
          <ScrollViewer VerticalScrollBarVisibility="Auto">
            <StackPanel>
              <TextBlock x:Name="AdminText" TextWrapping="Wrap" FontSize="14" LineHeight="22"/>
              <TextBlock x:Name="AdminFixNote" TextWrapping="Wrap" Foreground="{DynamicResource Lime}" Margin="0,14,0,0"/>
            </StackPanel>
          </ScrollViewer>
        </Border>
        <DockPanel Grid.Row="2" Margin="0,12,0,0" LastChildFill="False">
          <Button x:Name="AdminLeaveButton" Style="{StaticResource Pill}" Content="Leave it as is"/>
          <Button x:Name="AdminCloseButton" Style="{StaticResource Pill}" Content="Back" Margin="10,0,0,0"/>
          <Button x:Name="AdminFixButton" Style="{StaticResource Primary}" Content="Fix it for me" Width="140" DockPanel.Dock="Right"/>
          <Button x:Name="AdminShowButton" Style="{StaticResource Pill}" Content="Show me the file" DockPanel.Dock="Right" Margin="0,0,10,0"/>
        </DockPanel>
      </Grid>

      <!-- Can't find an app -->
      <Grid x:Name="FindPage" Grid.Row="1" Visibility="Collapsed">
        <Grid.RowDefinitions>
          <RowDefinition Height="Auto"/>
          <RowDefinition Height="Auto"/>
          <RowDefinition Height="*"/>
          <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>
        <StackPanel Margin="2,0,2,10">
          <TextBlock Text="Can't find an app?" FontSize="23" FontStyle="Italic" FontWeight="Bold" Foreground="{DynamicResource Lime}" Margin="0,0,0,4"/>
          <TextBlock Foreground="{DynamicResource Soft}" TextWrapping="Wrap"
                     Text="Easiest: open the app, go back, and press Find installed apps. Or pick it below and Browse opens the best folder to start in. Still lost? Right-click its Start menu icon and choose Open file location, or pick its desktop shortcut."/>
        </StackPanel>
        <Border x:Name="SearchPanel" Grid.Row="1" Background="{DynamicResource Panel}" BorderBrush="{DynamicResource Lime}" BorderThickness="5,0,0,0" Height="36" Padding="12,0" Margin="0,0,0,10">
          <Grid>
            <TextBlock x:Name="SearchHint" Text="Type to search" Foreground="{DynamicResource Soft}" VerticalAlignment="Center" Margin="2,0"/>
            <TextBox x:Name="SearchBox" Background="Transparent" BorderThickness="0" Foreground="{DynamicResource Text}" CaretBrush="{DynamicResource Lime}" FontSize="14" VerticalAlignment="Center"/>
          </Grid>
        </Border>
        <ScrollViewer x:Name="FindScroll" Grid.Row="2" VerticalScrollBarVisibility="Auto">
          <StackPanel x:Name="FindList"/>
        </ScrollViewer>
        <DockPanel Grid.Row="3" Margin="0,12,0,0" LastChildFill="False">
          <Button x:Name="BackButton" Style="{StaticResource Pill}" Content="Back" Width="140"/>
          <Button x:Name="OtherButton" Style="{StaticResource Pill}" Content="Browse for any other program" DockPanel.Dock="Right"/>
        </DockPanel>
      </Grid>
    </Grid>
    </Grid>
  </Border>
</Window>
'@

# One line in the app list.
$RowXaml = @'
<Border xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Background="{DynamicResource Panel}" Height="40" Margin="0,0,6,5" Padding="14,0,14,0">
  <Grid>
    <Grid.ColumnDefinitions>
      <ColumnDefinition Width="*"/><ColumnDefinition Width="90"/><ColumnDefinition Width="100"/>
      <ColumnDefinition Width="100"/><ColumnDefinition Width="80"/><ColumnDefinition Width="100"/><ColumnDefinition Width="32"/>
    </Grid.ColumnDefinitions>
    <TextBox x:Name="AppName" Background="Transparent" BorderThickness="0" Foreground="{DynamicResource Text}" CaretBrush="{DynamicResource Lime}"
             FontSize="14" VerticalAlignment="Center" Margin="-2,0,8,0"/>
    <CheckBox x:Name="Vr" Grid.Column="1"/>
    <CheckBox x:Name="Monitor" Grid.Column="2"/>
    <CheckBox x:Name="Switch" Grid.Column="3"/>
    <CheckBox x:Name="All" Grid.Column="4"/>
    <CheckBox x:Name="Min" Grid.Column="5" ToolTip="Minimize this app when Race Mode starts it. Some apps do not allow it."/>
    <Button x:Name="Remove" Grid.Column="6" Content="&#x2715;" ToolTip="Remove from the list" HorizontalAlignment="Right"/>
  </Grid>
</Border>
'@

# One line on the "App profiles" screen. A box to type in, or a list where there are fixed choices.
$FieldXaml = @'
<Border xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Background="{DynamicResource Panel}" Margin="0,0,6,5" Padding="14,6,8,6">
  <Grid>
    <Grid.ColumnDefinitions><ColumnDefinition Width="220"/><ColumnDefinition Width="*"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
    <StackPanel VerticalAlignment="Center">
      <TextBlock x:Name="FieldApp" Foreground="{DynamicResource Text}" FontSize="14"/>
      <TextBlock x:Name="FieldName" Foreground="{DynamicResource Soft}" FontSize="11"/>
    </StackPanel>
    <Border x:Name="VrFrame" Grid.Column="1" Background="{DynamicResource FieldBack}" BorderBrush="{DynamicResource Line}" BorderThickness="1" CornerRadius="2" Height="30" Margin="6,0" Padding="8,0">
      <TextBox x:Name="VrText" Background="Transparent" BorderThickness="0" Foreground="{DynamicResource Text}" CaretBrush="{DynamicResource Lime}" VerticalAlignment="Center" MaxLength="120"/>
    </Border>
    <ComboBox x:Name="VrPick" Grid.Column="1" Margin="6,0" Visibility="Collapsed"/>
    <Border x:Name="MonitorFrame" Grid.Column="2" Background="{DynamicResource FieldBack}" BorderBrush="{DynamicResource Line}" BorderThickness="1" CornerRadius="2" Height="30" Margin="6,0" Padding="8,0">
      <TextBox x:Name="MonitorText" Background="Transparent" BorderThickness="0" Foreground="{DynamicResource Text}" CaretBrush="{DynamicResource Lime}" VerticalAlignment="Center" MaxLength="120"/>
    </Border>
    <ComboBox x:Name="MonitorPick" Grid.Column="2" Margin="6,0" Visibility="Collapsed"/>
  </Grid>
</Border>
'@

# One line on the "Can't find one?" screen.
$HintXaml = @'
<Border xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Background="{DynamicResource Panel}" Margin="0,0,6,5" Padding="14,8">
  <Grid>
    <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
    <StackPanel VerticalAlignment="Center" Margin="0,0,12,0">
      <TextBlock x:Name="HintName" Foreground="{DynamicResource Text}" FontSize="14"/>
      <TextBlock x:Name="HintPlace" Foreground="{DynamicResource Soft}" FontSize="11" TextWrapping="Wrap" Margin="0,2,0,0"/>
    </StackPanel>
    <Button x:Name="Browse" Grid.Column="1" Content="Browse..." Height="30" VerticalAlignment="Center"/>
  </Grid>
</Border>
'@

# One app on the main screen: a dot for running, and buttons for just that app.
$TileXaml = @'
<Border xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Background="{DynamicResource ButtonBack}" Height="32" Margin="0,0,6,6" Padding="10,0,2,0">
  <DockPanel>
    <Ellipse x:Name="Dot" DockPanel.Dock="Left" Width="10" Height="10" Margin="0,0,9,0" VerticalAlignment="Center" Fill="{DynamicResource Thumb}"/>
    <Button x:Name="Stop" DockPanel.Dock="Right" Content="&#xE711;"/>
    <Button x:Name="Go" DockPanel.Dock="Right" Content="&#xE768;"/>
    <TextBlock x:Name="TileName" Foreground="{DynamicResource Text}" FontSize="13.5" VerticalAlignment="Center" TextTrimming="CharacterEllipsis"/>
  </DockPanel>
</Border>
'@

$script:Window = [System.Windows.Markup.XamlReader]::Parse($MainXaml)
$script:Ui = @{}
foreach ($name in @('TitleBar','MinButton','CloseButton','HomePage','Cards','VrCard','VrImage','VrSimName','VrDetail','VrBadge',
        'MonitorCard','MonitorImage','MonitorSimName','MonitorDetail','MonitorBadge','CloseCard','CloseImage','StatusText','Progress','LogBox',
        'Tools','SetupButton','ShortcutButton','CheckButton','SetupPage','SetupIntro','VrScreen','VrScale','VrSim','VrSimHint',
        'MonitorScreen','MonitorScale','MonitorSim','MonitorSimHint','AddButton','FindButton','AppScroll','AppList','SaveButton','CancelButton',
        'ProfilesButton','ProfilePage','ProfileList','ProfileDoneButton','HelpButton','FindPage','SearchHint','SearchBox','FindScroll','FindList','BackButton','OtherButton',
        'AdminPage','AdminTitle','AdminText','AdminFixNote','AdminLeaveButton','AdminCloseButton','AdminFixButton','AdminShowButton',
        'VrTitle','MonitorTitle','LogPanel','VrPanel','MonitorPanel','SearchPanel','AdminPanel','LightBox','MatchBox',
        'UpdateButton','UpdateBox','AppsTab','LogTab','StatusScroll','StatusList','StatusEmpty','Surface')) {
    $script:Ui[$name] = $script:Window.FindName($name)
}

# ---------------- fitting the screen ----------------

# The window is drawn for 880 x 700 and is never made larger. Where the screen has little
# room (a low resolution or a high Windows scaling) everything is drawn smaller by the same
# amount, so that nothing is cut off and there is still space around the window.
$DesignWidth = 880
$DesignHeight = 700
$ScreenShare = 0.9           # the most of the width or height the window may take
$script:FitStamp = $null

function Get-FitScale([double]$Width, [double]$Height) {
    $wide = $Width * $ScreenShare / $DesignWidth
    $high = $Height * $ScreenShare / $DesignHeight
    return [math]::Min(1.0, [math]::Min($wide, $high))
}

# Sizes the window for a work area of this size. Returns the scale used.
function Set-WindowSize([double]$Width, [double]$Height) {
    $scale = Get-FitScale $Width $Height
    $script:Ui.Surface.LayoutTransform = New-Object System.Windows.Media.ScaleTransform($scale, $scale)
    $script:Window.Width = [math]::Floor($DesignWidth * $scale)
    $script:Window.Height = [math]::Floor($DesignHeight * $scale)
    return $scale
}

function Get-WindowHandle { return (New-Object System.Windows.Interop.WindowInteropHelper($script:Window)).Handle }

# Main changes with the main screen's resolution, scaling or taskbar. Here changes when the
# window is on a screen with a different amount of room. The refresh rate moves nothing.
function Get-DisplayStamp {
    $now = [RaceDisplay]::Current()
    return @{
        Main = "$($now.dmPelsWidth),$($now.dmPelsHeight),$([System.Windows.SystemParameters]::WorkArea)"
        Here = "$([System.Windows.Forms.Screen]::FromHandle((Get-WindowHandle)).WorkingArea)"
    }
}

# Fits the window to the screen it is on. With -Center it is also centered there. Without,
# it stays where it is, and is only nudged back on screen if its size had to change.
function Set-WindowFit([switch]$Center) {
    $handle = Get-WindowHandle
    $source = [System.Windows.PresentationSource]::FromVisual($script:Window)
    if ($handle -eq [IntPtr]::Zero -or -not $source) { return }
    $dpi = $source.CompositionTarget.TransformToDevice.M11
    $area = [System.Windows.Forms.Screen]::FromHandle($handle).WorkingArea
    $left = $area.X / $dpi
    $top = $area.Y / $dpi
    $width = $area.Width / $dpi
    $height = $area.Height / $dpi
    $before = $script:Window.Width
    [void](Set-WindowSize $width $height)
    if ($Center) {
        $script:Window.Left = $left + ($width - $script:Window.Width) / 2
        $script:Window.Top = $top + ($height - $script:Window.Height) / 2
    } elseif ($script:Window.Width -ne $before) {
        $script:Window.Left = [math]::Max($left, [math]::Min($script:Window.Left, $left + $width - $script:Window.Width))
        $script:Window.Top = [math]::Max($top, [math]::Min($script:Window.Top, $top + $height - $script:Window.Height))
    }
    $script:FitStamp = Get-DisplayStamp
}

# Refits only after something has changed, so a window you moved stays where you put it.
function Update-WindowFit {
    if (-not $script:FitStamp -or $script:Window.WindowState -ne 'Normal') { return }
    # Not while the window is being dragged.
    if ([System.Windows.Forms.Control]::MouseButtons -ne [System.Windows.Forms.MouseButtons]::None) { return }
    $stamp = Get-DisplayStamp
    if ($stamp.Main -ne $script:FitStamp.Main) { Set-WindowFit -Center }
    elseif ($stamp.Here -ne $script:FitStamp.Here) { Set-WindowFit }
}

# The right size before the window first shows.
$space = [System.Windows.SystemParameters]::WorkArea
[void](Set-WindowSize $space.Width $space.Height)

function Get-Picture([string]$Name) {
    $file = Join-Path $PSScriptRoot "Icons\$Name"
    if (-not (Test-Path -LiteralPath $file)) { return $null }
    try {
        $picture = New-Object System.Windows.Media.Imaging.BitmapImage
        $picture.BeginInit()
        $picture.CacheOption = [System.Windows.Media.Imaging.BitmapCacheOption]::OnLoad
        $picture.UriSource = New-Object System.Uri($file)
        $picture.EndInit()
        return $picture
    } catch { return $null }
}

function Show-Note([string]$Text) {
    [void][System.Windows.MessageBox]::Show($script:Window, $Text, 'Race Mode')
}

# Runs a button's job, showing any error instead of closing the app.
function Invoke-Safely($Action) {
    try { & $Action } catch { Show-Note "Something went wrong. $($_.Exception.Message)" }
}

# ---------------- angled shapes ----------------

# The outline used all over the app: top left and bottom right corners cut off.
function Get-AngleShape([int]$Width, [int]$Height, [int]$Cut, [int]$Inset) {
    if ($Width -le (2 * $Cut) -or $Height -le $Cut) { return $null }
    $right = $Width - $Inset
    $bottom = $Height - $Inset
    return [System.Windows.Media.Geometry]::Parse("M $Cut,$Inset L $right,$Inset $right,$($Height - $Cut) $($Width - $Cut),$bottom $Inset,$bottom $Inset,$Cut Z")
}

# Redraws a button's outline (and a card's name plate) to fit its size.
function Update-Angle($Root) {
    $set = $Root.Tag
    $w = [int]$Root.ActualWidth
    $h = [int]$Root.ActualHeight
    $shape = Get-AngleShape $w $h $set.Cut 1
    if (-not $shape) { return }
    $set.Face.Data = $shape
    if ($set.Glow) { $set.Glow.Data = $shape }
    if ($set.Plate -and $h -gt $set.PlateHeight) {
        $top = $h - $set.PlateHeight
        $set.Plate.Data = [System.Windows.Media.Geometry]::Parse("M 1,$($top + 18) L $($w - 1),$top $($w - 1),$($h - $set.Cut) $($w - $set.Cut),$($h - 1) 1,$($h - 1) Z")
    }
}

function Enable-Angle($Button, [int]$Cut, [int]$PlateHeight = 0) {
    [void]$Button.ApplyTemplate()
    $root = $Button.Template.FindName('Root', $Button)
    if (-not $root) { return }
    $root.Tag = @{
        Cut = $Cut; PlateHeight = $PlateHeight
        Face = $Button.Template.FindName('Face', $Button)
        Glow = $Button.Template.FindName('Glow', $Button)
        Plate = $Button.Template.FindName('Plate', $Button)
    }
    $root.Add_SizeChanged({ param($source, $evt) try { Update-Angle $source } catch { } })
}

# The same cut corners for panels and list rows.
function Set-AngleClip($Element) {
    $Element.Add_SizeChanged({ param($source, $evt)
        try { $source.Clip = Get-AngleShape ([int]$source.ActualWidth) ([int]$source.ActualHeight) 12 0 } catch { } })
}

# ---------------- dark and light ----------------

$script:Look = @{ Light = $false; Match = $false }       # saved choice; dark unless changed
$script:ShownLook = @{ Light = $false; Match = $false }  # what Setup is previewing
$script:Theme = ''

# True when Windows is set to light colors for apps.
function Get-WindowsLight {
    try {
        $key = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize'
        return ((Get-ItemProperty -Path $key -Name AppsUseLightTheme).AppsUseLightTheme -eq 1)
    } catch { return $false }
}

function Set-Theme([string]$Name) {
    if ($script:Theme -eq $Name) { return }
    $colors = [System.Windows.Markup.XamlReader]::Parse($ThemeXaml[$Name])
    $script:Window.Resources.MergedDictionaries.Clear()
    $script:Window.Resources.MergedDictionaries.Add($colors)
    $suffix = ''
    if ($Name -eq 'Light') { $suffix = ' Light' }
    $script:Ui.VrImage.Source = Get-Picture "Card VR$suffix.png"
    $script:Ui.MonitorImage.Source = Get-Picture "Card Monitor$suffix.png"
    $script:Theme = $Name
}

function Update-Theme {
    $light = $script:ShownLook.Light
    if ($script:ShownLook.Match) { $light = Get-WindowsLight }
    if ($light) { Set-Theme 'Light' } else { Set-Theme 'Dark' }
}

# Shows the saved choice.
function Reset-Look {
    $script:ShownLook = @{ Light = $script:Look.Light; Match = $script:Look.Match }
    Update-Theme
}

# Reads only the color choice, so the window opens in the right colors.
function Read-Look {
    try {
        if (-not (Test-Path -LiteralPath $SettingsFile)) { return }
        $saved = Get-Content -LiteralPath $SettingsFile -Raw -Encoding UTF8 | ConvertFrom-Json
        $script:Look = @{ Light = [bool]$saved.look.light; Match = [bool]$saved.look.matchWindows }
    } catch { }
}

# The card for the last used mode is wider and lit up.
function Set-CardLook([string]$Name, [int]$Column, [bool]$On) {
    $card = $script:Ui["${Name}Card"]
    $card.Tag = $(if ($On) { 'On' } else { '' })
    $width = $(if ($On) { 1.5 } else { 1 })
    $script:Ui.Cards.ColumnDefinitions[$Column].Width = New-Object System.Windows.GridLength($width, [System.Windows.GridUnitType]::Star)
    $card.SetResourceReference([System.Windows.Controls.Control]::ForegroundProperty, $(if ($On) { 'Ink' } else { 'Text' }))
    $script:Ui["${Name}Detail"].SetResourceReference([System.Windows.Controls.TextBlock]::ForegroundProperty, $(if ($On) { 'PlateInk' } else { 'DetailText' }))
    $script:Ui["${Name}Title"].FontSize = $(if ($On) { 32 } else { 24 })
}

function Update-Cards {
    $last = Get-LastMode
    foreach ($pair in @(@{ Mode = 'VR'; Ui = 'Vr' }, @{ Mode = 'Monitor'; Ui = 'Monitor' })) {
        $want = $Screens[$pair.Mode]
        $text = 'Screen stays as it is'
        if ($want.Screen) {
            $w, $h, $hz = $want.Screen.Split(',')
            $text = "$w x $h  |  $hz Hz"
        } elseif ($want.Scale) { $text = "Scaling $($want.Scale)%" }
        if (-not $script:Configured) { $text = 'Run Setup first' }
        $script:Ui["$($pair.Ui)Detail"].Text = $text
        $sim = ''
        if ($script:Configured -and $want.Sim -and $Sims.Contains($want.Sim)) { $sim = $Sims[$want.Sim].Name }
        $script:Ui["$($pair.Ui)SimName"].Text = $sim
        $show = 'Hidden'
        if ($script:Configured -and $last -eq $pair.Mode) { $show = 'Visible' }
        $script:Ui["$($pair.Ui)Badge"].Visibility = $show
        $column = $(if ($pair.Mode -eq 'VR') { 0 } else { 1 })
        Set-CardLook $pair.Ui $column ($show -eq 'Visible')
    }
    try { Build-StatusList } catch { Write-Log "Could not show which apps are running: $($_.Exception.Message)" }
}

# ---------------- running apps ----------------

# 'Apps' or 'Log': what the lower half of the main screen shows.
function Set-HomeView([string]$Name) {
    $showApps = ($Name -eq 'Apps')
    $script:Ui.StatusScroll.Visibility = $(if ($showApps) { 'Visible' } else { 'Collapsed' })
    $script:Ui.LogBox.Visibility = $(if ($showApps) { 'Collapsed' } else { 'Visible' })
    $script:Ui.AppsTab.Tag = $(if ($showApps) { 'On' } else { '' })
    $script:Ui.LogTab.Tag = $(if ($showApps) { '' } else { 'On' })
    if (-not $showApps) {
        $script:Ui.LogBox.UpdateLayout()      # a box never shown yet cannot scroll until it is laid out
        $script:Ui.LogBox.ScrollToEnd()
    }
}

# Apps with every switch off (monitoring tools, by default) are not Race Mode's business.
function Get-StatusKeys {
    if (-not $script:Configured) { return }
    $script:AppOrder | Where-Object { $app = $Apps[$_]; $app.OnVR -or $app.OnMonitor -or $app.CloseSwitch -or $app.CloseAll }
}

function Build-StatusList {
    $script:Ui.StatusList.Children.Clear()
    foreach ($key in @(Get-StatusKeys)) {
        $app = $Apps[$key]
        $tile = [System.Windows.Markup.XamlReader]::Parse($TileXaml)
        $tile.Tag = @{ Key = $key; Names = @(Get-AppNames $app "$($app.Path)"); Running = $null }
        $tile.FindName('TileName').Text = $app.Label
        $tile.FindName('TileName').ToolTip = $app.Label
        foreach ($name in 'Go', 'Stop') {
            $button = $tile.FindName($name)
            $button.Style = $script:Window.FindResource('Chrome')
            $button.FontFamily = New-Object System.Windows.Media.FontFamily('Segoe MDL2 Assets')
            $button.FontSize = 11
            $button.Width = 28
            $button.Height = 26
            $button.Tag = $tile
        }
        $tile.FindName('Go').Add_Click({
            $info = $this.Tag.Tag
            $what = $(if ($info.Running) { 'Restart' } else { 'Start' })
            Invoke-Safely { Invoke-AppButton $info.Key $what }
        })
        $tile.FindName('Stop').Add_Click({ $info = $this.Tag.Tag; Invoke-Safely { Invoke-AppButton $info.Key 'Close' } })
        Set-AngleClip $tile
        [void]$script:Ui.StatusList.Children.Add($tile)
    }
    $script:Ui.StatusEmpty.Visibility = $(if ($script:Ui.StatusList.Children.Count) { 'Collapsed' } else { 'Visible' })
    Update-Status
}

# Reads the process list once, then lights the dot of each app that is in it.
function Update-Status {
    $tiles = @($script:Ui.StatusList.Children)
    if (-not $tiles.Count) { $script:Ui.AppsTab.Content = 'Apps'; return }
    $open = @(Get-Process | ForEach-Object { $_.ProcessName })
    $count = 0
    foreach ($tile in $tiles) {
        $info = $tile.Tag
        $running = $false
        foreach ($pattern in $info.Names) { if (@($open -like $pattern).Count) { $running = $true; break } }
        if ($running) { $count++ }
        if ($info.Running -eq $running -and $null -ne $info.Running) { continue }
        $info.Running = $running
        $tile.FindName('Dot').SetResourceReference([System.Windows.Shapes.Shape]::FillProperty, $(if ($running) { 'Lime' } else { 'Thumb' }))
        $tile.FindName('TileName').Opacity = $(if ($running) { 1 } else { 0.65 })
        $go = $tile.FindName('Go')
        $go.Content = [string][char]$(if ($running) { 0xE72C } else { 0xE768 })
        $go.ToolTip = $(if ($running) { 'Restart this app' } else { 'Start this app' })
        $stop = $tile.FindName('Stop')
        $stop.ToolTip = 'Close this app'
        $stop.Visibility = $(if ($running) { 'Visible' } else { 'Hidden' })
    }
    $script:Ui.AppsTab.Content = "Apps  $count/$($tiles.Count)"
}

function Invoke-AppButton([string]$AppKey, [string]$AppWhat) {
    $doing = @{ Start = 'Starting'; Restart = 'Restarting'; Close = 'Closing' }[$AppWhat]
    Invoke-Locked { Invoke-SingleApp $AppKey $AppWhat } "$doing $($Apps[$AppKey].Label)..."
}

$script:Busy = $false

# Runs one job at a time, also across two Race Mode windows.
function Invoke-Locked($Action, [string]$Doing) {
    if ($script:Busy) { return }
    $script:Busy = $true
    $script:Problems = 0
    $script:AdminBlocked = @()
    $script:Ui.Cards.IsEnabled = $false
    $script:Ui.Tools.IsEnabled = $false
    $script:Ui.StatusList.IsEnabled = $false
    $script:Ui.StatusText.Text = $Doing
    $script:Ui.Progress.Visibility = 'Visible'
    $lock = New-Object System.Threading.Mutex($false, 'RaceModeBusy')
    $owned = $false
    try {
        try { $owned = $lock.WaitOne(0) } catch [System.Threading.AbandonedMutexException] { $owned = $true }
        if ($owned) { & $Action } else { Write-Problem 'Race Mode is already working in another window. Nothing was changed.' }
    } catch {
        Write-Problem "ERROR: $($_.Exception.Message)"
    } finally {
        if ($owned) { $lock.ReleaseMutex() }
        $lock.Dispose()
        $script:Busy = $false
        $script:Ui.Cards.IsEnabled = $true
        $script:Ui.Tools.IsEnabled = $true
        $script:Ui.StatusList.IsEnabled = $true
        $script:Ui.Progress.Visibility = 'Hidden'
        if ($script:Problems) { $script:Ui.StatusText.Text = 'Something needs a look. See below.'; Set-HomeView 'Log' }
        else { $script:Ui.StatusText.Text = 'Done' }
        Update-Cards
        if ($script:AdminBlocked.Count) { Invoke-Safely { Open-AdminPage } }
    }
}

# ---------------- Administrator help box ----------------

# The program files of the apps the box is about.
function Get-AdminFiles {
    foreach ($key in @($script:AdminBlocked)) {
        $file = Find-AppTarget $Apps[$key]
        if ($file -like '*.exe') { $file }
    }
}

function Open-AdminPage {
    $keys = @($script:AdminBlocked)
    if (-not $keys.Count) { return }
    $names = @($keys | ForEach-Object { $Apps[$_].Label }) -join ' and '
    $verb = 'is'
    if ($keys.Count -gt 1) { $verb = 'are' }
    $script:Ui.AdminTitle.Text = "$names $verb running as administrator"
    $script:Ui.AdminText.Text = Get-AdminHelp $keys
    $files = @(Get-AdminFiles)
    $flags = @($files | ForEach-Object { Get-AdminFlags $_ })
    $show = 'Collapsed'
    if ($flags.Count) { $show = 'Visible' }
    $script:Ui.AdminFixButton.Visibility = $show
    $script:Ui.AdminFixNote.Visibility = $show
    $script:Ui.AdminFixNote.Text = 'Windows is set to run this as administrator. Fix it for me turns that setting off (Windows may ask permission once).'
    $show = 'Collapsed'
    if ($files.Count) { $show = 'Visible' }
    $script:Ui.AdminShowButton.Visibility = $show
    $script:Ui.AdminLeaveButton.Visibility = 'Visible'
    $script:Ui.HomePage.Visibility = 'Collapsed'
    $script:Ui.AdminPage.Visibility = 'Visible'
}

function Close-AdminPage {
    $script:Ui.AdminPage.Visibility = 'Collapsed'
    $script:Ui.HomePage.Visibility = 'Visible'
}

function Skip-AdminFix {
    Set-LeftAdmin $script:AdminBlocked
    $names = @($script:AdminBlocked | ForEach-Object { $Apps[$_].Label }) -join ' and '
    Write-Log "Left as it is. Close $names yourself when you need to."
    $script:Ui.StatusText.Text = 'Done'
    Close-AdminPage
}

function Repair-AdminApps {
    $files = @(Get-AdminFiles)
    foreach ($flag in @($files | ForEach-Object { Get-AdminFlags $_ })) {
        try { Remove-AdminFlag $flag }
        catch { Write-Log "Could not change the setting: $($_.Exception.Message)" }
    }
    if (@($files | ForEach-Object { Get-AdminFlags $_ }).Count) {
        $script:Ui.AdminFixNote.Text = 'The setting was not changed. Press Fix it for me to try again, or follow the steps above.'
        return
    }
    $script:Ui.AdminFixButton.Visibility = 'Collapsed'
    $script:Ui.AdminLeaveButton.Visibility = 'Collapsed'
    $script:Ui.AdminFixNote.Text = 'Done: the Windows setting is off. Now exit the app once from its icon near the clock, then open it again. If it still runs as administrator, turn that off in its own settings too.'
    Write-Log 'The "run as administrator" Windows setting is now off.'
}

# ---------------- Setup page ----------------

# Fills a drop-down. $Values runs alongside $Labels and is kept in the drop-down's Tag.
function Set-Choices($Box, $Labels, $Values, [string]$Selected, [string]$UnknownLabel) {
    $Labels = @($Labels)
    $Values = @($Values)
    if ($Values -notcontains $Selected) {
        $Labels += $UnknownLabel
        $Values += $Selected
    }
    $Box.Items.Clear()
    foreach ($label in $Labels) { [void]$Box.Items.Add([string]$label) }
    $Box.Tag = $Values
    $Box.SelectedIndex = [Array]::IndexOf([string[]]$Values, $Selected)
}

function Get-Choice($Box) {
    if ($Box.SelectedIndex -lt 0) { return '' }
    return "$(@($Box.Tag)[$Box.SelectedIndex])"
}

function Add-AppRow([string]$Key, $App) {
    $row = [System.Windows.Markup.XamlReader]::Parse($RowXaml)
    $row.Tag = @{
        Key = $Key; Path = $App.Path; Folder = $App.Folder; Url = $App.Url; Custom = [bool]$App.Custom
        Names = @(@($App.Processes) + @($App.CloseAlso) | Where-Object { $_ })
    }
    $box = $row.FindName('AppName')
    $box.Text = $App.Label
    if ($App.Path) { $box.ToolTip = [string]$App.Path }
    if (Test-StorePath $App.Path) { $box.ToolTip = 'Microsoft Store app' }
    if (-not $App.Custom) { $box.IsReadOnly = $true; $box.IsTabStop = $false }
    if (-not $App.Url -and -not (Resolve-AppPath $App.Path)) {
        $box.Foreground = [System.Windows.Media.Brushes]::OrangeRed
        $box.ToolTip = 'Not found on this PC. Remove it, then add it again with Add app.'
    }
    $row.FindName('Vr').IsChecked = [bool]$App.OnVR
    $row.FindName('Monitor').IsChecked = [bool]$App.OnMonitor
    $row.FindName('Switch').IsChecked = [bool]$App.CloseSwitch
    $row.FindName('All').IsChecked = [bool]$App.CloseAll
    $row.FindName('Min').IsChecked = [bool]$App.Minimized
    $remove = $row.FindName('Remove')
    $remove.Style = $script:Window.FindResource('Chrome')
    Set-AngleClip $row
    $remove.Tag = $row
    $remove.Add_Click({ $script:Ui.AppList.Children.Remove($this.Tag); Invoke-Safely { Update-SetupHints } })
    foreach ($column in 'Vr', 'Monitor') { $row.FindName($column).Add_Click({ Invoke-Safely { Update-SetupHints } }) }
    [void]$script:Ui.AppList.Children.Add($row)
    Update-SetupHints
}

# The line under a Sim choice: says which of your apps it will actually set.
function Get-SimHint([string]$SimId, [string]$Column) {
    if (-not $SimId -or -not $Sims.Contains($SimId)) { return 'Starts CrewChief and SimHub ready for this sim' }
    $on = @($script:Ui.AppList.Children | Where-Object { $_.FindName($Column).IsChecked } | ForEach-Object { $_.Tag.Key })
    $chief = [bool]$Sims[$SimId].Chief
    $sets = @()
    if ($chief -and $on -contains 'Chief') { $sets += 'CrewChief' }
    if ($on -contains 'SimHub') { $sets += 'SimHub' }
    if (-not $chief) {
        if ($sets.Count) { return 'Sets SimHub (CrewChief has no setting for it)' }
        return 'Needs SimHub switched on below'
    }
    if ($sets.Count) { return "Sets $($sets -join ' and ')" }
    return 'Switch on CrewChief or SimHub below'
}

# The profile fields that belong to apps in the list.
function Get-ListedFields {
    $listed = Get-ListedKeys
    return @($ProfileFields.Keys | Where-Object { $listed -contains $ProfileFields[$_].App })
}

function Update-SetupHints {
    foreach ($prefix in 'Vr', 'Monitor') {
        $script:Ui["${prefix}SimHint"].Text = Get-SimHint (Get-Choice $script:Ui["${prefix}Sim"]) $prefix
    }
    $show = 'Collapsed'
    if (@(Get-ListedFields).Count) { $show = 'Visible' }
    $script:Ui.ProfilesButton.Visibility = $show
}

# ---------------- App profiles page ----------------

$script:Draft = @{ VR = @{}; Monitor = @{} }   # profile entries while Setup is open

function Open-ProfilePage {
    $script:Ui.ProfileList.Children.Clear()
    $names = @{}
    foreach ($row in $script:Ui.AppList.Children) { $names[$row.Tag.Key] = $row.FindName('AppName').Text }
    foreach ($id in @(Get-ListedFields)) {
        $field = $ProfileFields[$id]
        $row = [System.Windows.Markup.XamlReader]::Parse($FieldXaml)
        $row.Tag = $id
        $row.FindName('FieldApp').Text = [string]$names[$field.App]
        $row.FindName('FieldName').Text = $field.Label
        foreach ($pair in @(@{ Mode = 'VR'; Ui = 'Vr' }, @{ Mode = 'Monitor'; Ui = 'Monitor' })) {
            $value = "$($script:Draft[$pair.Mode][$id])"
            if ($field.Choices) {
                $box = $row.FindName("$($pair.Ui)Pick")
                $values = @('') + @($field.Choices)
                $labels = @('Leave as it is') + @($field.Choices | ForEach-Object { "Profile $_" })
                Set-Choices $box $labels $values $value $value
                $box.Visibility = 'Visible'
                $row.FindName("$($pair.Ui)Frame").Visibility = 'Collapsed'
            } else {
                $row.FindName("$($pair.Ui)Text").Text = $value
            }
        }
        Set-AngleClip $row
        [void]$script:Ui.ProfileList.Children.Add($row)
    }
    $script:Ui.SetupPage.Visibility = 'Collapsed'
    $script:Ui.ProfilePage.Visibility = 'Visible'
}

function Close-ProfilePage {
    foreach ($row in $script:Ui.ProfileList.Children) {
        $id = "$($row.Tag)"
        foreach ($pair in @(@{ Mode = 'VR'; Ui = 'Vr' }, @{ Mode = 'Monitor'; Ui = 'Monitor' })) {
            if ($ProfileFields[$id].Choices) { $typed = Get-Choice $row.FindName("$($pair.Ui)Pick") }
            else { $typed = $row.FindName("$($pair.Ui)Text").Text }
            $script:Draft[$pair.Mode][$id] = Format-ProfileValue $id $typed
        }
    }
    $script:Ui.ProfilePage.Visibility = 'Collapsed'
    $script:Ui.SetupPage.Visibility = 'Visible'
}

# One line of text for a set of profile entries, to tell whether anything changed.
function Format-ProfileSet($Set) { return (@($ProfileFields.Keys | ForEach-Object { "$($Set[$_])" }) -join '|') }

function Open-Setup {
    $labels = @('Leave as it is')
    $values = @('')
    $screenList = [RaceDisplay]::Modes() | Sort-Object -Descending -Property @{ Expression = { [int]$_.Split(',')[0] } },
        @{ Expression = { [int]$_.Split(',')[1] } }, @{ Expression = { [int]$_.Split(',')[2] } }
    foreach ($item in $screenList) { $labels += (Format-Screen $item); $values += $item }
    $scaleValues = @('','100','125','150','175','200','225','250','300','350')
    $scaleLabels = @('Leave as it is') + @($scaleValues | Where-Object { $_ } | ForEach-Object { "$_%" })

    $simLabels = @('Leave as it is') + @($Sims.Keys | ForEach-Object { $Sims[$_].Name })
    $simValues = @('') + @($Sims.Keys)
    $script:Ui.AppList.Children.Clear()

    foreach ($pair in @(@{ Mode = 'VR'; Ui = 'Vr' }, @{ Mode = 'Monitor'; Ui = 'Monitor' })) {
        $want = $Screens[$pair.Mode]
        $script:Draft[$pair.Mode] = @{}
        foreach ($id in @($want.Profiles.Keys)) { $script:Draft[$pair.Mode][$id] = $want.Profiles[$id] }
        $other = 'Leave as it is'
        if ($want.Screen) { $other = Format-Screen $want.Screen }
        Set-Choices $script:Ui["$($pair.Ui)Screen"] $labels $values $want.Screen $other
        Set-Choices $script:Ui["$($pair.Ui)Scale"] $scaleLabels $scaleValues $want.Scale "$($want.Scale)%"
        Set-Choices $script:Ui["$($pair.Ui)Sim"] $simLabels $simValues $want.Sim $want.Sim
    }

    foreach ($key in $script:AppOrder) { Add-AppRow $key $Apps[$key] }
    Update-SetupHints

    Reset-Look
    $script:Ui.LightBox.IsChecked = $script:Look.Light
    $script:Ui.MatchBox.IsChecked = $script:Look.Match
    $script:Ui.LightBox.IsEnabled = -not $script:Look.Match
    $script:Ui.UpdateBox.IsChecked = $script:CheckUpdates

    if ($script:Configured) {
        $script:Ui.SetupIntro.Text = 'Change anything below, then press Save.'
    } else {
        $script:Ui.SetupIntro.Text = 'Welcome! Pick your screen settings and sim for each mode and check the apps found on this PC. Missing one? Press Can''t find one? or Add app. If VR changes your screen, set Monitor to your normal setting. Nothing is changed until you press Save and choose a mode.'
    }
    $script:Ui.HomePage.Visibility = 'Collapsed'
    $script:Ui.SetupPage.Visibility = 'Visible'
}

function Close-Setup {
    Reset-Look          # Cancel drops a color choice that was only previewed
    $script:Ui.SetupPage.Visibility = 'Collapsed'
    $script:Ui.HomePage.Visibility = 'Visible'
    Update-Cards
}

# The row that already covers a program, if any.
function Find-ListedRow([string]$Path) {
    $name = Get-ExeName $Path
    foreach ($row in $script:Ui.AppList.Children) {
        $info = $row.Tag
        if (Test-NameMatch $name $info.Names) { return $row }
        if ($info.Folder -and $Path -notlike '*\steamapps\*' -and
            $Path.StartsWith($info.Folder.TrimEnd('\') + '\', [StringComparison]::OrdinalIgnoreCase)) { return $row }
    }
    return $null
}

function Get-ListedKeys { return @($script:Ui.AppList.Children | ForEach-Object { $_.Tag.Key }) }

function Close-FindPage {
    $script:Ui.FindPage.Visibility = 'Collapsed'
    $script:Ui.SetupPage.Visibility = 'Visible'
}

# Lists the known apps that are not in Setup yet, with where each one usually is.
function Open-FindPage {
    $script:Ui.FindList.Children.Clear()
    $listed = Get-ListedKeys
    $keys = @($Catalog.Keys | Where-Object { $Catalog[$_].Exe -and $listed -notcontains $_ } | Sort-Object { $Catalog[$_].Label })
    foreach ($key in $keys) {
        $known = $Catalog[$key]
        $row = [System.Windows.Markup.XamlReader]::Parse($HintXaml)
        $row.Tag = "$($known.Label) $key"
        $row.FindName('HintName').Text = $known.Label
        $text = "Usually: $(Get-UsualPlace $key)"
        $file = @($known.Exe | Where-Object { $_ -notlike '*`**' }) | Select-Object -First 1
        if ($file) { $text += "`nLook for: $file" }
        $row.FindName('HintPlace').Text = $text
        $browse = $row.FindName('Browse')
        $browse.Style = $script:Window.FindResource('Pill')
        Enable-Angle $browse 8
        Set-AngleClip $row
        $browse.Tag = $key
        $browse.Add_Click({ $chosen = $this.Tag; Invoke-Safely { Select-NewApp $chosen } })
        [void]$script:Ui.FindList.Children.Add($row)
    }
    $script:Ui.SearchBox.Text = ''
    $script:Ui.FindScroll.ScrollToTop()
    $script:Ui.SetupPage.Visibility = 'Collapsed'
    $script:Ui.FindPage.Visibility = 'Visible'
    [void]$script:Ui.SearchBox.Focus()
}

function Search-FindPage {
    $text = $script:Ui.SearchBox.Text.Trim()
    $script:Ui.SearchHint.Visibility = $(if ($script:Ui.SearchBox.Text) { 'Hidden' } else { 'Visible' })
    foreach ($row in $script:Ui.FindList.Children) {
        $match = (-not $text) -or ("$($row.Tag)".IndexOf($text, [StringComparison]::OrdinalIgnoreCase) -ge 0)
        $row.Visibility = $(if ($match) { 'Visible' } else { 'Collapsed' })
    }
}

# $Key is set when the app was picked on the "Can't find one?" screen.
function Select-NewApp([string]$Key) {
    $pick = New-Object Microsoft.Win32.OpenFileDialog
    $pick.Title = 'Pick the app, or its desktop shortcut'
    $pick.Filter = 'Programs and shortcuts|*.exe;*.lnk'
    if ($Key) {
        $pick.Title = "Pick $($Catalog[$Key].Label), or its desktop shortcut"
        $pick.InitialDirectory = Get-BrowseFolder $Key
    }
    if ($pick.ShowDialog($script:Window) -ne $true) { return }
    $path = $pick.FileName      # a shortcut comes back as the program it points to
    $problem = Get-PickProblem $path
    if ($problem) { Show-Note $problem; return }

    $row = Find-ListedRow $path
    if ($row) {
        $row.BringIntoView()
        Show-Note "That is already in the list as $($row.FindName('AppName').Text)."
        return
    }

    $name = Get-ExeName $path
    $found = $Key
    if (-not $found) {
        $found = $Catalog.Keys |
            Where-Object { (Test-NameMatch $name $Catalog[$_].Processes) -and (-not $Catalog[$_].Must -or $path -match $Catalog[$_].Must) } |
            Select-Object -First 1
    }
    if ($found -and (Get-ListedKeys) -notcontains $found) {
        $Key = $found
        $entry = New-AppEntry $Key $path
    } else {
        $label = $name
        try {
            $about = [System.Diagnostics.FileVersionInfo]::GetVersionInfo($path).FileDescription
            if ($about -and $about.Trim()) { $label = $about.Trim() }
        } catch { }
        $Key = 'my_' + [guid]::NewGuid().ToString('N').Substring(0, 8)
        $entry = New-CustomEntry $label $path
    }
    Add-AppRow $Key $entry
    Close-FindPage
    $script:Ui.AppScroll.ScrollToEnd()
}

function Add-FoundApps {
    $script:Window.Cursor = [System.Windows.Input.Cursors]::Wait
    $script:Ui.SetupPage.IsEnabled = $false   # no clicks while searching
    $added = @()
    try {
        Update-Ui
        Reset-Search
        $listed = Get-ListedKeys
        foreach ($key in $Catalog.Keys) {
            if ($listed -contains $key) { continue }
            try {
                $entry = Find-KnownApp $key
                if ($entry) { Add-AppRow $key $entry; $added += $entry.Label }
            } catch { Write-Log "Could not look for $($Catalog[$key].Label): $($_.Exception.Message)" }
            Update-Ui
        }
    } finally {
        $script:Ui.SetupPage.IsEnabled = $true
        $script:Window.Cursor = $null
    }
    if ($added.Count) { $script:Ui.AppScroll.ScrollToEnd(); Show-Note "Added: $($added -join ', ')" }
    else { Show-Note 'No other known apps found. If one is missing, press Can''t find one?' }
}

function Save-Setup {
    $rows = @()
    foreach ($row in $script:Ui.AppList.Children) {
        $info = $row.Tag
        $label = $row.FindName('AppName').Text.Trim()
        if (-not $label) { $label = Get-ExeName $info.Path }
        $vr = [bool]$row.FindName('Vr').IsChecked
        $monitor = [bool]$row.FindName('Monitor').IsChecked
        if (($vr -or $monitor) -and -not $info.Url -and -not $info.Path) {
            Show-Note "Race Mode cannot find $label. Remove it, then add it again with Add app."
            return
        }
        $rows += [ordered]@{
            key = "$($info.Key)"; label = "$label"; path = "$($info.Path)"; custom = [bool]$info.Custom
            vr = $vr; monitor = $monitor
            closeOnSwitch = [bool]$row.FindName('Switch').IsChecked; closeAll = [bool]$row.FindName('All').IsChecked
            startMinimized = [bool]$row.FindName('Min').IsChecked
        }
    }
    $modes = [ordered]@{}
    foreach ($pair in @(@{ Mode = 'VR'; Ui = 'Vr' }, @{ Mode = 'Monitor'; Ui = 'Monitor' })) {
        $modes[$pair.Mode] = [ordered]@{
            screen = Get-Choice $script:Ui["$($pair.Ui)Screen"]
            scale  = Get-Choice $script:Ui["$($pair.Ui)Scale"]
            sim    = Get-Choice $script:Ui["$($pair.Ui)Sim"]
            profiles = [ordered]@{}
        }
        foreach ($id in $ProfileFields.Keys) {
            $value = "$($script:Draft[$pair.Mode][$id])"
            if ($value) { $modes[$pair.Mode].profiles[$id] = $value }
        }
    }
    $last = Get-LastMode
    $changed = $false
    if ($ModeNames -contains $last) {
        $old = $Screens[$last]
        $new = $modes[$last]
        $changed = ($old.Screen -ne $new.screen -or $old.Scale -ne $new.scale -or $old.Sim -ne $new.sim -or
            (Format-ProfileSet $old.Profiles) -ne (Format-ProfileSet $new.profiles))
    }
    $look = [ordered]@{ light = [bool]$script:Ui.LightBox.IsChecked; matchWindows = [bool]$script:Ui.MatchBox.IsChecked }
    Save-Settings ([ordered]@{ version = 3; modes = $modes; apps = @($rows); look = $look; checkUpdates = [bool]$script:Ui.UpdateBox.IsChecked })
    Clear-LeftAdmin
    if ($changed) { Set-LastMode '' }
    Import-Settings
    Close-Setup
    $script:Ui.StatusText.Text = 'Setup saved. Pick a mode.'
    Write-Log 'Setup saved.'
    if (-not $script:CheckUpdates) {
        $script:Update = $null
        $script:Ui.UpdateButton.Visibility = 'Collapsed'
    } elseif (-not $NoShow) { Start-UpdateCheck }
}

# ---------------- wiring ----------------

$script:Ui.CloseImage.Source = Get-Picture 'Card Close All.png'
Read-Look
Reset-Look          # also loads the VR and Monitor pictures

foreach ($name in 'VrCard', 'MonitorCard') { Enable-Angle $script:Ui[$name] 30 108 }
Enable-Angle $script:Ui.CloseCard 30 108
foreach ($name in 'SetupButton', 'ShortcutButton', 'CheckButton', 'SaveButton', 'CancelButton', 'AddButton', 'FindButton',
        'HelpButton', 'ProfilesButton', 'ProfileDoneButton', 'AdminLeaveButton', 'AdminCloseButton', 'AdminFixButton',
        'AdminShowButton', 'BackButton', 'OtherButton') { Enable-Angle $script:Ui[$name] 10 }
foreach ($name in 'UpdateButton', 'AppsTab', 'LogTab') { Enable-Angle $script:Ui[$name] 7 }
foreach ($name in 'LogPanel', 'VrPanel', 'MonitorPanel', 'SearchPanel', 'AdminPanel') { Set-AngleClip $script:Ui[$name] }

foreach ($name in 'LightBox', 'MatchBox') {
    $script:Ui[$name].Add_Click({ Invoke-Safely {
        $script:ShownLook = @{ Light = [bool]$script:Ui.LightBox.IsChecked; Match = [bool]$script:Ui.MatchBox.IsChecked }
        $script:Ui.LightBox.IsEnabled = -not $script:ShownLook.Match
        Update-Theme
    } })
}

# With Match Windows on, follow a change made while Race Mode is open.
$script:ThemeTimer = New-Object System.Windows.Threading.DispatcherTimer
$script:ThemeTimer.Interval = [TimeSpan]::FromSeconds(2)
$script:ThemeTimer.Add_Tick({
    try { if ($script:ShownLook.Match) { Update-Theme } } catch { }
    try { Update-WindowFit } catch { }
})
# Keeps the running dots current while the main screen is showing.
$script:StatusTimer = New-Object System.Windows.Threading.DispatcherTimer
$script:StatusTimer.Interval = [TimeSpan]::FromSeconds(2)
$script:StatusTimer.Add_Tick({ try {
    if ($script:Window.WindowState -ne 'Minimized' -and $script:Ui.HomePage.Visibility -eq 'Visible') { Update-Status }
} catch { } })
$script:MinTimer = New-Object System.Windows.Threading.DispatcherTimer
$script:MinTimer.Interval = [TimeSpan]::FromMilliseconds(400)
$script:MinTimer.Add_Tick({ try { Update-MinimizeWatch } catch { } })
$script:UpdateTimer = New-Object System.Windows.Threading.DispatcherTimer
$script:UpdateTimer.Interval = [TimeSpan]::FromMilliseconds(500)
$script:UpdateTimer.Add_Tick({ try { Complete-UpdateCheck } catch { $script:UpdateTimer.Stop() } })
$script:Window.Add_Closed({ foreach ($timer in $script:ThemeTimer, $script:StatusTimer, $script:MinTimer, $script:UpdateTimer) { $timer.Stop() } })
$windowIcon = Get-Picture 'Race Mode.png'
if ($windowIcon) { $script:Window.Icon = $windowIcon }

$script:Ui.TitleBar.Add_MouseLeftButtonDown({ try { $script:Window.DragMove() } catch { } })
$script:Ui.MinButton.Add_Click({ $script:Window.WindowState = 'Minimized' })
$script:Ui.CloseButton.Add_Click({ $script:Window.Close() })
$script:Ui.VrCard.Add_Click({ Invoke-Safely { if ($script:Configured) { Invoke-Locked { Invoke-RigMode 'VR' } 'Switching to VR...' } else { Open-Setup } } })
$script:Ui.MonitorCard.Add_Click({ Invoke-Safely { if ($script:Configured) { Invoke-Locked { Invoke-RigMode 'Monitor' } 'Switching to Monitor...' } else { Open-Setup } } })
$script:Ui.CloseCard.Add_Click({ Invoke-Safely { if ($script:Configured) { Invoke-Locked { Invoke-CloseAll } 'Closing apps...' } else { Open-Setup } } })
$script:Ui.CheckButton.Add_Click({ Invoke-Safely { Set-HomeView 'Log'; Invoke-Locked { Invoke-Check } 'Checking...' } })
$script:Ui.ShortcutButton.Add_Click({ Invoke-Safely { Set-HomeView 'Log'; Invoke-Locked { New-DesktopShortcut } 'Creating shortcuts...' } })
$script:Ui.SetupButton.Add_Click({ Invoke-Safely { Open-Setup } })
$script:Ui.CancelButton.Add_Click({ Invoke-Safely { Close-Setup } })
$script:Ui.SaveButton.Add_Click({ Invoke-Safely { Save-Setup } })
$script:Ui.AddButton.Add_Click({ Invoke-Safely { Select-NewApp } })
$script:Ui.FindButton.Add_Click({ Invoke-Safely { Add-FoundApps } })
$script:Ui.HelpButton.Add_Click({ Invoke-Safely { Open-FindPage } })
$script:Ui.ProfilesButton.Add_Click({ Invoke-Safely { Open-ProfilePage } })
$script:Ui.AdminLeaveButton.Add_Click({ Invoke-Safely { Skip-AdminFix } })
$script:Ui.AdminCloseButton.Add_Click({ Invoke-Safely { Close-AdminPage } })
$script:Ui.AdminFixButton.Add_Click({ Invoke-Safely { Repair-AdminApps } })
$script:Ui.AdminShowButton.Add_Click({ Invoke-Safely {
    $file = @(Get-AdminFiles)[0]
    if ($file) { Start-Process -FilePath 'explorer.exe' -ArgumentList "/select,`"$file`"" }
} })
$script:Ui.ProfileDoneButton.Add_Click({ Invoke-Safely { Close-ProfilePage } })
$script:Ui.VrSim.Add_SelectionChanged({ Invoke-Safely { Update-SetupHints } })
$script:Ui.MonitorSim.Add_SelectionChanged({ Invoke-Safely { Update-SetupHints } })
$script:Ui.BackButton.Add_Click({ Invoke-Safely { Close-FindPage } })
$script:Ui.OtherButton.Add_Click({ Invoke-Safely { Select-NewApp } })
$script:Ui.SearchBox.Add_TextChanged({ Invoke-Safely { Search-FindPage } })
$script:Ui.AppsTab.Add_Click({ Invoke-Safely { Set-HomeView 'Apps'; Update-Status } })
$script:Ui.LogTab.Add_Click({ Invoke-Safely { Set-HomeView 'Log' } })
$script:Ui.UpdateButton.Add_Click({ Invoke-Safely { if ($script:Update) { Start-Process -FilePath $script:Update.Link } } })

# Ignore a close request while a mode is still being set up.
$script:Window.Add_Closing({ param($source, $evt) if ($script:Busy) { $evt.Cancel = $true } })

Clear-Settings
$script:Started = $false
$script:Window.Add_ContentRendered({
    if ($script:Started) { return }
    $script:Started = $true
    [void]$script:Window.Activate()
    try { Set-WindowFit -Center } catch { }      # the screen it opened on may differ from the main one
    Invoke-Safely {
        $script:Ui.StatusText.Text = 'Looking for your apps on every drive...'
        $script:Ui.HomePage.IsEnabled = $false   # no clicks until the apps are known
        Update-Ui
        try { Initialize-SettingsFolder; Import-Settings } finally { $script:Ui.HomePage.IsEnabled = $true }
        Reset-Look
        $script:ThemeTimer.Start()
        $script:StatusTimer.Start()
        if ($script:Ui.LogBox.Text) { Set-HomeView 'Log' }     # something needed saying while loading
        Start-UpdateCheck
        $script:Ui.StatusText.Text = 'Pick a mode'

        Update-Cards
        if (-not $script:Configured) { Open-Setup; return }
        if ($Run -eq 'VR' -or $Run -eq 'Monitor') {
            Invoke-Locked { Invoke-RigMode $Run } "Switching to $Run..."
        } elseif ($Run -eq 'Close') {
            Invoke-Locked { Invoke-CloseAll } 'Closing apps...'
        } else { return }
        # Started from a desktop shortcut: close the window if everything worked.
        if (-not $script:Problems) {
            Wait-Seconds 3
            if (Test-NewNotice) { $script:Ui.StatusText.Text = 'New version available. See the top of the window.' }
            else { $script:Window.Close() }
        }
    }
})

if (-not $NoShow) {
    [void]$script:Window.ShowDialog()
    Complete-MinimizeWatch
}
