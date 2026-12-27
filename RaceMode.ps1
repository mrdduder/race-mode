# Race Mode 4.8.3 - one click switches between VR and monitor sim racing.
# It closes your racing apps, sets your screen, and opens everything again.
#
# Nothing in this file needs editing. Use the Setup button in the app.
# Your settings are kept in the Settings folder next to this file.
#
# -Run VR, Monitor, Screen or Close does that action straight away (used by the desktop shortcuts).
# -NoShow loads everything without opening the window (used by the self-test).
# -StyleName picks a style from the Styles folder instead of the saved one (used by the self-test).
# -Restyled is passed when Race Mode reopens itself after a new style is picked.
# -Updated is passed by the installer when it opens Race Mode again after an update.
param([string]$Run = '', [switch]$NoShow, [string]$StyleName = '', [switch]$Restyled, [switch]$Updated)

$ErrorActionPreference = 'Stop'

# Compared with the newest release on GitHub. Releases are tagged like v4.0 or v4.1.
$AppVersion = '4.8.3'
$AppRepo = 'mrdduder/race-mode'

# The program the installer puts here, which runs this script. The zip version does not have it.
$AppExe = [System.IO.Path]::Combine($PSScriptRoot, 'RaceMode.exe')
$AppScript = $PSCommandPath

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

// Turns screens on and off and moves windows between them, using the same Windows calls
// as Settings > Display (QueryDisplayConfig and SetDisplayConfig).
public static class RaceScreens
{
    public class Screen
    {
        public string Id = "";
        public string Name = "";
        public bool Active;
        public bool Main;
        public bool Shared;     // duplicated with another screen
        public int X, Y, Width, Height;
    }

    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
    public struct TargetName
    {
        public int type; public uint size; public uint adapterLow; public int adapterHigh; public uint id;
        public uint flags; public uint outputTechnology; public ushort maker; public ushort product; public uint connector;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 64)] public string friendly;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 128)] public string path;
    }

    [StructLayout(LayoutKind.Sequential)]
    public struct Rect { public int Left, Top, Right, Bottom; }
    [StructLayout(LayoutKind.Sequential)]
    public struct Point { public int X, Y; }
    [StructLayout(LayoutKind.Sequential)]
    public struct MonitorInfo { public int size; public Rect monitor; public Rect work; public uint flags; }

    [DllImport("user32.dll")]
    static extern int GetDisplayConfigBufferSizes(uint flags, out uint paths, out uint modes);
    [DllImport("user32.dll")]
    static extern int QueryDisplayConfig(uint flags, ref uint paths, [In, Out] byte[] pathArray, ref uint modes, [In, Out] byte[] modeArray, IntPtr topology);
    [DllImport("user32.dll")]
    static extern int SetDisplayConfig(uint paths, byte[] pathArray, uint modes, byte[] modeArray, uint flags);
    [DllImport("user32.dll", EntryPoint = "DisplayConfigGetDeviceInfo", CharSet = CharSet.Unicode)]
    static extern int GetTargetName(ref TargetName info);

    [DllImport("user32.dll")]
    static extern bool GetWindowRect(IntPtr window, out Rect rect);
    [DllImport("user32.dll")]
    static extern bool SetWindowPos(IntPtr window, IntPtr after, int x, int y, int width, int height, uint flags);
    [DllImport("user32.dll")]
    static extern bool ShowWindowAsync(IntPtr window, int command);
    [DllImport("user32.dll")]
    static extern bool IsZoomed(IntPtr window);
    [DllImport("user32.dll")]
    static extern IntPtr MonitorFromWindow(IntPtr window, uint flags);
    [DllImport("user32.dll")]
    static extern IntPtr MonitorFromPoint(Point point, uint flags);
    [DllImport("user32.dll", EntryPoint = "GetMonitorInfoW")]
    static extern bool GetMonitorInfo(IntPtr monitor, ref MonitorInfo info);
    [DllImport("user32.dll")]
    static extern IntPtr SetThreadDpiAwarenessContext(IntPtr context);

    const int PathSize = 72, ModeSize = 64;
    const uint NoMode = 0xffffffff;

    class Config
    {
        public byte[] Paths;
        public byte[] Modes;
        public int PathCount;
        public int ModeCount;
    }

    // 1 = every possible path, 2 = only the screens that are on.
    static Config Query(uint flags)
    {
        for (int attempt = 0; attempt < 5; attempt++)
        {
            uint paths, modes;
            if (GetDisplayConfigBufferSizes(flags, out paths, out modes) != 0) break;
            Config c = new Config();
            c.Paths = new byte[paths * PathSize];
            c.Modes = new byte[modes * ModeSize];
            int result = QueryDisplayConfig(flags, ref paths, c.Paths, ref modes, c.Modes, IntPtr.Zero);
            if (result == 122) continue;          // the screens changed while asking
            if (result != 0) break;
            c.PathCount = (int)paths;
            c.ModeCount = (int)modes;
            return c;
        }
        throw new Exception("Windows would not list the screens.");
    }

    static byte[] PathAt(Config c, int index)
    {
        byte[] path = new byte[PathSize];
        Array.Copy(c.Paths, index * PathSize, path, 0, PathSize);
        return path;
    }

    // Offsets in a path: source adapter 0, source id 8, source mode 12, target adapter 20,
    // target id 28, target mode 32, target available 60, flags 68.
    static string SourceKey(byte[] p) { return BitConverter.ToUInt32(p, 0) + "." + BitConverter.ToInt32(p, 4) + "." + BitConverter.ToUInt32(p, 8); }

    static TargetName ReadName(byte[] path)
    {
        TargetName n = new TargetName();
        n.type = 2;
        n.size = (uint)Marshal.SizeOf(typeof(TargetName));
        n.adapterLow = BitConverter.ToUInt32(path, 20);
        n.adapterHigh = BitConverter.ToInt32(path, 24);
        n.id = BitConverter.ToUInt32(path, 28);
        if (GetTargetName(ref n) != 0) { n.path = ""; n.friendly = ""; }
        return n;
    }

    // Every screen that is connected, whether it is on or not.
    public static Screen[] List() { return Find(true); }

    // Only the screens that are on. Quicker, for use while apps are opening.
    public static Screen[] Live() { return Find(false); }

    static Screen[] Find(bool everything)
    {
        var found = new System.Collections.Generic.List<Screen>();
        var ids = new System.Collections.Generic.List<string>();
        Config on = Query(2);
        for (int i = 0; i < on.PathCount; i++)
        {
            byte[] p = PathAt(on, i);
            TargetName name = ReadName(p);
            if (String.IsNullOrEmpty(name.path) || ids.Contains(name.path)) continue;
            Screen s = new Screen();
            s.Id = name.path;
            s.Name = name.friendly;
            s.Active = true;
            for (int j = 0; j < on.PathCount; j++)
                if (j != i && SourceKey(PathAt(on, j)) == SourceKey(p)) s.Shared = true;
            uint mode = BitConverter.ToUInt32(p, 12);
            if (mode != NoMode && mode < on.ModeCount)
            {
                int at = (int)mode * ModeSize;
                s.Width = (int)BitConverter.ToUInt32(on.Modes, at + 16);
                s.Height = (int)BitConverter.ToUInt32(on.Modes, at + 20);
                s.X = BitConverter.ToInt32(on.Modes, at + 28);
                s.Y = BitConverter.ToInt32(on.Modes, at + 32);
                s.Main = s.X == 0 && s.Y == 0;
            }
            found.Add(s);
            ids.Add(s.Id);
        }
        if (!everything) return found.ToArray();
        Config all = Query(1);
        for (int i = 0; i < all.PathCount; i++)
        {
            byte[] p = PathAt(all, i);
            if (BitConverter.ToInt32(p, 60) == 0) continue;      // nothing plugged in there
            TargetName name = ReadName(p);
            if (String.IsNullOrEmpty(name.path) || ids.Contains(name.path)) continue;
            Screen s = new Screen();
            s.Id = name.path;
            s.Name = name.friendly;
            found.Add(s);
            ids.Add(s.Id);
        }
        return found.ToArray();
    }

    // Turns the screens in "off" off and those in "on" on. Others stay as they are, and the
    // main screen is never turned off. Returns 0, or the Windows error code.
    public static int Switch(string[] on, string[] off)
    {
        Config now = Query(2);
        var keep = new System.Collections.Generic.List<byte[]>();
        var kept = new System.Collections.Generic.List<string>();
        var sources = new System.Collections.Generic.List<string>();
        Screen[] screens = List();
        for (int i = 0; i < now.PathCount; i++)
        {
            byte[] p = PathAt(now, i);
            string id = ReadName(p).path;
            bool main = false;
            foreach (Screen s in screens) if (s.Id == id && s.Main) main = true;
            if (!main && Array.IndexOf(off, id) >= 0) continue;
            keep.Add(p);
            kept.Add(id);
            sources.Add(SourceKey(p));
        }
        int stayed = keep.Count;
        Config all = Query(1);
        foreach (string wanted in on)
        {
            if (kept.Contains(wanted)) continue;
            for (int i = 0; i < all.PathCount; i++)
            {
                byte[] p = PathAt(all, i);
                if (BitConverter.ToInt32(p, 60) == 0 || sources.Contains(SourceKey(p))) continue;
                if (ReadName(p).path != wanted) continue;
                keep.Add(p);
                kept.Add(wanted);
                sources.Add(SourceKey(p));
                break;
            }
        }
        if (stayed == 0) return -1;

        // First choice: Windows' own remembered layout for exactly these screens.
        byte[] paths = new byte[keep.Count * PathSize];
        for (int i = 0; i < keep.Count; i++)
        {
            byte[] p = (byte[])keep[i].Clone();
            BitConverter.GetBytes(NoMode).CopyTo(p, 12);
            BitConverter.GetBytes(NoMode).CopyTo(p, 32);
            BitConverter.GetBytes(BitConverter.ToUInt32(p, 68) | 1).CopyTo(p, 68);       // on
            p.CopyTo(paths, i * PathSize);
        }
        // apply | topology supplied | allow path order changes
        if (SetDisplayConfig((uint)keep.Count, paths, 0, null, 0x80 | 0x10 | 0x2000) == 0) return 0;

        // No remembered layout: keep the settings of the screens already on, and let Windows
        // choose them for the ones being added.
        var modes = new System.Collections.Generic.List<byte>();
        int count = 0;
        for (int i = 0; i < stayed; i++)
        {
            foreach (int field in new int[] { 12, 32 })
            {
                uint mode = BitConverter.ToUInt32(keep[i], field);
                if (mode == NoMode || mode >= now.ModeCount) continue;
                for (int b = 0; b < ModeSize; b++) modes.Add(now.Modes[(int)mode * ModeSize + b]);
                BitConverter.GetBytes((uint)count).CopyTo(paths, i * PathSize + field);
                count++;
            }
        }
        // apply | use supplied | save | allow changes
        return SetDisplayConfig((uint)keep.Count, paths, (uint)count, modes.ToArray(), 0x80 | 0x20 | 0x200 | 0x400);
    }

    // Real pixels, whatever each screen's scaling is.
    static IntPtr Aware()
    {
        try { return SetThreadDpiAwarenessContext(new IntPtr(-4)); }
        catch (EntryPointNotFoundException) { return IntPtr.Zero; }
    }

    static void Restore(IntPtr before)
    {
        if (before != IntPtr.Zero) SetThreadDpiAwarenessContext(before);
    }

    // Moves a window to the screen whose top left corner and size are given.
    // Returns 0 if it is already there, 1 if it was moved, -1 if Windows refused.
    public static int MoveTo(long handle, int left, int top, int width, int height)
    {
        IntPtr before = Aware();
        try
        {
            IntPtr window = new IntPtr(handle);
            Point middle = new Point();
            middle.X = left + width / 2;
            middle.Y = top + height / 2;
            IntPtr target = MonitorFromPoint(middle, 2);
            if (MonitorFromWindow(window, 2) == target) return 0;
            MonitorInfo info = new MonitorInfo();
            info.size = Marshal.SizeOf(typeof(MonitorInfo));
            Rect now;
            if (!GetMonitorInfo(target, ref info) || !GetWindowRect(window, out now)) return -1;
            bool large = IsZoomed(window);
            if (large) ShowWindowAsync(window, 4);                   // normal size, without focus
            int w = Math.Min(now.Right - now.Left, info.work.Right - info.work.Left);
            int h = Math.Min(now.Bottom - now.Top, info.work.Bottom - info.work.Top);
            int x = info.work.Left + (info.work.Right - info.work.Left - w) / 2;
            int y = info.work.Top + (info.work.Bottom - info.work.Top - h) / 2;
            // no z order change | no activate | do not wait for the app
            bool moved = SetWindowPos(window, IntPtr.Zero, x, y, w, h, 0x4 | 0x10 | 0x4000);
            if (large) ShowWindowAsync(window, 3);                   // maximized again
            return moved ? 1 : -1;
        }
        finally { Restore(before); }
    }

    // Puts one of Race Mode's own windows in the middle of a screen.
    public static void Center(IntPtr window, int left, int top, int width, int height, int size)
    {
        IntPtr before = Aware();
        try { SetWindowPos(window, new IntPtr(-1), left + (width - size) / 2, top + (height - size) / 2, size, size, 0x10); }
        finally { Restore(before); }
    }
}

public static class RaceShell
{
    [DllImport("shell32.dll", CharSet = CharSet.Unicode)]
    static extern void SHChangeNotify(int what, uint flags, string path, IntPtr other);

    // Tells Windows that a file has changed, so that its new icon shows.
    public static void Refresh(string path) { SHChangeNotify(0x2000, 5, path, IntPtr.Zero); }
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
    static extern bool PostMessage(IntPtr window, uint message, IntPtr wParam, IntPtr lParam);
    [DllImport("user32.dll")]
    static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll")]
    static extern bool GetLastInputInfo(ref LastInput info);
    [DllImport("user32.dll")]
    static extern bool GetCursorPos(out Spot spot);
    [DllImport("user32.dll")]
    static extern IntPtr WindowFromPoint(Spot spot);
    [DllImport("user32.dll")]
    static extern IntPtr GetAncestor(IntPtr window, uint flags);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    static extern int GetClassNameW(IntPtr window, System.Text.StringBuilder name, int size);

    [StructLayout(LayoutKind.Sequential)]
    struct LastInput { public uint size; public uint time; }
    [StructLayout(LayoutKind.Sequential)]
    struct Spot { public int X, Y; }

    // Only windows with a minimize button. Overlays (always on top, click-through or tool
    // windows), splash screens and pop-up questions are left alone. A window owned by one you
    // can see is a pop-up. Some apps (CrewChief) own their main window with a hidden one.
    public static long[] Find(int[] processIds)
    {
        var found = new System.Collections.Generic.List<long>();
        EnumWindows(delegate(IntPtr window, IntPtr data)
        {
            uint id;
            GetWindowThreadProcessId(window, out id);
            if (Array.IndexOf(processIds, (int)id) < 0) return true;
            if (!IsWindowVisible(window)) return true;
            IntPtr owner = GetWindow(window, 4);                                                // 4 = owner
            if (owner != IntPtr.Zero && IsWindowVisible(owner)) return true;
            if ((GetWindowLong(window, -16) & 0x00020000) == 0) return true;                    // minimize button
            if ((GetWindowLong(window, -20) & (0x08 | 0x20 | 0x80 | 0x08000000)) != 0) return true;
            if (GetWindowTextLengthW(window) == 0) return true;
            found.Add(window.ToInt64());
            return true;
        }, IntPtr.Zero);
        return found.ToArray();
    }

    // What is known about every top-level window of these processes, for the log.
    public static string[] Describe(int[] processIds)
    {
        var list = new System.Collections.Generic.List<string>();
        EnumWindows(delegate(IntPtr window, IntPtr data)
        {
            uint id;
            GetWindowThreadProcessId(window, out id);
            if (Array.IndexOf(processIds, (int)id) < 0) return true;
            list.Add(String.Format("title length {0}, visible {1}, minimized {5}, has owner {2}, style {3:x}, extended style {4:x}",
                GetWindowTextLengthW(window), IsWindowVisible(window), GetWindow(window, 4) != IntPtr.Zero,
                GetWindowLong(window, -16), GetWindowLong(window, -20), IsIconic(window)));
            return true;
        }, IntPtr.Zero);
        return list.ToArray();
    }

    public static bool IsMinimized(long window) { return IsIconic(new IntPtr(window)); }

    // Whether this is the window in front, the one you are using.
    public static bool IsFront(long window) { return GetForegroundWindow() == new IntPtr(window); }

    // How long ago the mouse or keyboard was last used, in milliseconds. Only when, never what.
    public static long IdleTime()
    {
        LastInput info = new LastInput();
        info.size = (uint)Marshal.SizeOf(typeof(LastInput));
        if (!GetLastInputInfo(ref info)) return long.MaxValue;
        uint ago = unchecked((uint)Environment.TickCount - info.time);
        return ago > int.MaxValue ? 0 : ago;            // used this very moment
    }

    // Whether the mouse is over the taskbar, its small previews or the tray's pop-up.
    public static bool IsMouseOnTaskbar()
    {
        Spot spot;
        if (!GetCursorPos(out spot)) return false;
        IntPtr window = GetAncestor(WindowFromPoint(spot), 2);          // 2 = the whole window
        if (window == IntPtr.Zero) return false;
        var name = new System.Text.StringBuilder(128);
        GetClassNameW(window, name, name.Capacity);
        string[] known = { "Shell_TrayWnd", "Shell_SecondaryTrayWnd", "TaskListThumbnailWnd", "XamlExplorerHostIslandWindow",
            "NotifyIconOverflowWindow", "TopLevelWindowForOverflowXamlIsland" };
        return Array.IndexOf(known, name.ToString()) >= 0;
    }

    // Asks the window to minimize exactly as a click on its minimize button does (WM_SYSCOMMAND,
    // SC_MINIMIZE), so apps that tidy themselves into the tray when minimized do it their own way.
    public static void Minimize(long window) { PostMessage(new IntPtr(window), 0x0112, new IntPtr(0xF020), IntPtr.Zero); }

