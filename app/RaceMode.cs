// RaceMode.exe: runs RaceMode.ps1, next to it, inside this program instead of in a PowerShell window.
// So Race Mode is a program of its own in Task Manager and on the taskbar, with nothing to allow first.
// It does nothing else, and it is gone as soon as Race Mode is closed.
using System;
using System.Collections.Generic;
using System.IO;
using System.Management.Automation;
using System.Management.Automation.Runspaces;
using System.Reflection;
using System.Threading;
using System.Windows.Forms;

[assembly: AssemblyTitle("Race Mode")]
[assembly: AssemblyProduct("Race Mode")]
[assembly: AssemblyDescription("One click switches between VR and monitor sim racing.")]
[assembly: AssemblyCompany("Duder Racing")]
[assembly: AssemblyCopyright("Copyright (c) 2026 Duder Racing. MIT License.")]

static class Program
{
    [STAThread]
    static int Main(string[] args)
    {
        string folder = AppDomain.CurrentDomain.BaseDirectory;
        string script = Path.Combine(folder, "RaceMode.ps1");
        string errors = null;
        for (int i = 0; i + 1 < args.Length; i++) if (args[i] == "-ErrorFile") errors = args[i + 1];   // for the self test
        try
        {
            if (!File.Exists(script)) throw new FileNotFoundException("RaceMode.ps1 is missing. Install Race Mode again.");
            InitialSessionState state = InitialSessionState.CreateDefault();
            state.ExecutionPolicy = Microsoft.PowerShell.ExecutionPolicy.Bypass;     // only for this one script, in here
            using (Runspace space = RunspaceFactory.CreateRunspace(state))
            {
                space.ApartmentState = ApartmentState.STA;
                space.ThreadOptions = PSThreadOptions.UseCurrentThread;
                space.Open();
                Runspace.DefaultRunspace = space;
                using (PowerShell shell = PowerShell.Create())
                {
                    shell.Runspace = space;
                    shell.AddCommand(script);
                    foreach (KeyValuePair<string, object> item in Read(args)) shell.AddParameter(item.Key, item.Value);
                    shell.Invoke();
                }
            }
            return 0;
        }
        catch (Exception problem)
        {
            string text = problem.Message;
            RuntimeException fromScript = problem as RuntimeException;
            if (fromScript != null && fromScript.ErrorRecord != null && fromScript.ErrorRecord.InvocationInfo != null)
                text += Environment.NewLine + fromScript.ErrorRecord.InvocationInfo.PositionMessage;
            if (errors != null) File.WriteAllText(errors, text);
            else MessageBox.Show(text, "Race Mode error", MessageBoxButtons.OK, MessageBoxIcon.Error);
            return 1;
        }
    }

    // Only what Race Mode knows is passed on: -Run <mode>, -Restyled, -Updated and -NoShow.
    static Dictionary<string, object> Read(string[] args)
    {
        var known = new Dictionary<string, object>();
        for (int i = 0; i < args.Length; i++)
        {
            string name = args[i].TrimStart('-', '/').ToLowerInvariant();
            if ((name == "run" || name == "stylename") && i + 1 < args.Length) known[name] = args[++i];
            else if (name == "errorfile") i++;
            else if (name == "restyled" || name == "updated" || name == "noshow") known[name] = new SwitchParameter(true);
        }
        return known;
    }
}