    // The same as a click on the window's X (SC_CLOSE). Only used for apps that stay in the tray.
    public static void Close(long window) { PostMessage(new IntPtr(window), 0x0112, new IntPtr(0xF060), IntPtr.Zero); }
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
# ToTray    = clicking X leaves it running in the tray, so "Start minimized" is offered as Tray
#             without you having to know that. You can pick Taskbar or Tray yourself in Setup.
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
    Moza       = @{ Label = 'MOZA Pit House'; Processes = @('MOZA Pit House'); Exe = @('MOZA Pit House.exe'); Places = @('PF|MOZA Pit House'); Links = @('MOZA Pit House*'); Folder = 'MOZA Pit House'; Where = 'C:\Program Files (x86)\MOZA Pit House'; ToTray = $true; Start = $Hardware }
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
    Paints     = @{ Label = 'Trading Paints'; Processes = @('Trading Paints'); Exe = @('Trading Paints.exe'); Places = @('PF|Rhinode LLC\Trading Paints'); Folder = 'Trading Paints'; Where = 'C:\Program Files (x86)\Rhinode LLC\Trading Paints'; ToTray = $true; Start = $Race }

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
    Beyond     = @{ Label = 'Bigscreen Beyond'; Processes = @('BeyondHID'); Exe = @('BeyondHID.exe'); Places = @('PF|Steam\steamapps\common\Bigscreen Beyond Driver\bin','PF|SteamLibrary\steamapps\common\Bigscreen Beyond Driver\bin'); Where = 'your Steam library, in steamapps\common\Bigscreen Beyond Driver\bin'; ToTray = $true; Start = $VrOnly }
    VirtualDesktop = @{ Label = 'Virtual Desktop Streamer'; Processes = @('VirtualDesktop.Streamer'); Exe = @('VirtualDesktop.Streamer.exe'); Places = @('PF|Virtual Desktop Streamer'); Folder = 'Virtual Desktop Streamer'; ToTray = $true; Start = $VrOnly }
    MetaLink   = @{ Label = 'Meta Quest Link'; Processes = @('OculusClient'); Exe = @('OculusClient.exe'); Places = @('PF|Oculus\Support\oculus-client','PF|Meta Horizon\Support\oculus-client'); Folder = 'oculus-client'; ToTray = $true; Start = $VrOnly }
    Pimax      = @{ Label = 'Pimax Play';     Processes = @('PimaxClient'); Exe = @('PimaxClient.exe'); Places = @('PF|Pimax'); Links = @('Pimax Play*','PimaxPlay*'); ToTray = $true; Start = $VrOnly }
    Pico       = @{ Label = 'PICO Connect';   Processes = @('PICO Connect'); Exe = @('PICO Connect.exe'); Places = @('PF|PICO Connect'); Links = @('PICO Connect*'); ToTray = $true; Start = $VrOnly }
    Varjo      = @{ Label = 'Varjo Base';     Processes = @('VarjoBase'); Exe = @('VarjoBase.exe'); Places = @('PF|Varjo'); Links = @('Varjo Base*'); ToTray = $true; Start = $VrOnly }
    ALVR       = @{ Label = 'ALVR';           Processes = @('ALVR Dashboard','alvr_dashboard'); Exe = @('ALVR Dashboard.exe','alvr_dashboard.exe'); Places = @('PF|ALVR'); Links = @('ALVR*'); Portable = $true; Where = 'the folder you unzipped ALVR into'; ToTray = $true; Start = $VrOnly }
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
$BlockedNames = @('RaceMode','explorer','cmd','powershell','powershell_ise','pwsh','conhost','svchost','wscript','cscript','rundll32','msiexec','taskmgr','dwm','csrss','winlogon','lsass','services')

# AI assistants and local AI programs. They use memory and processor time, and the local ones
# (Ollama, LM Studio) also fill the graphics card, so they are closed along with your other apps
# when you switch mode or press Close All Apps. Switch this off with "Close AI apps" in Setup.
# Names = program names (wildcards allowed). Where = a pattern the program's file path must match.
# Store apps are matched by their package folder, which ends in the publisher's ID, so every
# helper program inside them is found too: Anthropic = pzs8sxrjxfjjc, OpenAI = 2p2nqsd0c76g0.
# Where is used for names that other software also uses. A program whose file cannot be read (it
# runs as administrator) is left alone. Claude Code, Codex in a terminal and other command line
# tools are not listed, and a chat open in a web browser is closed with the browser.
# Usual places (checked online, Dec 2026):
#   Claude     Store: C:\Program Files\WindowsApps\Claude_<version>_x64__pzs8sxrjxfjjc\app\Claude.exe
#              older installer: %LOCALAPPDATA%\AnthropicClaude\app-<version>\claude.exe
#              (Claude Code itself is %USERPROFILE%\.local\bin\claude.exe, which is never matched)
#   ChatGPT    Store only: ...\WindowsApps\OpenAI.Codex_<version>_x64__2p2nqsd0c76g0\ (the new app)
#              or ...\WindowsApps\OpenAI.ChatGPT-Desktop_<version>_x64__2p2nqsd0c76g0\ (Classic)
#   Copilot    Store: ...\WindowsApps\Microsoft.Copilot_...\ (Copilot.exe or mscopilot.exe) and
#              ...\WindowsApps\Microsoft.MicrosoftOfficeHub_...\ (M365Copilot.exe)
#   Gemini     GeminiSetup.exe from gemini.google/desktop, a normal per-user program (not in the Store)
#   Perplexity Store, or %LOCALAPPDATA%\Programs\Perplexity\Perplexity.exe
#   Ollama     %LOCALAPPDATA%\Programs\Ollama\ollama app.exe and ollama.exe (or the folder chosen with /DIR)
#   LM Studio  %LOCALAPPDATA%\Programs\LM Studio\LM Studio.exe (all users: C:\Program Files\LM Studio)
#   Jan        %LOCALAPPDATA%\Programs\Jan\Jan.exe
$AiApps = @(
    @{ Label = 'Claude';     Names = @('*');                      Where = '\\WindowsApps\\Claude_[^\\]*__pzs8sxrjxfjjc\\' }
    @{ Label = 'Claude';     Names = @('Claude');                 Where = '\\AnthropicClaude\\' }
    @{ Label = 'ChatGPT';    Names = @('*');                      Where = '\\WindowsApps\\OpenAI\.[^\\]*__2p2nqsd0c76g0\\' }
    @{ Label = 'ChatGPT';    Names = @('ChatGPT');                Where = '' }
    @{ Label = 'Gemini';     Names = @('Gemini');                 Where = '' }
    @{ Label = 'Copilot';    Names = @('Copilot','mscopilot','M365Copilot','MS365Copilot'); Where = '\\WindowsApps\\Microsoft\.(Copilot|MicrosoftOfficeHub)_|\\Microsoft\\Copilot\\' }
    @{ Label = 'Perplexity'; Names = @('Perplexity');             Where = '' }
    @{ Label = 'Ollama';     Names = @('ollama','ollama app','ollama_llama_server','ollama-runner*'); Where = '' }
    @{ Label = 'LM Studio';  Names = @('LM Studio');              Where = '' }
    @{ Label = 'LM Studio';  Names = @('lms','llmster*');         Where = '\\\.lmstudio\\' }
    @{ Label = 'Jan';        Names = @('Jan');                    Where = '\\Programs\\Jan\\|\\AppData\\Local\\Jan\\' }
)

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
# Everything kept there, so that all of it moves along when the settings do.
$SavedFiles = @('settings.json', 'lastmode.txt', 'style.txt', 'screenonly.txt', 'lmu-graphics.json', 'window-size.txt', 'window-height.txt',
    'x-quits.txt', 'leave-admin.txt', 'shortcuts.txt', 'last-close.txt', 'update-seen.txt', 'last-run-log.txt')
$LmuBackups = 'LMU backups'

$Apps = @{}                 # the apps in use, filled by Import-Settings
$Screens = @{}              # per mode: Screen "w,h,hz", Scale, Sim ('' = leave alone), Profiles
$script:AppOrder = @()
$script:Configured = $false
$script:Closing = @()
$script:AdminBlocked = @()  # apps that could not be closed because they run as administrator
$script:CheckUpdates = $true
$script:CloseAi = $true       # close AI apps (Claude, ChatGPT and so on) when switching mode and on Close All
$script:CloseVr = $true       # close VR headset apps on Close All and when switching to Monitor
$script:LmuSwap = $false      # keep separate LMU graphics for VR and Monitor
$script:LmuFolderOverride = ''   # used by the self-test
$script:ReportFolder = ''         # where reports go; the Desktop unless the self-test says otherwise
$script:Update = $null      # the newer release, once one has been found
$script:UpdateTask = $null
$script:UpdateDownload = $null   # the installer of a new version, while it is being fetched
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
    # Also kept in a file, because the window closes by itself when a shortcut has finished.
    try { Add-Content -LiteralPath ([System.IO.Path]::Combine($SettingsDir, 'last-run-log.txt')) -Value $Text -Encoding UTF8 } catch { }
    if ($script:Ui) {
        if ($script:Ui.PinHelp.Visibility -eq 'Visible') { Set-PinHelp $false }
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
        if ($script:UpdateDownload) { Complete-UpdateDownload }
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
        foreach ($line in (Get-Content -LiteralPath $list -Encoding UTF8)) {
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
        Minimized = $false; MinArg = $known.MinArg; ToTray = [bool]$known.ToTray; Screen = ''
        OnVR = $known.Start[0]; OnMonitor = $known.Start[1]; CloseSwitch = $known.Start[2]; CloseAll = $known.Start[3]
    }
}

function New-CustomEntry([string]$Label, [string]$Path) {
    return @{
        Label = $Label; Processes = @([WildcardPattern]::Escape((Get-ExeName $Path))); CloseAlso = $null; Url = $null; Path = $Path
        Folder = $null; Graceful = $false; Custom = $true
        Minimized = $false; MinArg = $null; ToTray = $false; Screen = ''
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
    $script:CloseAi = $true
    $script:CloseVr = $true
    $script:LmuSwap = $false
    $script:ScreenControl = $false      # on once you have turned a screen off for a mode
    $script:ScreenOrder = @()           # keeps each screen's number the same
    foreach ($name in $ModeNames) { $Screens[$name] = @{ Screen = ''; Scale = ''; Sim = ''; Profiles = @{}; Off = @() } }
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
            $script:CloseAi = ($saved.closeAi -ne $false)
            $script:CloseVr = ($saved.closeVr -ne $false)
            $script:LmuSwap = ($saved.lmuSwap -eq $true)
            $script:ScreenControl = [bool]$saved.screenControl
            $script:ScreenOrder = @($saved.screenOrder | Where-Object { $_ } | ForEach-Object { "$_" })
            foreach ($name in $ModeNames) {
                $from = $saved.modes.$name
                $sim = "$($from.sim)"
                if (-not $sim) { $sim = Get-SimFromChief "$($from.chief)" }
                $profiles = @{}
                foreach ($id in $ProfileFields.Keys) {
                    $value = Format-ProfileValue $id "$($from.profiles.$id)"
                    if ($value) { $profiles[$id] = $value }
                }
                $off = @($from.screensOff | Where-Object { $_ } | ForEach-Object { "$_" })
                $Screens[$name] = @{ Screen = "$($from.screen)"; Scale = "$($from.scale)"; Sim = $sim; Profiles = $profiles; Off = $off }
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
                # Settings from before Taskbar or Tray could be picked keep what the app is known to do.
                if ($entry.Minimized -and $null -ne $row.toTray) { $entry.ToTray = [bool]$row.toTray }
                $entry.Screen      = "$($row.opensOn)"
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
            $names = @($SavedFiles) + @(Get-ChildItem -LiteralPath (Join-Path $old $LmuBackups) -File -ErrorAction SilentlyContinue |
                ForEach-Object { Join-Path $LmuBackups $_.Name })
            foreach ($name in $names) {
                $from = Join-Path $old $name
                if (-not (Test-Path -LiteralPath $from)) { continue }
                $to = Join-Path $SettingsDir $name
                [void][System.IO.Directory]::CreateDirectory([System.IO.Path]::GetDirectoryName($to))
                # The newer file wins.
                if ((Test-Path -LiteralPath $to) -and (Get-Item -LiteralPath $to).LastWriteTime -ge (Get-Item -LiteralPath $from).LastWriteTime) {
                    Remove-Item -LiteralPath $from -Force
                } else {
                    Move-Item -LiteralPath $from -Destination $to -Force
                }
            }
            foreach ($folder in (Join-Path $old $LmuBackups), $old) {
                if ((Test-Path -LiteralPath $folder) -and -not @(Get-ChildItem -LiteralPath $folder -Force).Count) { Remove-Item -LiteralPath $folder -Force }
            }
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

# When you signed in to Windows: the start of the oldest program in your session, or $null.
# With Fast Startup, which is on by default, Windows does not count shutting down as a restart
# and keeps its old boot time. Signing in always starts new programs.
function Get-SignInTime {
    $first = $null
    try {
        $session = (Get-Process -Id $PID).SessionId
        foreach ($proc in @(Get-Process | Where-Object { $_.SessionId -eq $session })) {
            $start = $null
            try { $start = $proc.StartTime } catch { }      # not readable for some of Windows' own
            if ($start -and ($null -eq $first -or $start -lt $first)) { $first = $start }
        }
    } catch { }
    return $first
}

# $true if no mode has been chosen since the PC last started.
function Test-FreshStart {
    try { $file = Get-Item -LiteralPath $StateFile -ErrorAction Stop } catch { return $true }
    $since = Get-SignInTime
    if (-not $since) {
        try { $since = (Get-CimInstance -ClassName Win32_OperatingSystem -ErrorAction Stop).LastBootUpTime } catch { return $false }
    }
    return $file.LastWriteTime -lt $since
}

# A mode was used after the PC started, without changing which one is in use. From here on,
# choosing the other mode is a normal switch again.
function Set-ModeUsed {
    try { (Get-Item -LiteralPath $StateFile -ErrorAction Stop).LastWriteTime = Get-Date } catch { }
}

function Set-LastMode([string]$Name) {
    try {
        [void][System.IO.Directory]::CreateDirectory($SettingsDir)
        Set-Content -LiteralPath $StateFile -Value $Name
        Remove-Item -LiteralPath (Get-ScreenOnlyFile) -Force -ErrorAction SilentlyContinue
    } catch { Write-Log "Could not save the current mode: $($_.Exception.Message)" }
}

# "Switch VR to Monitor" changes the screen and leaves the apps as they are. This note says so,
# so going back to the mode those apps belong to does not close and reopen them.
function Get-ScreenOnlyFile { return [System.IO.Path]::Combine($SettingsDir, 'screenonly.txt') }
function Test-ScreenOnly { return (Test-Path -LiteralPath (Get-ScreenOnlyFile)) }
function Set-ScreenOnly {
    try {
        [void][System.IO.Directory]::CreateDirectory($SettingsDir)
        Set-Content -LiteralPath (Get-ScreenOnlyFile) -Value 'screen'
    } catch { Write-Log "Could not remember the screen switch: $($_.Exception.Message)" }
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

# Asks SteamVR to close, like clicking X on its window. Only a normal close lets it turn the
# controllers off (and do the rest of its own shutdown), so this always comes before force closing.
function Close-SteamVr {
    $monitor = @(Get-Process -Name 'vrmonitor' -ErrorAction SilentlyContinue)
    if ($monitor.Count -eq 0) { return }
    Write-Log 'Asking SteamVR to close, so it can turn the controllers off...'
    foreach ($proc in $monitor) { try { [void]$proc.CloseMainWindow() } catch { } }
    for ($i = 0; $i -lt 20; $i++) {
        if (-not @(Get-Process -Name 'vrmonitor','vrserver' -ErrorAction SilentlyContinue).Count) { return }
        Wait-Seconds 1
    }
    Write-Log 'SteamVR did not close by itself, so it is force closed. Check that the controllers are off.'
}

# Apps with their own close command are asked first, then browsers are closed politely,
# and whatever is left is force closed.
function Stop-AppList($List) {
    $keys = @($List)
    Set-ClosingNow
    foreach ($key in $keys) { $script:MinWatch.Remove($key) }
    # Closing Steam or SteamVR: SteamVR goes first, while Steam is still up.
    if (@($keys | Where-Object { @($Apps[$_].Processes) + @($Apps[$_].CloseAlso) -contains 'vrmonitor' }).Count) { Close-SteamVr }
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

# ===================== AI APPS =====================

# The $AiApps entry a running program belongs to, or $null. Never Windows, a game or Race Mode itself.
function Get-AiMatch($Proc) {
    if ($Proc.Id -eq $PID -or $GameProcesses -contains $Proc.ProcessName -or $BlockedNames -contains $Proc.ProcessName) { return $null }
    $path = $null
    $read = $false
    foreach ($ai in $AiApps) {
        if (-not (Test-NameMatch $Proc.ProcessName $ai.Names)) { continue }
        if (-not $read) { $path = Get-ProcessFile $Proc; $read = $true }
        # No readable file: an administrator program, which cannot be closed from here anyway.
        if (-not $path) { return $null }
        if ($path.StartsWith("$env:SystemRoot\", [StringComparison]::OrdinalIgnoreCase)) { return $null }
        if ((-not $ai.Where) -or ($path -match $ai.Where)) { return $ai }
    }
    return $null
}

# The running AI apps.
function Get-AiProcesses {
    Get-Process | Where-Object { [bool](Get-AiMatch $_) }
}

# Which AI app a process belongs to, for the log.
function Get-AiLabel($Process) {
    $ai = Get-AiMatch $Process
    if ($ai) { return $ai.Label }
    return $Process.ProcessName
}

# Closes the AI apps that are running. They are force closed like the other apps, because most
# of them only hide in the tray when their window is closed.
function Stop-AiApps {
    if (-not $script:CloseAi) { return }
    $found = @(Get-AiProcesses)
    if ($found.Count -eq 0) { return }
    Write-Log "Closing AI apps: $((@($found | ForEach-Object { Get-AiLabel $_ }) | Sort-Object -Unique) -join ', ')"
    for ($try = 1; $try -le 3; $try++) {
        Stop-Process -Id @($found.Id) -Force -ErrorAction SilentlyContinue
        Wait-Seconds 1
        $found = @(Get-AiProcesses)
        if ($found.Count -eq 0) { Write-Log 'AI apps closed.'; return }
    }
    Write-Problem "Could NOT close the AI app: $((@($found | ForEach-Object { Get-AiLabel $_ }) | Sort-Object -Unique) -join ', ')"
}

# ===================== VR HEADSET APPS =====================

# VR headset software, closed on Close All Apps and when you switch to Monitor Gaming, whether or
# not it is on your list. Never by VR Gaming or by "Switch VR to Monitor". Switch this off with
# "Close VR apps" in Setup. Many of these only hide in the tray when their window is closed, so
# they are ended. Windows services are left alone: they need an administrator and start again.
# Key = the same app in the list of known apps. Names = program names (wildcards allowed).
# Where = a pattern the program's file path must match.
# Program names (checked Dec 2026):
#   Bigscreen Beyond  Steam tool: ...\steamapps\common\Bigscreen Beyond Driver\bin\BeyondHID.exe
#                     and spatial\BeyondSpatial.exe, eyetracking\...\ETCalOverlay.exe
#   Pimax             PimaxClient.exe (Pimax Play) and pi_server.exe
#   Meta              OculusClient.exe, MetaQuestLink, OculusDash.exe
#   Others            VirtualDesktop.Streamer, PICO Connect, VIVE Hub, Varjo Base, ALVR
$VrApps = @(
    @{ Label = 'Bigscreen Beyond';     Key = 'Beyond';         Names = @('BeyondHID','BeyondSpatial','ETCalOverlay'); Where = '' }
    @{ Label = 'Bigscreen Beyond';     Key = 'Beyond';         Names = @('*');                              Where = '\\steamapps\\common\\Bigscreen Beyond[^\\]*\\' }
    @{ Label = 'SteamVR';              Key = 'SteamVR';        Names = @('vrmonitor','vrserver','vrcompositor','vrdashboard','vrwebhelper','vrstartup'); Where = '' }
    @{ Label = 'Pimax Play';           Key = 'Pimax';          Names = @('PimaxClient','Pimax Play','PimaxPlay'); Where = '' }
    @{ Label = 'Pimax Play';           Key = 'Pimax';          Names = @('pi_server');                      Where = '\\Pimax\\' }
    @{ Label = 'Meta Quest Link';      Key = 'MetaLink';       Names = @('OculusClient','MetaQuestLink','OculusDash'); Where = '' }
    @{ Label = 'Virtual Desktop';      Key = 'VirtualDesktop'; Names = @('VirtualDesktop.Streamer');        Where = '' }
    @{ Label = 'PICO Connect';         Key = 'Pico';           Names = @('PICO Connect');                   Where = '' }
    @{ Label = 'PICO Connect';         Key = 'Pico';           Names = @('ps_server');                      Where = '\\(PICO Connect|Streaming Service)\\' }
    @{ Label = 'VIVE';                 Key = '';               Names = @('RRConsole','RRServer','VHConsole','ViveHubServer'); Where = 'VIVE' }
    @{ Label = 'Varjo Base';           Key = 'Varjo';          Names = @('VarjoBase');                      Where = '' }
    @{ Label = 'ALVR';                 Key = 'ALVR';           Names = @('ALVR Dashboard','alvr_dashboard'); Where = '' }
    @{ Label = 'Mixed Reality Portal'; Key = '';               Names = @('MixedRealityPortal');             Where = '' }
)

# The $VrApps entry a running program belongs to, or $null. Services, which run in Windows' own
# session 0, are never matched.
function Get-VrMatch($Proc) {
    if ($Proc.Id -eq $PID -or $GameProcesses -contains $Proc.ProcessName) { return $null }
    if ($Proc.SessionId -eq 0 -and (Get-Process -Id $PID).SessionId -ne 0) { return $null }
    foreach ($vr in $VrApps) {
        if (-not (Test-NameMatch $Proc.ProcessName $vr.Names)) { continue }
        if (-not $vr.Where) { return $vr }
        $path = Get-ProcessFile $Proc
        if ($path -and $path -match $vr.Where) { return $vr }
    }
    return $null
}

# The running VR headset programs, leaving out any that belong to the apps in $Keep, with their
# helpers. Leaving Steam open does not count as leaving SteamVR open.
function Get-VrProcesses($Keep) {
    $names = @(foreach ($key in $Keep) { if ($key -and $Apps[$key]) { $Apps[$key].Processes } })
    Get-Process | Where-Object {
        $vr = Get-VrMatch $_
        $vr -and -not ($vr.Key -and $Keep -contains $vr.Key) -and -not (Test-NameMatch $_.ProcessName $names)
    }
}

# Which headset program a process belongs to, for the log.
function Get-VrLabel($Process) {
    $vr = Get-VrMatch $Process
    if ($vr) { return $vr.Label }
    return $Process.ProcessName
}

# Closes the VR headset programs that are running. An app on your list that is not ticked for this
# kind of close ($Column is 'CloseSwitch' or 'CloseAll') is left open, as is one in $Open, the apps
# the new mode is about to use.
function Stop-VrApps([string]$Column, $Open) {
    if (-not $script:CloseVr) { return }
    # Close All passes no $Open, so empty entries are dropped before they are used as app names.
    $keep = @(@($Open) + @($script:AppOrder | Where-Object { -not $Apps[$_].$Column }) | Where-Object { $_ })
    $found = @(Get-VrProcesses $keep)
    if ($found.Count -eq 0) { return }
    Set-ClosingNow
    Write-Log "Closing VR apps: $((@($found | ForEach-Object { Get-VrLabel $_ }) | Sort-Object -Unique) -join ', ')"
    # SteamVR is asked to close first, so that it does not think it crashed.
    if (@($found | Where-Object { $_.ProcessName -eq 'vrmonitor' }).Count) {
        Close-SteamVr
        $found = @(Get-VrProcesses $keep)
    }
    # Later passes catch anything that was restarted by another process.
    for ($try = 1; $try -le 3; $try++) {
        if ($found.Count) {
            Stop-Process -Id @($found.Id) -Force -ErrorAction SilentlyContinue
            Wait-Seconds 1
            $found = @(Get-VrProcesses $keep)
        }
        if ($found.Count -eq 0) { Write-Log 'VR apps closed.'; return }
    }
    Write-Problem "Could NOT close the VR app: $((@($found | ForEach-Object { Get-VrLabel $_ }) | Sort-Object -Unique) -join ', '). If it runs as administrator, close it yourself."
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
        # With a screen picked, the window has to be moved first and minimized afterwards.
        # An app where X quits needs a real click on minimize, so it has to open normally first.
        if ($app.Minimized -and -not $app.Screen -and $Target -like '*.exe' -and -not (Test-XQuits $Key)) { $start.WindowStyle = 'Minimized' }
        if (Test-StorePath $Target) { $start = @{ FilePath = 'explorer.exe'; ArgumentList = $Target } }
        Start-Process @start
        # Many apps ignore the request above, so their window is also watched for. The same
        # watch moves the window to the screen picked for it.
        if ($app.Minimized -or $app.Screen) { Add-MinimizeWatch $Key $Target $Choice }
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

# ===================== START MINIMIZED AND OPENS ON =====================

# The process names that mean an app is running.
function Get-AppNames($App, [string]$Target) {
    $names = @($App.Processes)
    if ($Target -like '*.exe') { $names += [WildcardPattern]::Escape((Get-ExeName $Target)) }
    return @($names | Where-Object { $_ })
}

# When Race Mode last closed apps. A desktop shortcut's window can still be watching apps while
# another one closes them, and that must not look like X having quit them.
function Get-ClosingFile { return [System.IO.Path]::Combine($SettingsDir, 'last-close.txt') }

function Set-ClosingNow {
    try {
        [void](New-Item -ItemType Directory -Path $SettingsDir -Force)
        Set-Content -LiteralPath (Get-ClosingFile) -Value ([DateTime]::UtcNow.Ticks) -Encoding ASCII
    } catch { }
}

function Test-ClosedSince([long]$Ticks) {
    $last = [long]0
    [void][long]::TryParse("$(Get-Content -LiteralPath (Get-ClosingFile) -ErrorAction SilentlyContinue | Select-Object -First 1)", [ref]$last)
    return ($last -gt $Ticks)
}

# Apps where clicking X turned out to end the program, one name on each line.
function Get-XQuitsFile { return [System.IO.Path]::Combine($SettingsDir, 'x-quits.txt') }

function Test-XQuits([string]$Key) {
    return (@(Get-Content -LiteralPath (Get-XQuitsFile) -ErrorAction SilentlyContinue) -contains $Key)
}

function Add-XQuits([string]$Key) {
    if (Test-XQuits $Key) { return }
    try {
        [void](New-Item -ItemType Directory -Path $SettingsDir -Force)
        Add-Content -LiteralPath (Get-XQuitsFile) -Value $Key -Encoding UTF8
    } catch { Write-Log "Could not remember that: $($_.Exception.Message)" }
}

# Picking Tray again in Setup gives an app another try.
function Remove-XQuits([string]$Key) {
    if (-not (Test-XQuits $Key)) { return }
    try {
        $rest = @(Get-Content -LiteralPath (Get-XQuitsFile) | Where-Object { $_ -ne $Key })
        if ($rest.Count) { Set-Content -LiteralPath (Get-XQuitsFile) -Value $rest -Encoding UTF8 }
        else { Remove-Item -LiteralPath (Get-XQuitsFile) -Force }
    } catch { Write-Log "Could not forget that: $($_.Exception.Message)" }
}

# SteamVR never gets its X clicked, because that ends VR. A web link has no program to send anywhere.
function Test-CanTray([string]$Key, $App) { return ($Key -ne 'SteamVR' -and -not $App.Url) }

# What "Start minimized" shows for an app: '' (no), 'taskbar' or 'tray'.
function Get-MinimizeChoice([string]$Key, $App) {
    if (-not $App.Minimized) { return '' }
    if ($App.ToTray -and (Test-CanTray $Key $App) -and -not (Test-XQuits $Key)) { return 'tray' }
    return 'taskbar'
}

# Whether "Start minimized" means sending this app to the tray with its X: you pick that per app.
# It starts out as Tray for the apps marked ToTray. Overlays have to stay on the taskbar to work,
# so they, and anything you added yourself, start out as Taskbar.
function Test-ToTray([string]$Key) {
    $app = $Apps[$Key]
    if (-not $app.Minimized -or -not (Test-CanTray $Key $app)) { return $false }
    return [bool]($app.ToTray -and -not (Test-XQuits $Key))
}

# Nothing waits for this: the other apps keep opening while a timer looks for the window.
function Add-MinimizeWatch([string]$Key, [string]$Target, $Choice = $null) {
    if (-not $Choice) { $Choice = @{ Start = @(); Live = @(); Names = @(); Notes = @() } }
    $script:MinWatch[$Key] = @{
        Names = @(Get-AppNames $Apps[$Key] $Target); Until = (Get-Date).AddSeconds(45); Done = @(); Found = $false; Handled = $false
        Minimize = [bool]$Apps[$Key].Minimized; Screen = "$($Apps[$Key].Screen)"; Seen = @{}; Tried = @{}; Away = @{}; Yours = $false
        ToTray = (Test-ToTray $Key); ClosedAt = $null; Latest = (Get-Date).AddSeconds(55); Target = $Target; Started = [DateTime]::UtcNow.Ticks; Choice = $Choice
    }
    if ($script:MinTimer) { $script:MinTimer.Start() }
}

# What Windows can tell about how a window came to the front.
function Get-OpenSigns([long]$Window) {
    return @{ Front = [RaceWindows]::IsFront($Window); Idle = [RaceWindows]::IdleTime(); Taskbar = ((Get-Date) -lt $script:AtTaskbar.AddSeconds(3)) }
}
$script:AtTaskbar = [datetime]::MinValue       # when the mouse was last seen on the taskbar or the tray

# Whether you opened this window yourself after it was put away, rather than the app opening it
# again while it loads. You must have just used the mouse or keyboard.
function Test-YouOpened($Watch, [long]$Window) {
    $away = $Watch.Away[$Window]
    $asked = $Watch.Tried.ContainsKey($Window)
    if ($Watch.ToTray) {
        $asked = [bool]$Watch.ClosedAt
        # Some apps make a new window when they come back from the tray. Others show a small window
        # first and their main one later, so a new one is only yours if you were at the taskbar.
        if (-not $away -and -not $Watch.Seen.ContainsKey($Window)) { $away = $Watch.ClosedAt; $asked = $false }
    }
    if (-not $away) { return $false }
    # An app that opened minimized without being asked may still show itself while it loads. After
    # a few seconds that is over.
    if (-not $Watch.ToTray -and (Get-Date) -ge $away.AddSeconds(5)) { $asked = $true }
    $signs = Get-OpenSigns $Window
    if ($signs.Idle -gt 3000) { return $false }
    # Back within a moment is the app itself, unless you clearly opened it from the taskbar.
    if ((Get-Date) -lt $away.AddMilliseconds(1500) -and -not ($signs.Front -and $signs.Taskbar)) { return $false }
    # Any two of these will do: it was put away before, it is in front, you were at the taskbar.
    # Of two windows you open one after the other, only the last one is still in front.
    return (@($asked, $signs.Front, $signs.Taskbar | Where-Object { $_ }).Count -ge 2)
}

# Each window is put away once. An app that opens it again by itself while it loads gets it put
# away again for a few seconds. As soon as you open it yourself, that app is left alone.
function Update-MinimizeWatch {
    if ($script:MinWatch.Count -and [RaceWindows]::IsMouseOnTaskbar()) { $script:AtTaskbar = Get-Date }
    foreach ($key in @($script:MinWatch.Keys)) {
        $watch = $script:MinWatch[$key]
        if (-not $watch) { continue }
        $running = @(Get-Process -Name $watch.Names -ErrorAction SilentlyContinue)
        $ids = [int[]]@($running | ForEach-Object { $_.Id })
        # Clicking X ended this program instead of sending it to the tray. It is opened again,
        # and from now on it is only minimized. One you have opened since then may have been closed
        # by you, so there it only counts right after the click.
        $grace = $(if ($watch.Yours) { 4 } else { 10 })
        if (-not $ids.Count -and $watch.ClosedAt -and (Get-Date) -lt $watch.ClosedAt.AddSeconds($grace) -and -not (Test-ClosedSince $watch.Started)) {
            $script:MinWatch.Remove($key)
            Add-XQuits $key
            Write-Log "  $($Apps[$key].Label): X quits it, so it is opened again and only minimized from now on."
            Start-RigApp $key $watch.Target $watch.Choice
            continue
        }
        if ($ids.Count -and -not $watch.Yours) {
            $open = @([RaceWindows]::Find($ids))
            foreach ($old in @($watch.Seen.Keys)) { if ($open -notcontains $old -and -not $watch.Away[$old]) { $watch.Away[$old] = Get-Date } }
            foreach ($window in $open) {
                if ($watch.Done -contains $window) { continue }
                # Once the app has shown itself, only a little longer is needed. Some apps show a
                # small window first and their main one only after they have finished loading.
                if (-not $watch.Found) {
                    $watch.Found = $true
                    $soon = (Get-Date).AddSeconds(30)
                    if ($soon -lt $watch.Until) { $watch.Until = $soon }
                }
                $small = [RaceWindows]::IsMinimized($window)
                if ($small -and -not $watch.Away[$window]) { $watch.Away[$window] = Get-Date }
                # An app headed for the tray still has to be closed when it is already minimized.
                if ($small -and -not $watch.ToTray) { $watch.Handled = $true; continue }
                # Windows hides every program file of an app that runs as administrator.
                if (-not @($running | Where-Object { Get-ProcessFile $_ }).Count) {
                    # Removed first: writing to the log lets the timer run again.
                    $script:MinWatch.Remove($key)
                    if ($watch.Minimize) { Write-Log "  $($Apps[$key].Label): runs as administrator, so use its own start minimized setting." }
                    if ($watch.Screen) { Write-Log "  $($Apps[$key].Label): runs as administrator, so Race Mode cannot move its window." }
                    break
                }
                if (-not $small) {
                    if ($watch.Minimize -and (Test-YouOpened $watch $window)) {
                        # A slow app may still be about to answer the click on its X, so it is only
                        # let go of once that is over.
                        $watch.Handled = $true
                        $watch.Yours = $true
                        $watch.Until = $(if ($watch.ClosedAt) { $watch.ClosedAt.AddSeconds(4) } else { Get-Date })
                        Write-Log "  $($Apps[$key].Label): you opened it, so it stays open."
                        break
                    }
                    $watch.Away.Remove($window)
                }
                if ($watch.Screen) { Move-AppWindow $watch.Screen $window }
                # Some apps open their window again, or jump back to where it was, while they finish
                # loading. So a window is minimized or moved again for a few seconds, then left alone.
                $stay = 4
                if ($watch.Minimize) { $stay = 12 }
                if (-not $watch.Seen.ContainsKey($window)) { $watch.Seen[$window] = (Get-Date).AddSeconds($stay) }
                elseif ((Get-Date) -ge $watch.Seen[$window]) { $watch.Done += $window; continue }
                # Asked once, then given a few seconds to answer: a busy app that is still loading would
                # otherwise get the request over and over, and act on every one of them late.
                if ($watch.ToTray) {
                    # A moment to finish opening first, so that the app is ready to go to the tray.
                    if (-not $watch.Tried.ContainsKey($window)) {
                        $watch.Tried[$window] = (Get-Date).AddSeconds(2)
                        # A window that shows late still gets its X, with time after to see if that quit the app.
                        $late = (Get-Date).AddSeconds(10)
                        if ($late -gt $watch.Latest) { $late = $watch.Latest }
                        if ($late -gt $watch.Until) { $watch.Until = $late }
                    }
                    elseif ((Get-Date) -ge $watch.Tried[$window]) {
                        [RaceWindows]::Close($window)
                        $watch.ClosedAt = Get-Date
                        $watch.Tried[$window] = (Get-Date).AddSeconds(3)
                    }
                }
                elseif ($watch.Minimize -and (-not $watch.Tried.ContainsKey($window) -or (Get-Date) -ge $watch.Tried[$window])) {
                    [RaceWindows]::Minimize($window)
                    $watch.Tried[$window] = (Get-Date).AddSeconds(3)
                }
                $watch.Handled = $true
            }
        }
        if ((Get-Date) -ge $watch.Until) {
            # Removed first: writing to the log lets the timer run again.
            $script:MinWatch.Remove($key)
            if (-not $watch.Handled) {
                Write-Log "  $($Apps[$key].Label): no window could be minimized or moved, so it was left as it is."
                $ids = [int[]]@(Get-Process -Name $watch.Names -ErrorAction SilentlyContinue | ForEach-Object { $_.Id })
                if (-not $ids.Count) { Write-Log '    Its program was not running at the end.' }
                else {
                    $seen = @([RaceWindows]::Describe($ids))
                    if (-not $seen.Count) { Write-Log '    It has no window, so it may be in the tray.' }
                    foreach ($line in $seen) { Write-Log "    window: $line" }
                }
            }
        }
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
    # The installer, which Race Mode can fetch and run by itself. GitHub states its size and its
    # fingerprint, and without those it is not used.
    $setup = @($release.assets) | Where-Object {
        $_.name -match '^RaceMode-Setup-[\d.]+\.exe$' -and $_.size -gt 0 -and "$($_.digest)" -match '^sha256:[0-9a-f]{64}$' -and
        "$($_.browser_download_url)".StartsWith("$from/download/", [StringComparison]::OrdinalIgnoreCase)
    } | ForEach-Object { @{ Name = "$($_.name)"; Link = "$($_.browser_download_url)"; Size = [long]$_.size; Hash = "$($_.digest)".Substring(7) } } | Select-Object -First 1
    return @{ Version = ("$($release.tag_name)".Trim() -replace '^v', ''); Link = $link; Setup = $setup }
}

# A web client that says who is asking.
function New-WebClient([int]$Seconds) {
    Add-Type -AssemblyName System.Net.Http
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    $client = New-Object System.Net.Http.HttpClient
    $client.Timeout = [TimeSpan]::FromSeconds($Seconds)
    $client.DefaultRequestHeaders.UserAgent.ParseAdd("RaceMode/$AppVersion")
    return $client
}

# Asks in the background, so nothing waits for it. Without a connection it stays quiet.
function Start-UpdateCheck {
    if (-not $script:CheckUpdates -or $script:UpdateTask -or $script:Update) { return }
    try {
        $script:UpdateTask = (New-WebClient 10).GetStringAsync("https://api.github.com/repos/$AppRepo/releases/latest")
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
    Reset-UpdateButton
    if ($Info.Setup) { Write-Log "Race Mode $($Info.Version) is available. Press the button at the top to update." }
    else { Write-Log "Race Mode $($Info.Version) is available. Press the button at the top to download it." }
}

function Reset-UpdateButton {
    $info = $script:Update
    if ($info.Setup) {
        $script:Ui.UpdateButton.Content = "Update to $($info.Version)"
        $script:Ui.UpdateButton.ToolTip = 'Downloads and installs it, then opens Race Mode again. Your settings stay.'
    } else {
        $script:Ui.UpdateButton.Content = "New version $($info.Version) - Download"
        $script:Ui.UpdateButton.ToolTip = $info.Link
    }
    $script:Ui.UpdateButton.IsEnabled = $true
    $script:Ui.UpdateButton.Visibility = 'Visible'
}

# The button at the top. With an installer in the release Race Mode updates itself, else the
# browser downloads the zip.
function Start-Update {
    if (-not $script:Update -or $script:UpdateDownload) { return }
    if (-not $script:Update.Setup) { Start-Process -FilePath $script:Update.Link; return }
    try {
        $client = New-WebClient 600
        $client.MaxResponseContentBufferSize = 200MB
        $script:UpdateDownload = $client.GetByteArrayAsync($script:Update.Setup.Link)
        $script:Ui.UpdateButton.Content = "Downloading $($script:Update.Version)..."
        $script:Ui.UpdateButton.IsEnabled = $false
        $script:UpdateTimer.Start()
    } catch { Stop-Update "The update could not be downloaded: $($_.Exception.Message)" }
}

# Back to the button as it was, and the browser instead.
function Stop-Update([string]$Why) {
    $script:UpdateDownload = $null
    Write-Log $Why
    Write-Log 'Your browser opens the download page instead. Nothing was changed.'
    Reset-UpdateButton
    Start-Process -FilePath "https://github.com/$AppRepo/releases/latest"
}

# $true if these are exactly the bytes that GitHub described.
function Test-UpdateFile($Bytes, $Setup) {
    if (-not $Bytes -or $Bytes.Length -ne $Setup.Size) { return $false }
    $sha = [System.Security.Cryptography.SHA256]::Create()
    try { return ([BitConverter]::ToString($sha.ComputeHash([byte[]]$Bytes)).Replace('-', '') -eq $Setup.Hash) } finally { $sha.Dispose() }
}

# What the installer is told: no questions, the folder Race Mode is in now, and open it again.
function Get-SetupArguments { return "/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /REOPEN=1 /DIR=`"$PSScriptRoot`"" }

function Complete-UpdateDownload {
    $task = $script:UpdateDownload
    if (-not $task.IsCompleted -or $script:Busy) { return }      # never in the middle of a mode switch
    if ($task.IsFaulted -or $task.IsCanceled) { Stop-Update 'The update could not be downloaded.'; return }
    if (-not (Test-UpdateFile $task.Result $script:Update.Setup)) { Stop-Update 'The update did not arrive as it should, so it was not used.'; return }
    try {
        $folder = [System.IO.Path]::Combine([System.IO.Path]::GetTempPath(), "RaceMode-update-$([guid]::NewGuid().ToString('N'))")
        [void][System.IO.Directory]::CreateDirectory($folder)
        $file = [System.IO.Path]::Combine($folder, $script:Update.Setup.Name)
        [System.IO.File]::WriteAllBytes($file, $task.Result)
        Start-Process -FilePath $file -ArgumentList (Get-SetupArguments)
    } catch { Stop-Update "The update could not be started: $($_.Exception.Message)"; return }
    $script:UpdateDownload = $null
    Exit-ForUpdate
}

# The installer replaces Race Mode's files, so it has to be closed.
function Exit-ForUpdate { $script:Window.Close() }

# The installers of earlier updates are not needed any more.
function Remove-OldUpdates {
    Get-ChildItem -LiteralPath ([System.IO.Path]::GetTempPath()) -Directory -Filter 'RaceMode-update-*' -ErrorAction SilentlyContinue |
        Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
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

# The connected screens in the order they are numbered, each with its number and label.
function Get-ScreenList {
    try { $found = @([RaceScreens]::List()) } catch { Write-Log "Screens: $($_.Exception.Message)"; return }
    $ordered = @()
    foreach ($id in $script:ScreenOrder) { $ordered += @($found | Where-Object { $_.Id -eq $id }) }
    $ordered += @($found | Where-Object { $script:ScreenOrder -notcontains $_.Id } |
        Sort-Object -Property @{ Expression = { -not $_.Main } }, @{ Expression = { -not $_.Active } }, X, Y)
    $number = 0
    foreach ($screen in $ordered) {
        $number++
        $label = "Screen $number"
        if ($screen.Main) { $label = 'Main' }
        New-Object PSObject -Property @{
            Id = $screen.Id; Name = $screen.Name; Number = $number; Label = $label; Active = $screen.Active
            Main = $screen.Main; Shared = $screen.Shared; X = $screen.X; Y = $screen.Y; Width = $screen.Width; Height = $screen.Height
        }
    }
}

# Which of these screens have to change for a mode. Only the first four are ever switched.
function Get-ScreenChange($List, [string]$ModeName) {
    $off = @($Screens[$ModeName].Off | Where-Object { $_ })
    $shown = @($List | Select-Object -First 4)
    return @{
        Off = @($shown | Where-Object { $off -contains $_.Id -and $_.Active -and -not $_.Main } | ForEach-Object { $_.Id })
        On  = @($shown | Where-Object { $off -notcontains $_.Id -and -not $_.Active } | ForEach-Object { $_.Id })
    }
}

# $true if the screens that are on already match the mode.
function Test-RigScreens([string]$ModeName) {
    if (-not $script:ScreenControl) { return $true }
    $list = @(Get-ScreenList)
    if (@($list | Where-Object { $_.Shared }).Count) { return $true }
    $change = Get-ScreenChange $list $ModeName
    return ($change.Off.Count + $change.On.Count) -eq 0
}

# Turns screens on and off for a mode. Returns $true unless Windows would not do it.
function Set-RigScreens([string]$ModeName) {
    if (-not $script:ScreenControl) { return $true }
    $list = @(Get-ScreenList)
    if (@($list | Where-Object { $_.Shared }).Count) { Write-Log 'Side screens: your screens are duplicated, so none were switched.'; return $true }
    $change = Get-ScreenChange $list $ModeName
    if (($change.Off.Count + $change.On.Count) -eq 0) { Write-Log 'Side screens: already set'; return $true }
    $names = { param($ids) (@($list | Where-Object { $ids -contains $_.Id } | ForEach-Object { $_.Number }) -join ', ') }
    $what = @()
    if ($change.Off.Count) { $what += "off: $(& $names $change.Off)" }
    if ($change.On.Count) { $what += "on: $(& $names $change.On)" }
    $what = $what -join '; '

    # With the screen setting left as it is, the main screen should not change either.
    $before = Get-CurrentScreen
    try {
        $result = [RaceScreens]::Switch([string[]]$change.On, [string[]]$change.Off)
        if ($result -ne 0) { Write-Problem "Side screens: could NOT switch $what (code $result). Use Windows display settings."; return $false }
        Wait-Seconds 4
        $after = Get-ScreenChange @(Get-ScreenList) $ModeName
        if ($after.Off.Count + $after.On.Count) { Write-Problem "Side screens: Windows did not switch every screen ($what)."; return $false }
        Write-Log "Side screens: switched $what"
        if (-not $Screens[$ModeName].Screen -and (Get-CurrentScreen) -ne $before) {
            $w, $h, $hz = $before.Split(',')
            if ([RaceDisplay]::SetMode([int]$w, [int]$h, [int]$hz) -eq 0) { Wait-Seconds 3 }
        }
        return $true
    } catch {
        Write-Problem "Side screens: $($_.Exception.Message)"
        return $false
    }
}

# Moves an app's window to its screen, or to the main screen while that one is off.
function Move-AppWindow([string]$ScreenId, [long]$Window) {
    try {
        $live = @([RaceScreens]::Live())
        $target = @($live | Where-Object { $_.Id -eq $ScreenId })
        if (-not $target.Count) { $target = @($live | Where-Object { $_.Main }) }
        if (-not $target.Count) { return }
        [void][RaceScreens]::MoveTo($Window, $target[0].X, $target[0].Y, $target[0].Width, $target[0].Height)
    } catch { }
}

# Shows a big number on every screen that is on, for a few seconds.
function Show-ScreenNumbers {
    Close-ScreenNumbers
    foreach ($screen in @(Get-ScreenList | Where-Object { $_.Active })) {
        $box = [System.Windows.Markup.XamlReader]::Parse($NumberXaml)
        $box.FindName('Number').Text = "$($screen.Number)"
        if ($screen.Main) { $box.FindName('Caption').Text = 'Main' }
        $box.Show()
        $handle = (New-Object System.Windows.Interop.WindowInteropHelper($box)).Handle
        [RaceScreens]::Center($handle, $screen.X, $screen.Y, $screen.Width, $screen.Height, 320)
        $script:NumberWindows += $box
    }
    $script:NumberTimer.Stop()
    $script:NumberTimer.Start()
}

function Close-ScreenNumbers {
    foreach ($box in @($script:NumberWindows)) { try { $box.Close() } catch { } }
    $script:NumberWindows = @()
}

$NumberXaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Screen number" Width="240" Height="240" WindowStyle="None" ResizeMode="NoResize" Topmost="True"
        ShowInTaskbar="False" ShowActivated="False" Background="#111111">
  <Viewbox>
    <Border Width="240" Height="240" BorderBrush="#FFFFFF" BorderThickness="6">
      <StackPanel VerticalAlignment="Center">
        <TextBlock x:Name="Number" FontFamily="Segoe UI" FontSize="140" FontWeight="Bold" Foreground="#FFFFFF" HorizontalAlignment="Center" Margin="0,-14,0,-10"/>
        <TextBlock x:Name="Caption" FontFamily="Segoe UI" FontSize="24" Foreground="#FFFFFF" HorizontalAlignment="Center" Text=" "/>
      </StackPanel>
    </Border>
  </Viewbox>
</Window>
'@
$script:NumberWindows = @()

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

# ===================== LMU GRAPHICS =====================

# Le Mans Ultimate keeps one set of graphics settings for both VR and the monitor. With the
# box in Setup ticked, Race Mode keeps a copy for each mode and puts the right one in when you
# switch. Only the settings named here are changed. Everything else in the file stays as it was.
$LmuKeys = @('Shadows', 'Shadow Blur', 'Screen Space Ambient Occlusion', 'Headlights On Cars', 'Max Visible Vehicles',
    'Opponent Detail', 'Player Detail', 'Pitcrew Detail Level', 'Live TV Displays', 'Track Detail', 'Special FX', 'Soft Particles',
    'Environment Reflections', 'Road Reflections', 'Rain FX Quality', 'Transparency AA', 'Motion blur', 'Wind and Crowd Motion',
    'Texture Detail', 'Texture Filter', 'Max Framerate')
$LmuValue = 'true|false|-?\d+(?:\.\d+)?(?:[eE][+-]?\d+)?'
# One byte per character, so the parts that are not changed are written back exactly.
$LmuEncoding = [System.Text.Encoding]::GetEncoding(28591)

# The folder LMU is installed in, or $null. Steam's own list covers every library drive.
function Find-LmuFolder {
    if ($script:LmuFolderOverride) { $roots = @(); $folders = @($script:LmuFolderOverride) }
    else {
        $roots = @()
        try { $roots += "$((Get-ItemProperty -Path 'HKCU:\Software\Valve\Steam' -ErrorAction Stop).SteamPath)".Replace('/', '\') } catch { }
        if ($Apps['Steam'] -and $Apps['Steam'].Path -like '*.exe') { $roots += Split-Path -Parent $Apps['Steam'].Path }
        $libraries = @()
        foreach ($root in @($roots | Where-Object { $_ })) {
            $libraries += $root
            $list = [System.IO.Path]::Combine($root, 'steamapps', 'libraryfolders.vdf')
            if (-not (Test-Path -LiteralPath $list)) { continue }
            foreach ($match in [regex]::Matches((Get-Content -LiteralPath $list -Raw -Encoding UTF8), '"path"\s+"([^"]+)"')) {
                $libraries += $match.Groups[1].Value.Replace('\\', '\')
            }
        }
        $folders = @($libraries | ForEach-Object { [System.IO.Path]::Combine($_, 'steamapps', 'common', 'Le Mans Ultimate') })
    }
    foreach ($folder in $folders) {
        if (Test-Path -LiteralPath ([System.IO.Path]::Combine($folder, 'UserData', 'player', 'Settings.JSON'))) { return $folder }
    }
    return $null
}

# Where the "Graphic Options" block starts and ends. Brackets inside quoted text do not count.
function Get-LmuBlock([string]$Text) {
    $found = [regex]::Matches($Text, '"Graphic Options"\s*:\s*\{')
    if ($found.Count -ne 1) { throw 'The graphics section of Settings.JSON was not found, or is there twice.' }
    $start = $found[0].Index + $found[0].Length - 1
    $depth = 0
    foreach ($match in [regex]::Matches($Text.Substring($start), '"(?:[^"\\]|\\.)*"|\{|\}')) {
        if ($match.Value -eq '{') { $depth++ }
        elseif ($match.Value -eq '}') {
            $depth--
            if ($depth -eq 0) { return @{ Start = $start; Length = $match.Index + 1 } }
        }
    }
    throw 'The graphics section of Settings.JSON is not complete.'
}

function Get-LmuPattern([string]$Key) { return '"' + [regex]::Escape($Key) + '"\s*:\s*(?<v>' + $LmuValue + ')' }

# The graphics settings as they are in the file now.
function Read-LmuValues([string]$Text) {
    $at = Get-LmuBlock $Text
    $block = $Text.Substring($at.Start, $at.Length)
    $values = [ordered]@{}
    foreach ($key in $LmuKeys) {
        $match = [regex]::Match($block, (Get-LmuPattern $key))
        if ($match.Success) { $values[$key] = $match.Groups['v'].Value }
    }
    return $values
}

# The file's text with a saved set put in. A setting the file does not have is not added.
function Set-LmuValues([string]$Text, $Values) {
    $at = Get-LmuBlock $Text
    $block = $Text.Substring($at.Start, $at.Length)
    foreach ($key in $LmuKeys) {
        $value = "$($Values[$key])"
        if (-not $value -or $value -notmatch "^(?:$LmuValue)$") { continue }
        $match = [regex]::Match($block, (Get-LmuPattern $key))
        if (-not $match.Success) { continue }
        $part = $match.Groups['v']
        $block = $block.Substring(0, $part.Index) + $value + $block.Substring($part.Index + $part.Length)
    }
    return $Text.Substring(0, $at.Start) + $block + $Text.Substring($at.Start + $at.Length)
}

# 'VR' or 'Monitor': how LMU was started the last time it ran after $Since, from its own log.
# '' if it has not run since then, or the log does not say.
function Get-LmuLastRun([string]$Folder, [datetime]$Since) {
    try {
        $logs = [System.IO.Path]::Combine($Folder, 'UserData', 'Log')
        if (-not (Test-Path -LiteralPath $logs)) { return '' }
        $log = Get-ChildItem -LiteralPath $logs -Filter 'trace*.txt' | Sort-Object LastWriteTimeUtc -Descending | Select-Object -First 1
        if (-not $log -or $log.LastWriteTimeUtc -le $Since) { return '' }
        $line = Get-Content -LiteralPath $log.FullName -TotalCount 80 | Where-Object { $_ -match 'Command line:' } | Select-Object -First 1
        if (-not $line) { return '' }
        if ($line -match '\+(VR|XR)\b') { return 'VR' }
        return 'Monitor'
    } catch { return '' }
}

function Get-LmuStoreFile { return [System.IO.Path]::Combine($SettingsDir, 'lmu-graphics.json') }

function Read-LmuStore {
    $store = @{ InPlace = ''; Switched = [datetime]::MinValue; VR = $null; Monitor = $null }
    $file = Get-LmuStoreFile
    if (-not (Test-Path -LiteralPath $file)) { return $store }
    $saved = Get-Content -LiteralPath $file -Raw -Encoding UTF8 | ConvertFrom-Json
    $store.InPlace = "$($saved.inPlace)"
    if ($saved.switched) { $store.Switched = New-Object DateTime ([long]$saved.switched), ([DateTimeKind]::Utc) }
    foreach ($name in $ModeNames) {
        if (-not $saved.$name) { continue }
        $values = [ordered]@{}
        foreach ($item in $saved.$name.PSObject.Properties) { $values[$item.Name] = "$($item.Value)" }
        $store[$name] = $values
    }
    return $store
}

function Save-LmuStore($Store) {
    [void][System.IO.Directory]::CreateDirectory($SettingsDir)
    $data = [ordered]@{ inPlace = $Store.InPlace; switched = "$($Store.Switched.Ticks)"; VR = $Store.VR; Monitor = $Store.Monitor }
    $file = Get-LmuStoreFile
    Set-Content -LiteralPath "$file.tmp" -Value (ConvertTo-Json -InputObject $data -Depth 4) -Encoding UTF8
    Move-Item -LiteralPath "$file.tmp" -Destination $file -Force
}

# The ten newest copies of LMU's file are kept.
function Backup-LmuFile([string]$File) {
    $folder = [System.IO.Path]::Combine($SettingsDir, $LmuBackups)
    [void][System.IO.Directory]::CreateDirectory($folder)
    Copy-Item -LiteralPath $File -Destination ([System.IO.Path]::Combine($folder, "Settings-$(Get-Date -Format 'yyyyMMdd-HHmmss-fff').JSON"))
    Get-ChildItem -LiteralPath $folder -Filter 'Settings-*.JSON' | Sort-Object Name -Descending | Select-Object -Skip 10 |
        Remove-Item -Force -ErrorAction SilentlyContinue
}

function Test-LmuJson([string]$Text) {
    try {
        $bytes = $LmuEncoding.GetBytes($Text)
        [void]([System.Text.Encoding]::UTF8.GetString($bytes).TrimStart([char]0xFEFF) | ConvertFrom-Json)
        return $true
    } catch { return $false }
}

# Puts this mode's LMU graphics in. What you changed in the game is saved to the set it
# belongs to first. Only reached when no game is running (LMU rewrites the file as it closes).
function Switch-LmuGraphics([string]$ModeName) {
    if (-not $script:LmuSwap) { return }
    try {
        $folder = Find-LmuFolder
        if (-not $folder) { Write-Problem 'LMU graphics: Le Mans Ultimate was not found. Start it once, then try again.'; return }
        $file = [System.IO.Path]::Combine($folder, 'UserData', 'player', 'Settings.JSON')
        $text = $LmuEncoding.GetString([System.IO.File]::ReadAllBytes($file))
        $live = Read-LmuValues $text
        if (-not $live.Count) { Write-Problem 'LMU graphics: none of the graphics settings were found, so nothing was changed.'; return }
        $store = Read-LmuStore
        if (-not $store.VR -or -not $store.Monitor) {
            # First time: both sets start as what you have now.
            if (-not $store.VR) { $store.VR = $live }
            if (-not $store.Monitor) { $store.Monitor = $live }
            $store.InPlace = $ModeName
            $store.Switched = [datetime]::UtcNow
            Save-LmuStore $store
            Write-Log "LMU graphics: saved what you have now for both modes. Change them in the game and each mode keeps its own."
            return
        }
        $ran = Get-LmuLastRun $folder $store.Switched
        if ($store.InPlace -eq $ModeName) {
            # Nothing to put in, but what you changed is kept now, in case LMU is run in the other
            # mode before the next switch.
            if ($ran -eq $ModeName) { $store[$ModeName] = $live; Save-LmuStore $store }
            return
        }
        # Saved back only if LMU was really last run in the mode whose set is in.
        if ($ran -and ($ran -eq $store.InPlace -or -not $store.InPlace)) { $store[$ran] = $live }
        elseif ($ran) { Write-Log "LMU graphics: LMU was last run in $ran while the $($store.InPlace) graphics were in, so nothing was saved from it." }
        $next = Set-LmuValues $text $store[$ModeName]
        if ($next -cne $text) {
            if ((Test-LmuJson $text) -and -not (Test-LmuJson $next)) { throw 'The change would have damaged Settings.JSON.' }
            Backup-LmuFile $file
            [System.IO.File]::WriteAllBytes("$file.racemode", $LmuEncoding.GetBytes($next))
            Move-Item -LiteralPath "$file.racemode" -Destination $file -Force
        }
        $store.InPlace = $ModeName
        $store.Switched = [datetime]::UtcNow
        Save-LmuStore $store
        Write-Log "LMU graphics: $ModeName settings are in."
    } catch { Write-Problem "LMU graphics were not changed: $($_.Exception.Message)" }
}

# Switched off in Setup: which set is in is no longer known, but both saved sets are kept.
function Reset-LmuInPlace {
    try {
        if (-not (Test-Path -LiteralPath (Get-LmuStoreFile))) { return }
        $store = Read-LmuStore
        $store.InPlace = ''
        Save-LmuStore $store
    } catch { Write-Log "Could not update the saved LMU graphics: $($_.Exception.Message)" }
}

# ===================== PROBLEM REPORT =====================

# Takes your Windows user name and PC name out of text that will be shared.
function Hide-Personal([string]$Text) {
    if ($env:USERPROFILE) {
        $Text = $Text -ireplace [regex]::Escape($env:USERPROFILE.Replace('\', '\\')), 'C:\\Users\\USER'
        $Text = $Text -ireplace [regex]::Escape($env:USERPROFILE), 'C:\Users\USER'
    }
    foreach ($pair in @(@($env:USERNAME, 'USER'), @($env:COMPUTERNAME, 'PC'))) {
        if ($pair[0] -and $pair[0].Length -ge 3) { $Text = $Text -ireplace "(?<![A-Za-z0-9])$([regex]::Escape($pair[0]))(?![A-Za-z0-9])", $pair[1] }
    }
    return $Text
}

# Puts a zip on the Desktop with what is needed to help: nothing is sent anywhere.
function New-ProblemReport {
    $info = @("Race Mode $AppVersion, $StyleName style, $(Get-Date -Format 'yyyy-MM-dd HH:mm')", "Windows $([Environment]::OSVersion.Version)")
    try { $info += "Processor: $((Get-CimInstance Win32_Processor | Select-Object -First 1).Name)" } catch { }
    try { $info += @(Get-CimInstance Win32_VideoController | ForEach-Object { "Graphics: $($_.Name), driver $($_.DriverVersion)" }) } catch { }
    try { $info += "Memory: $([math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB)) GB" } catch { }
    try { $info += "Main screen: $(Format-Screen (Get-CurrentScreen)), scaling $(Get-CurrentScale)%" } catch { }
    $info += "Last mode: $(Get-LastMode)"
    $where = $script:ReportFolder
    if (-not $where) { $where = [Environment]::GetFolderPath('Desktop') }
    $work = [System.IO.Path]::Combine([System.IO.Path]::GetTempPath(), "RaceModeReport-$([guid]::NewGuid().ToString('N'))")
    $zip = [System.IO.Path]::Combine($where, "RaceMode-report-$(Get-Date -Format 'yyyyMMdd-HHmmss').zip")
    try {
        [void][System.IO.Directory]::CreateDirectory($work)
        Set-Content -LiteralPath ([System.IO.Path]::Combine($work, 'pc.txt')) -Value (Hide-Personal ($info -join [Environment]::NewLine)) -Encoding UTF8
        foreach ($name in 'last-run-log.txt', 'settings.json') {
            $from = [System.IO.Path]::Combine($SettingsDir, $name)
            if (-not (Test-Path -LiteralPath $from)) { continue }
            Set-Content -LiteralPath ([System.IO.Path]::Combine($work, $name)) -Value (Hide-Personal (Get-Content -LiteralPath $from -Raw -Encoding UTF8)) -Encoding UTF8
        }
        Compress-Archive -Path ([System.IO.Path]::Combine($work, '*')) -DestinationPath $zip -Force
    } finally { Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue }
    Write-Log "Report saved: $(Split-Path -Leaf $zip)"
    Write-Log 'Nothing was sent. Look through it, then attach it to your post in the Race Mode Discord.'
    return $zip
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
    $fresh = Test-FreshStart

    # Right after the PC has started, going on with the mode you were in still closes what is not
    # part of the rig.
    if ($fresh -and (Get-LastMode) -eq $ModeName) {
        Set-ModeUsed
        Stop-AiApps
        if ($ModeName -eq 'Monitor') { Stop-VrApps 'CloseSwitch' $keys }
    }

    # Back from "Switch VR to Monitor": the apps are still this mode's. Set the screen, close nothing.
    if ((Test-ScreenOnly) -and (Get-LastMode) -eq $ModeName) {
        Switch-LmuGraphics $ModeName
        $sidesOk = Set-RigScreens $ModeName
        if ((Set-RigDisplay $want) -and $sidesOk) { Set-LastMode $ModeName }
        $missing = @($keys | Where-Object { -not (Test-AppRunning $Apps[$_] $targets[$_]) })
        if ($missing.Count) {
            Write-Log 'Opening only what is not running:'
            Open-RigApps $missing $targets $ModeName
        }
        return
    }

    # Already in this mode: close nothing and leave the screen alone. Only open what is not running.
    if ((Get-LastMode) -eq $ModeName -and (-not $want.Screen -or (Get-CurrentScreen) -eq $want.Screen) -and (Test-RigScreens $ModeName)) {
        Switch-LmuGraphics $ModeName
        $missing = @($keys | Where-Object { -not (Test-AppRunning $Apps[$_] $targets[$_]) })
        if ($missing.Count -eq 0) { Write-Log "Already in $ModeName mode. Nothing to do."; return }
        Write-Log "Already in $ModeName mode. Opening only what is not running:"
        Open-RigApps $missing $targets $ModeName
        return
    }
    # Right after the PC has started, whatever is open (SimHub starting with Windows, for example)
    # was not opened by a mode, so nothing is closed. Closing is for changing mode.
    # Whatever was still being tidied away belongs to the mode being left.
    $script:MinWatch.Clear()
    Set-LastMode ''

    if ($fresh) { Write-Log 'Just started, so apps that are already open are left open.' }
    else { Stop-Apps 'CloseSwitch' }
    # AI apps are not part of the rig, so these are closed even right after the PC has started.
    Stop-AiApps
    # Headset software has no use on the monitor. Apps that Monitor mode opens are left alone.
    if ($ModeName -eq 'Monitor') { Stop-VrApps 'CloseSwitch' $keys }
    Switch-LmuGraphics $ModeName
    $sidesOk = Set-RigScreens $ModeName
    $screenOk = (Set-RigDisplay $want) -and $sidesOk
    if (-not $screenOk) { Write-Log 'Opening your apps anyway.' }

    if ($keys.Count) { Write-Log 'Opening apps:' }
    Open-RigApps $keys $targets $ModeName
    if ($screenOk) { Set-LastMode $ModeName }

    if ($script:Problems) { Write-Log "Finished with $($script:Problems) problem(s). See above." }
    else { Write-Log 'READY TO RACE.' }
}

# The Monitor screen settings and nothing else: no app is opened or closed.
function Invoke-SwitchScreen {
    if (-not (Test-Ready)) { return }
    Write-Log '--- Switch VR to Monitor (screen only) ---'
    $want = $Screens['Monitor']
    if (-not $want.Screen -and -not $want.Scale -and -not $script:ScreenControl) {
        Write-Problem 'No Monitor screen settings are saved. Choose them in Setup. Nothing was changed.'
        return
    }
    Set-ScreenOnly
    Switch-LmuGraphics 'Monitor'
    $sidesOk = Set-RigScreens 'Monitor'
    if ((Set-RigDisplay $want) -and $sidesOk) { Write-Log 'Your Monitor screen settings are on. No apps were opened or closed.' }
}

# End of session: close the apps and leave them closed. Screen and PC are left alone.
function Invoke-CloseAll {
    if (-not (Test-Ready)) { return }
    Write-Log '--- Close all apps ---'
    $script:MinWatch.Clear()
    Set-LastMode ''
    Stop-Apps 'CloseAll'
    Stop-VrApps 'CloseAll'
    Stop-AiApps
}

# ===================== CLOSE ALL: ASK ABOUT THE SCREEN =====================

# Drawn with the current style's own colors and buttons.
$CloseChoiceXaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Close All Apps" SizeToContent="WidthAndHeight" ResizeMode="NoResize" WindowStyle="None"
        WindowStartupLocation="CenterOwner" ShowInTaskbar="False" UseLayoutRounding="True">
  <Border Background="{DynamicResource Back}" BorderBrush="{DynamicResource Lime}" BorderThickness="2" Padding="26,22">
    <StackPanel Width="380">
      <TextBlock Text="Close All Apps" FontSize="21" FontWeight="Bold" Foreground="{DynamicResource Text}"/>
      <TextBlock Text="Switch your screen back to Monitor too?" FontSize="14" TextWrapping="Wrap" Margin="0,4,0,18" Foreground="{DynamicResource Text}"/>
      <Button x:Name="BothButton" Style="{DynamicResource Primary}" Height="46" Content="Close apps and switch to Monitor screen"/>
      <Button x:Name="OnlyButton" Style="{DynamicResource Pill}" Height="44" Margin="0,10,0,0" Content="Just close apps"/>
      <Button x:Name="NoButton" Style="{DynamicResource Pill}" Height="36" Margin="0,10,0,0" Content="Cancel" IsCancel="True"/>
    </StackPanel>
  </Border>
</Window>
'@

function Test-MonitorScreenSaved {
    $want = $Screens['Monitor']
    return [bool]($want.Screen -or $want.Scale -or $script:ScreenControl)
}

# $true while the screen is set up for VR. The question is only asked then.
function Test-InVr {
    if (Test-ScreenOnly) { return $false }        # already switched to the Monitor screen
    $last = Get-LastMode
    if ($last) { return ($last -eq 'VR') }
    # Close All forgets the mode, so look at the screen itself.
    $vr = $Screens['VR']
    $monitor = $Screens['Monitor']
    if ($vr.Screen -and $vr.Screen -ne $monitor.Screen) { return ((Get-CurrentScreen) -eq $vr.Screen) }
    if ($vr.Scale -and $vr.Scale -ne $monitor.Scale) { return ("$(Get-CurrentScale)" -eq "$($vr.Scale)") }
    return $false
}

# The question box, not yet shown, and where the answer lands: 'Switch' (close the apps, then
# the Monitor screen), 'Close' (apps only) or '' (cancelled).
function New-CloseBox {
    $box = [System.Windows.Markup.XamlReader]::Parse($CloseChoiceXaml)
    $box.Resources.MergedDictionaries.Add($script:Window.Resources)
    $box.FontFamily = $script:Window.FontFamily
    $pick = @{ Value = '' }
    $box.FindName('BothButton').Add_Click({ $pick.Value = 'Switch'; $box.Close() }.GetNewClosure())
    $box.FindName('OnlyButton').Add_Click({ $pick.Value = 'Close'; $box.Close() }.GetNewClosure())
    $box.FindName('NoButton').Add_Click({ $box.Close() }.GetNewClosure())
    Initialize-Dialog @('BothButton', 'OnlyButton', 'NoButton' | ForEach-Object { $box.FindName($_) })
    return @{ Window = $box; Pick = $pick }
}

function Read-CloseChoice {
    $ask = New-CloseBox
    $ask.Window.Owner = $script:Window
    $ask.Window.Topmost = $true          # the taskbar icon opens both at once
    [void]$ask.Window.ShowDialog()
    return $ask.Pick.Value
}

# The Close All Apps card and desktop icon. $false if it was cancelled.
function Start-CloseAll {
    $choice = 'Close'
    # Asked in VR only. Nothing to ask without Monitor screen settings, and with a game running
    # nothing happens anyway.
    if ((Test-InVr) -and (Test-MonitorScreenSaved) -and -not (Get-RunningGame)) { $choice = Read-CloseChoice }
    if (-not $choice) { return $false }
    $alsoScreen = ($choice -eq 'Switch')
    [void](Invoke-Locked { Invoke-CloseAll; if ($alsoScreen) { Invoke-SwitchScreen } } 'Closing apps...')
    return $true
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
    $list = @(Get-ScreenList)
    if ($list.Count -gt 1) {
        foreach ($screen in $list) {
            $state = 'off'
            if ($screen.Active) { $state = "on, $($screen.Width) x $($screen.Height)" }
            Write-Log "  Screen $($screen.Number) $($screen.Name): $state"
        }
    }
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
    if ($script:CloseAi) {
        $ai = @(Get-AiProcesses)
        if ($ai.Count) { Write-Log "AI apps running now, closed on a switch and on Close All: $((@($ai | ForEach-Object { Get-AiLabel $_ }) | Sort-Object -Unique) -join ', ')" }
    }
    if ($script:CloseVr) {
        $vr = @(Get-VrProcesses @())
        if ($vr.Count) { Write-Log "VR apps running now, closed on Monitor Gaming and on Close All: $((@($vr | ForEach-Object { Get-VrLabel $_ }) | Sort-Object -Unique) -join ', ')" }
    }
    if ($script:LmuSwap) {
        if (Find-LmuFolder) {
            $in = ''
            try { $in = (Read-LmuStore).InPlace } catch { }
            if ($in) { Write-Log "LMU graphics: found. The $in settings are in." } else { Write-Log 'LMU graphics: found. They are saved on your next mode switch.' }
        } else { Write-Log 'LMU graphics: Le Mans Ultimate was NOT FOUND.' }
    }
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

# Name of each shortcut and what it tells Race Mode to do.
$Shortcuts = [ordered]@{ 'Race Mode' = ''; 'VR Gaming' = 'VR'; 'Monitor Gaming' = 'Monitor'; 'Switch VR to Monitor' = 'Screen'; 'Close All Apps' = 'Close' }

# How Race Mode is started: its own program when it was installed, PowerShell in the zip version.
function Get-StartCommand([string]$Arguments) {
    if (Test-Path -LiteralPath $AppExe) { return @{ File = $AppExe; Arguments = $Arguments; Window = 'Normal'; Style = 1 } }
    # PowerShell brings a window of its own, which has to stay out of sight.
    return @{
        Window = 'Hidden'
        Style = 7
        File = [System.IO.Path]::Combine($env:SystemRoot, 'System32\WindowsPowerShell\v1.0\powershell.exe')
        Arguments = "-NoProfile -ExecutionPolicy Bypass -STA -WindowStyle Hidden -File `"$AppScript`" $Arguments".Trim()
    }
}

# Fills in a shortcut. Returns $true if anything in it had to change.
function Set-Shortcut($Link, [string]$Name) {
    $what = ''
    if ($Shortcuts[$Name]) { $what = "-Run $($Shortcuts[$Name])" }
    $start = Get-StartCommand $what
    $icon = Join-Path $StyleDir "Icons\$Name $IconTag.ico"
    $look = $Link.IconLocation
    if (Test-Path -LiteralPath $icon) { $look = "$icon,0" }
    if ($Link.TargetPath -eq $start.File -and $Link.Arguments -ceq $start.Arguments -and $Link.IconLocation -eq $look -and $Link.WindowStyle -eq $start.Style) { return $false }
    $Link.TargetPath = $start.File
    $Link.Arguments = $start.Arguments
    $Link.WorkingDirectory = $PSScriptRoot
    $Link.WindowStyle = $start.Style
    $Link.IconLocation = $look
    return $true
}

function New-DesktopShortcut {
    $shell = New-Object -ComObject WScript.Shell
    foreach ($name in $Shortcuts.Keys) {
        $file = Join-Path ([Environment]::GetFolderPath('Desktop')) "$name.lnk"
        $link = $shell.CreateShortcut($file)
        [void](Set-Shortcut $link $name)
        $link.Save()
        [RaceShell]::Refresh($file)
    }
    Write-Log 'Five desktop shortcuts created. Keep the Race Mode folder where it is.'
    if ($script:Ui) { Set-PinHelp $true }
}

# Where Race Mode's shortcuts can be: the desktop and the taskbar.
function Get-ShortcutPlaces {
    [Environment]::GetFolderPath('Desktop')
    if ($env:APPDATA) { [System.IO.Path]::Combine($env:APPDATA, 'Microsoft\Internet Explorer\Quick Launch\User Pinned\TaskBar') }
}

# The shortcut a file is, by what it starts, or $null if it is not one of this copy of Race Mode.
function Get-ShortcutName($Link) {
    if ($Link.TargetPath -ne $AppExe -and "$($Link.Arguments)".IndexOf("`"$AppScript`"", [StringComparison]::OrdinalIgnoreCase) -lt 0) { return $null }
    $what = ''
    if ("$($Link.Arguments)" -match '-Run\s+(\S+)') { $what = $Matches[1] }
    return ($Shortcuts.Keys | Where-Object { $Shortcuts[$_] -eq $what } | Select-Object -First 1)
}

# After an update or a new style: the shortcuts you have, on the desktop and pinned to the taskbar,
# are brought up to date where they are. None are added. Returns how many were changed.
function Update-Shortcuts {
    $now = "$AppVersion|$StyleName|$(Test-Path -LiteralPath $AppExe)"
    $note = [System.IO.Path]::Combine($SettingsDir, 'shortcuts.txt')
    if ("$(Get-Content -LiteralPath $note -TotalCount 1 -ErrorAction SilentlyContinue)" -eq $now) { return 0 }
    $count = 0
    $shell = New-Object -ComObject WScript.Shell
    foreach ($folder in @(Get-ShortcutPlaces)) {
        foreach ($file in @(Get-ChildItem -LiteralPath $folder -File -Filter '*.lnk' -ErrorAction SilentlyContinue)) {
            try {
                $link = $shell.CreateShortcut($file.FullName)
                $name = Get-ShortcutName $link
                if (-not $name -or -not (Set-Shortcut $link $name)) { continue }
                $link.Save()
                [RaceShell]::Refresh($file.FullName)
                $count++
            } catch { Write-Log "Could not update the shortcut $($file.BaseName): $($_.Exception.Message)" }
        }
    }
    try { Set-Content -LiteralPath $note -Value $now -Encoding UTF8 } catch { }
    return $count
}

# ===================== WINDOW =====================

# A style is how Race Mode looks: its screen layout, colors, pictures and desktop icons, in
# a folder of its own under Styles. Every style does exactly the same things. The files in
# there are part of the program, so only use styles that came with Race Mode.
$DefaultStyle = 'Minimalist'
$StylesDir = Join-Path $PSScriptRoot 'Styles'

# The order styles are shown in. A style not listed here comes after these, by name.
$StyleOrder = 'Minimalist', 'Lap Data', 'Dash', 'Telemetry', 'Carbon', 'Timing Tower', '80s Dash', 'Flag Wave', 'Tachometer', 'Neon Night'

function Get-StyleNames {
    $found = @(Get-ChildItem -LiteralPath $StylesDir -Directory |
        Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName 'style.ps1') } |
        ForEach-Object { $_.Name })
    $StyleOrder | Where-Object { $found -contains $_ }
    $found | Where-Object { $StyleOrder -notcontains $_ } | Sort-Object
}

# The newest copy of a saved file among the places settings can be kept, or $null. For what is
# needed before the window shows, when it is not known yet which of those places is in use.
function Find-SavedFile([string]$Name) {
    $newest = $null
    foreach ($folder in @($SettingsDir) + @($OtherSettingsDirs)) {
        try {
            $item = Get-Item -LiteralPath (Join-Path $folder $Name) -ErrorAction Stop
            if (-not $newest -or $item.LastWriteTime -gt $newest.LastWriteTime) { $newest = $item }
        } catch { }
    }
    if ($newest) { return $newest.FullName }
    return $null
}

function Read-StyleChoice {
    $file = Find-SavedFile 'style.txt'
    if ($file) { try { return "$(Get-Content -LiteralPath $file -TotalCount 1)".Trim() } catch { } }
    return ''
}

function Save-StyleChoice([string]$Name) {
    [void][System.IO.Directory]::CreateDirectory($SettingsDir)
    Set-Content -LiteralPath (Join-Path $SettingsDir 'style.txt') -Value $Name -Encoding UTF8
}

if (-not $StyleName) { $StyleName = Read-StyleChoice }
$stylesFound = @(Get-StyleNames | Where-Object { $_ -eq $StyleName })
if ($stylesFound.Count) { $StyleName = $stylesFound[0] } else { $StyleName = $DefaultStyle }

try {
    $StyleDir = Join-Path $StylesDir $StyleName
    . (Join-Path $StyleDir 'style.ps1')
    $script:Window = [System.Windows.Markup.XamlReader]::Parse($MainXaml)
} catch {
    # A style that cannot load must not lock you out of the app.
    if ($NoShow -or $StyleName -eq $DefaultStyle) { throw }
    $StyleName = $DefaultStyle
    $StyleDir = Join-Path $StylesDir $StyleName
    . (Join-Path $StyleDir 'style.ps1')
    $script:Window = [System.Windows.Markup.XamlReader]::Parse($MainXaml)
}

$script:Ui = @{}
foreach ($name in @('TitleBar','MinButton','CloseButton','HomePage','Cards','VrCard','VrImage','VrSimName','VrDetail','VrBadge',
        'MonitorCard','MonitorImage','MonitorSimName','MonitorDetail','MonitorBadge','SwitchCard','CloseCard','CloseImage','StatusText','Progress','LogBox',
        'Tools','SetupButton','ShortcutButton','CheckButton','SetupPage','SetupIntro','VrScreen','VrScale','VrSim','VrSimHint',
        'MonitorScreen','MonitorScale','MonitorSim','MonitorSimHint','AddButton','FindButton','AppScroll','AppList','SaveButton','CancelButton',
        'ProfilesButton','ProfilePage','ProfileList','ProfileDoneButton','HelpButton','FindPage','SearchHint','SearchBox','FindScroll','FindList','BackButton','OtherButton',
        'AdminPage','AdminTitle','AdminText','AdminFixNote','AdminLeaveButton','AdminCloseButton','AdminFixButton','AdminShowButton',
        'VrTitle','MonitorTitle','LogPanel','VrPanel','MonitorPanel','SearchPanel','AdminPanel','LightBox','MatchBox',
        'UpdateButton','UpdateBox','AiBox','VrBox','AppsTab','LogTab','StatusScroll','StatusList','StatusEmpty','Surface',
        'LogCard','LogRow','PinHelp','StyleLabel','StylePick','StylePage','StyleGrid','StyleBackButton',
        'VrScreensLabel','VrScreens','MonitorScreensLabel','MonitorScreens','ScreenNote','ScreenNoteText','NumbersButton','AppHead','OpensHead',
        'LmuBox','ReportButton')) {
    $script:Ui[$name] = $script:Window.FindName($name)
}

# ---------------- fitting the screen ----------------

# The window is drawn for 880 x 700. Setup opens taller where the screen has room for it, so
# that more of your apps show at once. Where the screen has little
# room (a low resolution or a high Windows scaling) everything is drawn smaller by the same
# amount, so that nothing is cut off and there is still space around the window.
$DesignWidth = 880
$DesignHeight = 700
$ScreenShare = 0.9           # the most of the width or height the window may take
$MinScale = 0.6              # the smallest you can drag it to, on a screen with room for that
$MaxScale = 2.0
$script:FitStamp = $null
$script:UserScale = $null    # the size you dragged the window to, as a share of the design size
$script:Scale = 1.0          # what it is drawn at now
$script:Extra = 0.0          # how much taller than the design it is now, before scaling
$script:Page = 'Home'        # 'Setup' while Setup, or a screen opened from it, shows
$script:UserExtra = @{ Home = $null; Setup = $null }     # the extra height you dragged each one to
$script:SetupExtra = 0.0     # what Setup needs to show $SetupRows apps
$MinExtra = @{ Home = 0; Setup = -90 }
$SetupRows = 8
$script:AreaOverride = $null      # used by the self-test
$script:Drag = $null

function Get-FitScale([double]$Width, [double]$Height) {
    $wide = $Width * $ScreenShare / $DesignWidth
    $high = $Height * $ScreenShare / $DesignHeight
    return [math]::Min(1.0, [math]::Min($wide, $high))
}

# The most the window may be drawn at on a work area of this size.
function Get-MaxScale([double]$Width, [double]$Height) {
    $wide = $Width * $ScreenShare / $DesignWidth
    $high = $Height * $ScreenShare / $DesignHeight
    return [math]::Min($MaxScale, [math]::Min($wide, $high))
}

# The size you dragged the window to is kept in the Settings folder.
function Read-WindowScale {
    $file = Find-SavedFile 'window-size.txt'
    try {
        if ($file) {
            $text = "$(Get-Content -LiteralPath $file -TotalCount 1)".Trim()
            $value = [double]::Parse($text, [System.Globalization.CultureInfo]::InvariantCulture)
            if ($value -ge 0.3 -and $value -le $MaxScale) { return $value }
        }
    } catch { }
    return $null
}

function Save-WindowScale($Scale) {
    $file = Join-Path $SettingsDir 'window-size.txt'
    try {
        if ($null -eq $Scale) { if (Test-Path -LiteralPath $file) { Remove-Item -LiteralPath $file -Force } }
        else {
            [void][System.IO.Directory]::CreateDirectory($SettingsDir)
            Set-Content -LiteralPath $file -Value ([string]::Format([System.Globalization.CultureInfo]::InvariantCulture, '{0:0.###}', $Scale)) -Encoding UTF8
        }
    } catch { }
}

# The heights you dragged the main screen and Setup to, kept next to it: one "Name number" on each line.
function Read-WindowHeights {
    $found = @{ Home = $null; Setup = $null }
    $file = Find-SavedFile 'window-height.txt'
    if (-not $file) { return $found }
    try {
        foreach ($line in @(Get-Content -LiteralPath $file -ErrorAction Stop)) {
            $name, $text = "$line".Trim() -split '\s+', 2
            if (-not $found.ContainsKey("$name")) { continue }
            $value = [double]::Parse($text, [System.Globalization.CultureInfo]::InvariantCulture)
            if ($value -ge $MinExtra[$name] -and $value -le 5000) { $found[$name] = $value }
        }
    } catch { }
    return $found
}

function Save-WindowHeights {
    $file = Join-Path $SettingsDir 'window-height.txt'
    try {
        $lines = @(foreach ($name in 'Home', 'Setup') {
            if ($null -ne $script:UserExtra[$name]) { [string]::Format([System.Globalization.CultureInfo]::InvariantCulture, '{0} {1:0}', $name, $script:UserExtra[$name]) }
        })
        if ($lines.Count) {
            [void][System.IO.Directory]::CreateDirectory($SettingsDir)
            Set-Content -LiteralPath $file -Value $lines -Encoding UTF8
        } elseif (Test-Path -LiteralPath $file) { Remove-Item -LiteralPath $file -Force }
    } catch { }
}

# How much taller than the design the screen that shows may be on a work area of this height.
function Get-ExtraHeight([double]$Height, [double]$Scale) {
    $want = $script:UserExtra[$script:Page]
    if ($null -eq $want) { $want = $(if ($script:Page -eq 'Setup') { $script:SetupExtra } else { 0 }) }
    if ($want -le 0) { return [math]::Max($MinExtra[$script:Page], $want) }
    return [math]::Max(0, [math]::Min($want, $Height * $ScreenShare / $Scale - $DesignHeight))
}

function Set-WindowShape([double]$Scale, [double]$Extra) {
    $script:Scale = $Scale
    $script:Extra = $Extra
    $script:Ui.Surface.LayoutTransform = New-Object System.Windows.Media.ScaleTransform($Scale, $Scale)
    $script:Window.Width = [math]::Floor($DesignWidth * $Scale)
    $script:Window.Height = [math]::Floor(($DesignHeight + $Extra) * $Scale)
}

# Sizes the window for a work area of this size. Returns the scale used.
function Set-WindowSize([double]$Width, [double]$Height) {
    $scale = Get-FitScale $Width $Height
    if ($null -ne $script:UserScale) {
        # Your size, kept within what this screen has room for.
        $most = Get-MaxScale $Width $Height
        $least = [math]::Min($MinScale, $most)
        $scale = [math]::Max($least, [math]::Min($most, $script:UserScale))
    }
    Set-WindowShape $scale (Get-ExtraHeight $Height $scale)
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
# it stays where it is, and is only nudged back on screen if its size had to change. With -Grow
# a change of height is shared between the top and the bottom.
function Set-WindowFit([switch]$Center, [switch]$Grow) {
    if ($script:AreaOverride) { [void](Set-WindowSize $script:AreaOverride.Width $script:AreaOverride.Height); return }
    $handle = Get-WindowHandle
    $source = [System.Windows.PresentationSource]::FromVisual($script:Window)
    if ($handle -eq [IntPtr]::Zero -or -not $source) { return }
    $dpi = $source.CompositionTarget.TransformToDevice.M11
    $area = [System.Windows.Forms.Screen]::FromHandle($handle).WorkingArea
    $left = $area.X / $dpi
    $top = $area.Y / $dpi
    $width = $area.Width / $dpi
    $height = $area.Height / $dpi
    $before = @{ Width = $script:Window.Width; Height = $script:Window.Height }
    [void](Set-WindowSize $width $height)
    if ($Center) {
        $script:Window.Left = $left + ($width - $script:Window.Width) / 2
        $script:Window.Top = $top + ($height - $script:Window.Height) / 2
    } elseif ($script:Window.Width -ne $before.Width -or $script:Window.Height -ne $before.Height) {
        $newTop = $script:Window.Top
        if ($Grow) { $newTop -= ($script:Window.Height - $before.Height) / 2 }
        $script:Window.Left = [math]::Max($left, [math]::Min($script:Window.Left, $left + $width - $script:Window.Width))
        $script:Window.Top = [math]::Max($top, [math]::Min($newTop, $top + $height - $script:Window.Height))
    }
    $script:FitStamp = Get-DisplayStamp
}

# The extra height Setup needs to show $SetupRows apps, measured from how it is laid out now.
function Get-SetupExtra {
    $script:Window.UpdateLayout()
    $room = $script:Ui.AppScroll.ViewportHeight
    if ($room -le 0) { return $script:SetupExtra }
    $row = $script:Ui.AppList.Children | Select-Object -First 1
    $each = 38
    $gap = 4
    if ($row) { $each = $row.Height + $row.Margin.Bottom; $gap = $row.Margin.Bottom }
    return [math]::Max(0, [math]::Ceiling($SetupRows * $each - $gap - $room + $script:Extra))
}

# Setup has a height of its own. Going back to the main screen puts the window back where it was.
function Set-WindowPage([string]$Name) {
    if ($script:Page -eq $Name) { return }
    try {
        if ($Name -eq 'Setup') { $script:SetupExtra = Get-SetupExtra }
        $script:Page = $Name
        $top = $script:Window.Top
        $from = $script:GrownFrom
        Set-WindowFit -Grow
        if ($Name -eq 'Setup') { $script:GrownFrom = @{ Top = $top; Now = $script:Window.Top } }
        elseif ($from -and [math]::Abs($top - $from.Now) -lt 0.5) { $script:Window.Top = $from.Top }
    } catch { $script:Page = $Name }
}
$script:GrownFrom = $null

# Refits only after something has changed, so a window you moved stays where you put it.
function Update-WindowFit {
    if (-not $script:FitStamp -or $script:Window.WindowState -ne 'Normal') { return }
    # Not while the window is being dragged.
    if ([System.Windows.Forms.Control]::MouseButtons -ne [System.Windows.Forms.MouseButtons]::None) { return }
    $stamp = Get-DisplayStamp
    if ($stamp.Main -ne $script:FitStamp.Main) { Set-WindowFit -Center }
    elseif ($stamp.Here -ne $script:FitStamp.Here) { Set-WindowFit }
}

# ---------------- dragging the edges ----------------

# The window has no frame of its own, so thin invisible strips along its edges and corners
# take the drag. The top and bottom edges make it taller or shorter, which shows more or less of
# the lists. The sides and corners keep its shape: everything in it grows or shrinks together,
# as it already does on a small screen.
function Start-ResizeDrag([string]$Direction) {
    $handle = Get-WindowHandle
    $source = [System.Windows.PresentationSource]::FromVisual($script:Window)
    if ($handle -eq [IntPtr]::Zero -or -not $source -or $script:Window.WindowState -ne 'Normal') { return $false }
    $dpi = $source.CompositionTarget.TransformToDevice.M11
    $area = [System.Windows.Forms.Screen]::FromHandle($handle).WorkingArea
    $mouse = [System.Windows.Forms.Control]::MousePosition
    $script:Drag = New-DragState $Direction ($area.Width / $dpi) ($area.Height / $dpi)
    $script:Drag.Dpi = $dpi
    $script:Drag.X = $mouse.X / $dpi
    $script:Drag.Y = $mouse.Y / $dpi
    return $true
}

# How the window is now, and how far it may be dragged on a work area of this size.
function New-DragState([string]$Direction, [double]$Width, [double]$Height) {
    $most = [math]::Min((Get-MaxScale $Width $Height), $Height * $ScreenShare / ($DesignHeight + $script:Extra))
    return @{
        Direction = $Direction; Scale = $script:Scale; Extra = $script:Extra; Moved = $false
        Left = $script:Window.Left; Top = $script:Window.Top; Width = $script:Window.Width; Height = $script:Window.Height
        Most = $most; Least = [math]::Min($MinScale, $most); MostExtra = $Height * $ScreenShare / $script:Scale - $DesignHeight
    }
}

function Update-ResizeDrag {
    $drag = $script:Drag
    if (-not $drag) { return }
    $mouse = [System.Windows.Forms.Control]::MousePosition
    Set-DragSize ($mouse.X / $drag.Dpi - $drag.X) ($mouse.Y / $drag.Dpi - $drag.Y)
}

# The size for the mouse having moved this far since the drag began.
function Set-DragSize([double]$MoveX, [double]$MoveY) {
    $drag = $script:Drag
    # A click on an edge, or a hand that is not quite still, is not a drag.
    if (-not $drag.Moved -and [math]::Abs($MoveX) -lt 3 -and [math]::Abs($MoveY) -lt 3) { return }
    $drag.Moved = $true
    $scale = $drag.Scale
    $extra = $drag.Extra
    if ($drag.Direction -eq 'T' -or $drag.Direction -eq 'B') {
        $height = $drag.Height + $(if ($drag.Direction -eq 'B') { $MoveY } else { -$MoveY })
        $extra = [math]::Max($MinExtra[$script:Page], [math]::Min($drag.MostExtra, $height / $scale - $DesignHeight))
        $script:UserExtra[$script:Page] = $extra
    } else {
        $byWidth = ($drag.Width + $(if ($drag.Direction.Contains('R')) { $MoveX } else { -$MoveX })) / $DesignWidth
        $scale = $byWidth
        if ($drag.Direction.Length -gt 1) {
            $byHeight = ($drag.Height + $(if ($drag.Direction.Contains('B')) { $MoveY } else { -$MoveY })) / ($DesignHeight + $extra)
            $scale = ($byWidth + $byHeight) / 2
        }
        $scale = [math]::Max($drag.Least, [math]::Min($drag.Most, $scale))
        $script:UserScale = $scale
    }
    Set-WindowShape $scale $extra
    # Dragging the left or top edge keeps the opposite edge where it is.
    if ($drag.Direction.Contains('L')) { $script:Window.Left = $drag.Left + $drag.Width - $script:Window.Width }
    if ($drag.Direction.Contains('T')) { $script:Window.Top = $drag.Top + $drag.Height - $script:Window.Height }
}

function Stop-ResizeDrag {
    if (-not $script:Drag) { return }
    $moved = $script:Drag.Moved
    $script:Drag = $null
    if (-not $moved) { return }
    Save-WindowScale $script:UserScale
    Save-WindowHeights
}

# Double-click an edge to go back to the usual size.
function Reset-WindowSize {
    $script:Drag = $null
    $script:UserScale = $null
    $script:UserExtra = @{ Home = $null; Setup = $null }
    Save-WindowScale $null
    Save-WindowHeights
    Set-WindowFit -Grow
}

function Add-ResizeHandles {
    $inner = $script:Window.Content
    if (-not $inner) { return }
    $script:Window.Content = $null
    $wrap = New-Object System.Windows.Controls.Grid
    [void]$wrap.Children.Add($inner)
    # Almost, but not quite, see-through: a fully clear strip would let clicks fall through.
    $glass = New-Object System.Windows.Media.SolidColorBrush([System.Windows.Media.Color]::FromArgb(1, 0, 0, 0))
    $edge = 6
    $corner = 16
    $L = [System.Windows.HorizontalAlignment]::Left; $R = [System.Windows.HorizontalAlignment]::Right; $HS = [System.Windows.HorizontalAlignment]::Stretch
    $T = [System.Windows.VerticalAlignment]::Top; $B = [System.Windows.VerticalAlignment]::Bottom; $VS = [System.Windows.VerticalAlignment]::Stretch
    $cursors = [System.Windows.Input.Cursors]
    $parts = @(
        @{ Direction = 'L';  H = $L;  V = $VS; W = $edge;   Ht = [double]::NaN; M = @(0, $corner, 0, $corner); C = $cursors::SizeWE },
        @{ Direction = 'R';  H = $R;  V = $VS; W = $edge;   Ht = [double]::NaN; M = @(0, $corner, 0, $corner); C = $cursors::SizeWE },
        @{ Direction = 'T';  H = $HS; V = $T;  W = [double]::NaN; Ht = $edge;   M = @($corner, 0, $corner, 0); C = $cursors::SizeNS },
        @{ Direction = 'B';  H = $HS; V = $B;  W = [double]::NaN; Ht = $edge;   M = @($corner, 0, $corner, 0); C = $cursors::SizeNS },
        @{ Direction = 'TL'; H = $L;  V = $T;  W = $corner; Ht = $corner; M = @(0, 0, 0, 0); C = $cursors::SizeNWSE },
        @{ Direction = 'BR'; H = $R;  V = $B;  W = $corner; Ht = $corner; M = @(0, 0, 0, 0); C = $cursors::SizeNWSE },
        @{ Direction = 'TR'; H = $R;  V = $T;  W = $corner; Ht = $corner; M = @(0, 0, 0, 0); C = $cursors::SizeNESW },
        @{ Direction = 'BL'; H = $L;  V = $B;  W = $corner; Ht = $corner; M = @(0, 0, 0, 0); C = $cursors::SizeNESW }
    )
    foreach ($part in $parts) {
        $strip = New-Object System.Windows.Controls.Border
        $strip.Background = $glass
        $strip.Tag = $part.Direction
        $strip.HorizontalAlignment = $part.H
        $strip.VerticalAlignment = $part.V
        $strip.Width = $part.W
        $strip.Height = $part.Ht
        $strip.Margin = New-Object System.Windows.Thickness($part.M[0], $part.M[1], $part.M[2], $part.M[3])
        $strip.Cursor = $part.C
        $strip.Add_MouseLeftButtonDown({ param($sender, $evt) try {
            if ($script:Busy) { return }
            if ($evt.ClickCount -ge 2) { Reset-WindowSize; $evt.Handled = $true; return }
            if (Start-ResizeDrag "$($sender.Tag)") { [void]$sender.CaptureMouse(); $evt.Handled = $true }
        } catch { $script:Drag = $null } })
        $strip.Add_MouseMove({ param($sender, $evt) try {
            if ($script:Drag -and $sender.IsMouseCaptured) { Update-ResizeDrag }
        } catch { $script:Drag = $null } })
        $strip.Add_MouseLeftButtonUp({ param($sender, $evt) try {
            $sender.ReleaseMouseCapture()
            Stop-ResizeDrag
        } catch { $script:Drag = $null } })
        $strip.Add_LostMouseCapture({ param($sender, $evt) try { Stop-ResizeDrag } catch { $script:Drag = $null } })
        [void]$wrap.Children.Add($strip)
    }
    $script:Window.Content = $wrap
}
Add-ResizeHandles

# The right size before the window first shows.
$script:UserScale = Read-WindowScale
$script:UserExtra = Read-WindowHeights
$space = [System.Windows.SystemParameters]::WorkArea
[void](Set-WindowSize $space.Width $space.Height)

function Get-Picture([string]$Name) {
    $file = Join-Path $StyleDir "Icons\$Name"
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
    $script:Theme = $Name
    Set-CardPictures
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
    $file = Find-SavedFile 'settings.json'
    if (-not $file) { return }
    try {
        $saved = Get-Content -LiteralPath $file -Raw -Encoding UTF8 | ConvertFrom-Json
        $script:Look = @{ Light = [bool]$saved.look.light; Match = [bool]$saved.look.matchWindows }
    } catch { }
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
        Set-CardBadge $pair.Ui $sim
        $show = 'Hidden'
        if ($script:Configured -and $last -eq $pair.Mode) { $show = 'Visible' }
        $script:Ui["$($pair.Ui)Badge"].Visibility = $show
        $column = $(if ($pair.Mode -eq 'VR') { 0 } else { 1 })
        Set-CardLook $pair.Ui $column ($show -eq 'Visible')
    }
    try { Build-StatusList } catch { Write-Log "Could not show which apps are running: $($_.Exception.Message)" }
}

# ---------------- running apps ----------------

# The steps for pinning to the taskbar, under the log once the shortcuts are made.
# The log keeps a few lines above them, and gets its room back when they go.
function Set-PinHelp([bool]$Show) {
    if ($Show) {
        $script:Ui.PinHelp.Visibility = 'Visible'
        $script:Ui.LogRow.Height = [System.Windows.GridLength]::Auto
        # A style with little room leaves the log whatever is left above the steps.
        if ($PinLogHeight) { $script:Ui.LogBox.MaxHeight = $PinLogHeight }
        else { $script:Ui.LogRow.Height = New-Object System.Windows.GridLength(1, [System.Windows.GridUnitType]::Star) }
    } else {
        $script:Ui.PinHelp.Visibility = 'Collapsed'
        $script:Ui.LogRow.Height = New-Object System.Windows.GridLength(1, [System.Windows.GridUnitType]::Star)
        $script:Ui.LogBox.MaxHeight = [double]::PositiveInfinity
    }
    $script:Ui.LogBox.UpdateLayout()
    $script:Ui.LogBox.ScrollToEnd()
}

# 'Apps' or 'Log': what the lower half of the main screen shows.
function Set-HomeView([string]$Name) {
    $showApps = ($Name -eq 'Apps')
    $script:Ui.StatusScroll.Visibility = $(if ($showApps) { 'Visible' } else { 'Collapsed' })
    $script:Ui.LogBox.Visibility = $(if ($showApps) { 'Collapsed' } else { 'Visible' })
    $script:Ui.LogCard.Visibility = $script:Ui.LogBox.Visibility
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
        foreach ($name in 'Go', 'Stop') { $tile.FindName($name).Tag = $tile }
        Initialize-Tile $tile
        $tile.FindName('Go').Add_Click({
            $info = $this.Tag.Tag
            $what = $(if ($info.Running) { 'Restart' } else { 'Start' })
            Invoke-Safely { Invoke-AppButton $info.Key $what }
        })
        $tile.FindName('Stop').Add_Click({ $info = $this.Tag.Tag; Invoke-Safely { Invoke-AppButton $info.Key 'Close' } })
        [void]$script:Ui.StatusList.Children.Add($tile)
    }
    $script:Ui.StatusEmpty.Visibility = $(if ($script:Ui.StatusList.Children.Count) { 'Collapsed' } else { 'Visible' })
    Update-Status
}

# Reads the process list once, then fills the tile of each app that is in it.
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
        Set-TileLook $tile $running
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
    $script:Window.Topmost = $true        # so the apps being opened do not cover it
    $script:Ui.Cards.IsEnabled = $false
    $script:Ui.Tools.IsEnabled = $false
    $script:Ui.StylePick.IsEnabled = $false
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
        $script:Window.Topmost = $false
        $script:Ui.Cards.IsEnabled = $true
        $script:Ui.Tools.IsEnabled = $true
        $script:Ui.StylePick.IsEnabled = $true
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

# With one screen the list looks as it always has. With more, there is room made for "Opens on".
function Set-ColumnWidths($Grid) {
    $widths = 90, 100, 100, 80, 100, 0
    if ($script:MultiScreen) { $widths = 76, 102, 100, 64, 98, 112 }
    for ($i = 0; $i -lt 6; $i++) { $Grid.ColumnDefinitions[$i + 1].Width = New-Object System.Windows.GridLength($widths[$i]) }
}

# One screen of one mode: two buttons on top of each other, one for on and one for off.
function New-ScreenChip($Screen, [bool]$On) {
    $holder = New-Object System.Windows.Controls.Grid
    $holder.Margin = New-Object System.Windows.Thickness(0, 0, 5, 0)
    $holder.Tag = @{ Id = $Screen.Id; On = $On; Start = $On; Main = $Screen.Main }
    $short = "$($Screen.Number)"
    if ($Screen.Main) { $short = 'Main' }
    $yes = New-Object System.Windows.Controls.Button
    $yes.Content = "$short $([char]0x2713)"
    $no = New-Object System.Windows.Controls.Button
    $no.Content = "$short  Off"
    $yes.Style = $script:Window.FindResource('Primary')
    $no.Style = $script:Window.FindResource('Pill')
    $tip = "$($Screen.Label) $($Screen.Name)".Trim()
    foreach ($button in $yes, $no) {
        $button.Height = 28
        $button.MinWidth = 0
        $button.Width = [double]::NaN
        $button.Padding = New-Object System.Windows.Thickness(0)
        $button.FontSize = 12
        $button.Tag = $holder
        $button.ToolTip = "$tip. Click to turn it on or off in this mode."
        if ($Screen.Main) { $button.ToolTip = 'The main screen always stays on.' }
        [void]$holder.Children.Add($button)
        $button.Add_Click({ $chip = $this.Tag; Invoke-Safely { Switch-ScreenChip $chip } })
    }
    Initialize-Chip $yes $no
    Show-ScreenChip $holder
    return $holder
}

function Show-ScreenChip($Holder) {
    $on = $Holder.Tag.On
    $Holder.Children[0].Visibility = $(if ($on) { 'Visible' } else { 'Hidden' })
    $Holder.Children[1].Visibility = $(if ($on) { 'Hidden' } else { 'Visible' })
}

function Switch-ScreenChip($Holder) {
    if ($Holder.Tag.Main) { return }
    $Holder.Tag.On = -not $Holder.Tag.On
    Show-ScreenChip $Holder
}

# Fills the screen buttons of both modes, and shows or hides what only matters with two or more screens.
function Open-ScreenChoices {
    $script:ScreenList = @(Get-ScreenList)
    $shared = [bool]@($script:ScreenList | Where-Object { $_.Shared }).Count
    $script:MultiScreen = $script:ScreenList.Count -gt 1 -and -not $shared
    $show = $(if ($script:MultiScreen) { 'Visible' } else { 'Collapsed' })
    foreach ($pair in @(@{ Mode = 'VR'; Ui = 'Vr' }, @{ Mode = 'Monitor'; Ui = 'Monitor' })) {
        $panel = $script:Ui["$($pair.Ui)Screens"]
        $panel.Children.Clear()
        $panel.Visibility = $show
        $script:Ui["$($pair.Ui)ScreensLabel"].Visibility = $show
        if (-not $script:MultiScreen) { continue }
        $off = @($Screens[$pair.Mode].Off | Where-Object { $_ })
        foreach ($screen in @($script:ScreenList | Select-Object -First 4)) {
            # Before any choice is made, a screen you have switched off in Windows shows as off.
            $on = $screen.Main -or $(if ($script:ScreenControl) { $off -notcontains $screen.Id } else { $screen.Active })
            [void]$panel.Children.Add((New-ScreenChip $screen $on))
        }
    }
    $script:Ui.NumbersButton.Visibility = $show
    $script:Ui.OpensHead.Visibility = $show
    if ($script:MultiScreen) {
        $script:Ui.ScreenNoteText.Text = 'Using NVIDIA Surround or AMD Eyefinity? Windows sees those screens as one, so Race Mode can''t switch them off separately. Your main screen always stays on.'
    } elseif ($shared) {
        $script:Ui.ScreenNoteText.Text = 'Your screens are duplicated, so Race Mode leaves them as they are.'
    } else {
        $script:Ui.ScreenNoteText.Text = 'Side screen options appear when Windows sees two or more screens. NVIDIA Surround and AMD Eyefinity count as one.'
    }
    Set-ColumnWidths $script:Ui.AppHead
}

# What the screen buttons say should be saved. Nothing is switched until you have changed one.
function Get-ScreenSetting {
    $result = @{ Control = $script:ScreenControl; VR = @($Screens['VR'].Off | Where-Object { $_ }); Monitor = @($Screens['Monitor'].Off | Where-Object { $_ }) }
    if (-not $script:MultiScreen) { return $result }
    $chips = @(@($script:Ui.VrScreens.Children) + @($script:Ui.MonitorScreens.Children))
    if (-not $script:ScreenControl -and -not @($chips | Where-Object { $_.Tag.On -ne $_.Tag.Start }).Count) { return $result }
    $result.Control = $true
    foreach ($pair in @(@{ Mode = 'VR'; Ui = 'Vr' }, @{ Mode = 'Monitor'; Ui = 'Monitor' })) {
        $holders = @($script:Ui["$($pair.Ui)Screens"].Children)
        $shown = @($holders | ForEach-Object { $_.Tag.Id })
        # Choices for screens that are unplugged just now are kept.
        $result[$pair.Mode] = @(@($result[$pair.Mode] | Where-Object { $shown -notcontains $_ }) +
            @($holders | Where-Object { -not $_.Tag.On } | ForEach-Object { $_.Tag.Id }))
    }
    return $result
}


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

# Windows changes a drop-down you just used when the wheel turns over it. In a scrolling list
# the wheel scrolls the list instead, so no choice is changed by accident.
function Enable-ListWheel($Box) {
    $Box.Add_PreviewMouseWheel({
        if ($this.IsDropDownOpen) { return }
        $_.Handled = $true
        $again = New-Object System.Windows.Input.MouseWheelEventArgs($_.MouseDevice, $_.Timestamp, $_.Delta)
        $again.RoutedEvent = [System.Windows.UIElement]::MouseWheelEvent
        $this.Parent.RaiseEvent($again)
    })
}

function Add-AppRow([string]$Key, $App) {
    $row = [System.Windows.Markup.XamlReader]::Parse($RowXaml)
    $row.Tag = @{
        Key = $Key; Path = $App.Path; Folder = $App.Folder; Url = $App.Url; Custom = [bool]$App.Custom; Screen = "$($App.Screen)"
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
    $min = $row.FindName('Min')
    $labels = @('No', 'Taskbar')
    $values = @('', 'taskbar')
    if (Test-CanTray $Key $App) { $labels += 'Tray'; $values += 'tray' }
    Set-Choices $min $labels $values (Get-MinimizeChoice $Key $App) 'Taskbar'
    # Windows does not wrap a tip by itself, so each line is kept short.
    $tip = @('No: opens as usual.', 'Taskbar: minimized. Overlays need this.')
    if (Test-CanTray $Key $App) { $tip += 'Tray: Race Mode clicks its X. Pick it only if X leaves the app running.' }
    if ((Test-CanTray $Key $App) -and $Catalog.Contains($Key) -and $Catalog[$Key].ToTray) { $tip += 'Tray is the usual choice for this app.' }
    $min.ToolTip = (@($tip) + 'Some apps do not allow it.') -join "`n"
    $pick = $row.FindName('OpensOn')
    $labels = @('As usual') + @($script:ScreenList | ForEach-Object { $_.Label })
    $values = @('') + @($script:ScreenList | ForEach-Object { $_.Id })
    Set-Choices $pick $labels $values "$($App.Screen)" 'Unplugged'
    if (-not $script:MultiScreen) { $pick.Visibility = 'Collapsed' }
    Enable-ListWheel $min
    Enable-ListWheel $pick
    Set-ColumnWidths $row.Child
    $remove = $row.FindName('Remove')
    $remove.Style = $script:Window.FindResource('Chrome')
    Initialize-Row $row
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
$script:ScreenList = @()                       # connected screens while Setup is open
$script:MultiScreen = $false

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
                Enable-ListWheel $box
                $box.Visibility = 'Visible'
                $row.FindName("$($pair.Ui)Frame").Visibility = 'Collapsed'
            } else {
                $row.FindName("$($pair.Ui)Text").Text = $value
            }
        }
        Initialize-Row $row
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

    Open-ScreenChoices
    foreach ($key in $script:AppOrder) { Add-AppRow $key $Apps[$key] }
    Update-SetupHints

    Reset-Look
    $script:Ui.LightBox.IsChecked = $script:Look.Light
    $script:Ui.MatchBox.IsChecked = $script:Look.Match
    $script:Ui.LightBox.IsEnabled = -not $script:Look.Match
    $script:Ui.UpdateBox.IsChecked = $script:CheckUpdates
    $script:Ui.AiBox.IsChecked = $script:CloseAi
    $script:Ui.VrBox.IsChecked = $script:CloseVr
    $script:Ui.LmuBox.IsChecked = $script:LmuSwap

    if ($script:Configured) {
        $script:Ui.SetupIntro.Text = 'Change anything below, then press Save.'
    } else {
        $script:Ui.SetupIntro.Text = 'Welcome! Pick your screen settings and sim for each mode and check the apps found on this PC. Missing one? Press Can''t find one? or Add app. If VR changes your screen, set Monitor to your normal setting. Nothing is changed until you press Save and choose a mode.'
    }
    $script:Ui.HomePage.Visibility = 'Collapsed'
    $script:Ui.SetupPage.Visibility = 'Visible'
    Set-WindowPage 'Setup'
}

function Close-Setup {
    Reset-Look          # Cancel drops a color choice that was only previewed
    $script:Ui.SetupPage.Visibility = 'Collapsed'
    $script:Ui.HomePage.Visibility = 'Visible'
    Set-WindowPage 'Home'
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
        Initialize-FindRow $row $browse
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
        $min = Get-Choice $row.FindName('Min')
        $rows += [ordered]@{
            key = "$($info.Key)"; label = "$label"; path = "$($info.Path)"; custom = [bool]$info.Custom
            vr = $vr; monitor = $monitor
            closeOnSwitch = [bool]$row.FindName('Switch').IsChecked; closeAll = [bool]$row.FindName('All').IsChecked
            startMinimized = [bool]$min; toTray = ($min -eq 'tray')
            opensOn = $(if ($script:MultiScreen) { Get-Choice $row.FindName('OpensOn') } else { "$($info.Screen)" })
        }
    }
    $screenSet = Get-ScreenSetting
    $modes = [ordered]@{}
    foreach ($pair in @(@{ Mode = 'VR'; Ui = 'Vr' }, @{ Mode = 'Monitor'; Ui = 'Monitor' })) {
        $modes[$pair.Mode] = [ordered]@{
            screen = Get-Choice $script:Ui["$($pair.Ui)Screen"]
            scale  = Get-Choice $script:Ui["$($pair.Ui)Scale"]
            sim    = Get-Choice $script:Ui["$($pair.Ui)Sim"]
            profiles = [ordered]@{}
            screensOff = @($screenSet[$pair.Mode])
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
            (Format-ProfileSet $old.Profiles) -ne (Format-ProfileSet $new.profiles) -or
            (@($old.Off | Where-Object { $_ }) -join '|') -ne (@($new.screensOff) -join '|'))
    }
    $look = [ordered]@{ light = [bool]$script:Ui.LightBox.IsChecked; matchWindows = [bool]$script:Ui.MatchBox.IsChecked }
    $listed = @($script:ScreenList | ForEach-Object { $_.Id })
    $order = @($listed + @($script:ScreenOrder | Where-Object { $listed -notcontains $_ }))
    Save-Settings ([ordered]@{ version = 3; modes = $modes; apps = @($rows); look = $look; checkUpdates = [bool]$script:Ui.UpdateBox.IsChecked; closeAi = [bool]$script:Ui.AiBox.IsChecked; closeVr = [bool]$script:Ui.VrBox.IsChecked; lmuSwap = [bool]$script:Ui.LmuBox.IsChecked
        screenControl = [bool]$screenSet.Control; screenOrder = $order })
    foreach ($saved in @($rows | Where-Object { $_.toTray })) { Remove-XQuits $saved.key }
    Clear-LeftAdmin
    if (-not $script:Ui.LmuBox.IsChecked) { Reset-LmuInPlace }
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

# ---------------- styles ----------------

# Saves the choice and reopens Race Mode in it.
function Switch-Style([string]$Name) {
    if (-not $Name -or $Name -eq $StyleName -or $script:Busy) { return }
    Save-StyleChoice $Name
    $script:Relaunch = $true
    $script:Window.Close()
}

# One picture on the "Choose a style" screen.
$StyleChoiceXaml = @'
<Button xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Margin="5,4" Cursor="Hand" HorizontalAlignment="Center">
  <Button.Template>
    <ControlTemplate TargetType="Button">
      <Border x:Name="Frame" Background="Transparent" BorderBrush="Transparent" BorderThickness="2.5" CornerRadius="10" Padding="4">
        <ContentPresenter/>
      </Border>
      <ControlTemplate.Triggers>
        <Trigger Property="Tag" Value="On">
          <Setter TargetName="Frame" Property="BorderBrush" Value="{DynamicResource Lime}"/>
        </Trigger>
        <Trigger Property="IsMouseOver" Value="True">
          <Setter TargetName="Frame" Property="BorderBrush" Value="{DynamicResource Text}"/>
        </Trigger>
        <Trigger Property="IsKeyboardFocused" Value="True">
          <Setter TargetName="Frame" Property="BorderBrush" Value="{DynamicResource Text}"/>
        </Trigger>
        <Trigger Property="IsPressed" Value="True">
          <Setter TargetName="Frame" Property="Opacity" Value="0.7"/>
        </Trigger>
      </ControlTemplate.Triggers>
    </ControlTemplate>
  </Button.Template>
  <StackPanel>
    <Image x:Name="Picture" Width="184" Height="146" RenderOptions.BitmapScalingMode="HighQuality"/>
    <TextBlock x:Name="Caption" FontSize="13.5" FontWeight="SemiBold" Foreground="{DynamicResource Text}" HorizontalAlignment="Center" Margin="0,4,0,0"/>
  </StackPanel>
</Button>
'@

# Each style brings a small picture of itself.
function Get-StylePreview([string]$Name) {
    $file = Join-Path (Join-Path $StylesDir $Name) 'Preview.png'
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

# Reached only from the main screen, so changing style never throws away unsaved setup.
function Open-StylePage {
    if ($script:Busy) { return }
    $script:Ui.StyleGrid.Children.Clear()
    foreach ($name in @(Get-StyleNames)) {
        $item = [System.Windows.Markup.XamlReader]::Parse($StyleChoiceXaml)
        $item.Uid = $name
        $item.FindName('Picture').Source = Get-StylePreview $name
        $caption = $name
        if ($name -eq $StyleName) { $caption = "$name  (current)"; $item.Tag = 'On' }
        $item.FindName('Caption').Text = $caption
        $item.Add_Click({ $picked = $this.Uid; Invoke-Safely { Select-Style $picked } })
        [void]$script:Ui.StyleGrid.Children.Add($item)
    }
    $script:Ui.HomePage.Visibility = 'Collapsed'
    $script:Ui.StylePage.Visibility = 'Visible'
}

function Close-StylePage {
    $script:Ui.StylePage.Visibility = 'Collapsed'
    $script:Ui.HomePage.Visibility = 'Visible'
}

# The current style's picture just goes back; any other switches.
function Select-Style([string]$Name) {
    if ($Name -eq $StyleName) { Close-StylePage; return }
    Switch-Style $Name
}

# ---------------- wiring ----------------

$script:Ui.CloseImage.Source = Get-Picture 'Card Close All.png'
Read-Look
Reset-Look          # also loads the VR and Monitor pictures

Initialize-StyleWindow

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
$script:NumberTimer = New-Object System.Windows.Threading.DispatcherTimer
$script:NumberTimer.Interval = [TimeSpan]::FromSeconds(3)
$script:NumberTimer.Add_Tick({ try { $script:NumberTimer.Stop(); Close-ScreenNumbers } catch { } })
$script:UpdateTimer = New-Object System.Windows.Threading.DispatcherTimer
$script:UpdateTimer.Interval = [TimeSpan]::FromMilliseconds(500)
$script:UpdateTimer.Add_Tick({ try {
    if ($script:UpdateDownload) { Complete-UpdateDownload } else { Complete-UpdateCheck }
} catch { $script:UpdateTimer.Stop() } })
$script:Window.Add_Closed({
    foreach ($timer in $script:ThemeTimer, $script:StatusTimer, $script:MinTimer, $script:NumberTimer, $script:UpdateTimer) { $timer.Stop() }
    Close-ScreenNumbers
})
$windowIcon = Get-Picture "Race Mode $IconTag.png"
if ($windowIcon) { $script:Window.Icon = $windowIcon }

$script:Relaunch = $false
$script:Ui.StylePick.Content = $StyleName
$script:Ui.StylePick.IsEnabled = $false      # until the apps are known
$script:Ui.StylePick.Add_Click({ Invoke-Safely { Open-StylePage } })
$script:Ui.StyleBackButton.Add_Click({ Invoke-Safely { Close-StylePage } })
$script:Window.Add_KeyDown({ param($source, $evt) try {
    if ($evt.Key -eq 'Escape' -and $script:Ui.StylePage.Visibility -eq 'Visible') { Close-StylePage }
} catch { } })
# The Style button is only on the main screen.
$script:Ui.HomePage.Add_IsVisibleChanged({ try {
    $show = $(if ($script:Ui.HomePage.Visibility -eq 'Visible') { 'Visible' } else { 'Collapsed' })
    $script:Ui.StyleLabel.Visibility = $show
    $script:Ui.StylePick.Visibility = $show
} catch { } })

$script:Ui.TitleBar.Add_MouseLeftButtonDown({ try { $script:Window.DragMove() } catch { } })
$script:Ui.MinButton.Add_Click({ $script:Window.WindowState = 'Minimized' })
$script:Ui.CloseButton.Add_Click({ $script:Window.Close() })
$script:Ui.VrCard.Add_Click({ Invoke-Safely { if ($script:Configured) { Invoke-Locked { Invoke-RigMode 'VR' } 'Switching to VR...' } else { Open-Setup } } })
$script:Ui.MonitorCard.Add_Click({ Invoke-Safely { if ($script:Configured) { Invoke-Locked { Invoke-RigMode 'Monitor' } 'Switching to Monitor...' } else { Open-Setup } } })
$script:Ui.SwitchCard.Add_Click({ Invoke-Safely { if ($script:Configured) { Invoke-Locked { Invoke-SwitchScreen } 'Switching the screen...' } else { Open-Setup } } })
$script:Ui.CloseCard.Add_Click({ Invoke-Safely { if ($script:Configured) { [void](Start-CloseAll) } else { Open-Setup } } })
$script:Ui.CheckButton.Add_Click({ Invoke-Safely { Set-HomeView 'Log'; Invoke-Locked { Invoke-Check } 'Checking...' } })
$script:Ui.ShortcutButton.Add_Click({ Invoke-Safely { Set-HomeView 'Log'; Invoke-Locked { New-DesktopShortcut } 'Creating shortcuts...' } })
$script:Ui.ReportButton.Add_Click({ Invoke-Safely { Set-HomeView 'Log'; Invoke-Locked {
    $zip = New-ProblemReport
    Start-Process -FilePath 'explorer.exe' -ArgumentList "/select,`"$zip`""
} 'Saving a report...' } })
$script:Ui.SetupButton.Add_Click({ Invoke-Safely { Open-Setup } })
$script:Ui.CancelButton.Add_Click({ Invoke-Safely { Close-Setup } })
$script:Ui.SaveButton.Add_Click({ Invoke-Safely { Save-Setup } })
$script:Ui.AddButton.Add_Click({ Invoke-Safely { Select-NewApp } })
$script:Ui.FindButton.Add_Click({ Invoke-Safely { Add-FoundApps } })
$script:Ui.HelpButton.Add_Click({ Invoke-Safely { Open-FindPage } })
$script:Ui.ProfilesButton.Add_Click({ Invoke-Safely { Open-ProfilePage } })
$script:Ui.NumbersButton.Add_Click({ Invoke-Safely { Show-ScreenNumbers } })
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
$script:Ui.UpdateButton.Add_Click({ Invoke-Safely { Start-Update } })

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
        try {
            Initialize-SettingsFolder
            try { Set-Content -LiteralPath ([System.IO.Path]::Combine($SettingsDir, 'last-run-log.txt')) -Value "Race Mode $AppVersion, $(Get-Date)" -Encoding UTF8 } catch { }
            Import-Settings
        }
        finally { $script:Ui.HomePage.IsEnabled = $true; $script:Ui.StylePick.IsEnabled = $true }
        Reset-Look
        $script:ThemeTimer.Start()
        $script:StatusTimer.Start()
        if ($script:Ui.LogBox.Text) { Set-HomeView 'Log' }     # something needed saying while loading
        Start-UpdateCheck
        $script:Ui.StatusText.Text = 'Pick a mode'
        if ($Restyled) { $script:Ui.StatusText.Text = 'Style changed. Pick a mode' }
        if ($Updated) { $script:Ui.StatusText.Text = "Updated to $AppVersion. Pick a mode"; Remove-OldUpdates }
        try { [void](Update-Shortcuts) } catch { Write-Log "Could not update the shortcuts: $($_.Exception.Message)" }

        Update-Cards
        if (-not $script:Configured) { Open-Setup; return }
        if ($Run -eq 'VR' -or $Run -eq 'Monitor') {
            Invoke-Locked { Invoke-RigMode $Run } "Switching to $Run..."
        } elseif ($Run -eq 'Screen') {
            Invoke-Locked { Invoke-SwitchScreen } 'Switching the screen...'
        } elseif ($Run -eq 'Close') {
            if (-not (Start-CloseAll)) { $script:Window.Close(); return }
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
    if ($script:Relaunch) {
        $start = Get-StartCommand '-Restyled'
        Start-Process -FilePath $start.File -ArgumentList $start.Arguments -WindowStyle $start.Window
    }
    Complete-MinimizeWatch
}
