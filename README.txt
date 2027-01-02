RACE MODE 5.5.1
One click switches your PC between your sim racing setups: VR, monitor,
or any mode you make. For Windows 10 and 11.


GET STARTED
1. Open RaceMode-Setup-5.5.1.exe. It installs to Documents > RaceMode and does not
   ask for an administrator. Windows may say "Windows protected your PC", because
   the installer is not signed: choose "More info", then "Run anyway".
   Is your old Race Mode in another folder? Choose that folder in the installer.
   Using the zip instead? Right-click it > Properties > tick "Unblock" if it is
   there, extract it, put the "RaceMode" folder in Documents and open "Race Mode.bat".
2. Have your sim apps open the first time, so every one of them is found.
3. Setup opens the first time. For each mode, along the top:
     - Pick its screen settings, or leave them as they are. If VR changes your
       screen, set the monitor mode to your normal setting so it switches back.
     - Optionally choose its Sim (see below).
     - Check the apps that open in it, and add any others with "Add app".
     - Press Save.
4. Optional: press "Desktop shortcuts" for one-click icons on your desktop.


YOUR OWN MODES
You start with VR Gaming and Monitor Gaming, and can have up to 12.
  - New mode, on the main screen or in Setup, makes one. "Copy this mode" starts
    from one you have. The arrows change the order.
  - Each has a name, a picture, its apps, screen settings, sim and app profiles.
  - Tick "Uses a VR headset" for a VR mode. Headset apps stay open in it.
  - A new mode gets a desktop icon when you press Save. Rename the mode and the
    icon follows. Delete the mode and its icon goes too.


QUIET PC (optional)
Closes programs you do not need while racing, and turns on Do Not Disturb.
  - The first time, you see the programs it found. Common ones that are safe to
    close are switched on. Change what you like, then press "Turn on".
  - Turn it on with its button or its desktop icon, or tick "Turn on Quiet PC with
    this mode" in Setup.
  - The main screen says what it has closed. Right-click its button for the list.
  - It goes off, and the programs open again, with Close All Apps, when you change
    mode, or when you press the button again.
  - Your racing apps are never closed by it.
  - Only programs you switched on in its list are closed. One that still shows a window
    after it is asked to close is left open, because it may want to save your work.
  - If the PC restarts while it is on, notifications come back when Windows starts.
    Programs that do not start with Windows you open yourself.


RACE MODE IN VR (optional, SteamVR only)
Shows the Race Mode window in front of you inside the headset.
  - Press "Desktop shortcuts" once. Then Ctrl + Alt + V opens it while SteamVR runs.
    Want other keys? Setup > Options: click the keys, then press the ones you want.
  - On a button box, wheel or dash: pick keys such as F13, which no keyboard has, and
    let its own software, or SimHub's keyboard emulator, send them.
  - On a Stream Deck: send the keys, or simply let it open the "Race Mode in VR" icon.
  - Use your mouse or a VR controller. While it is open they work Race Mode, not the
    game.
  - Esc on the main screen, or the same keys, closes it, and it closes by itself after two minutes without
    use. When you change mode or close all apps it leaves VR first.


TWO OR MORE SCREENS (optional)
These choices appear in Setup when Windows sees two or more screens.
  - Screens: under each mode, click a screen to turn it on or off for that
    mode. The main screen always stays on (with triples, your center screen). Up to
    four screens can be switched. Nothing is switched until you turn one off and press
    Save.
  - Show screen numbers: puts a big number on every screen that is on.
  - Opens on: pick the screen an app's window moves to when Race Mode opens it.
    If that screen is off, the main screen is used. Apps that are already open
    are not moved. Apps that start in the tray or run as administrator, and
    overlays, cannot always be moved.
  - NVIDIA Surround and AMD Eyefinity make several screens look like one to
    Windows, so Race Mode cannot switch those off separately.
  - Close All Apps leaves your screens as they are. If a screen stays off,
    press a mode that has it on, or press Windows key + P and choose Extend.


TRIPLES IN LE MANS ULTIMATE AND IRACING (optional)
Three screens side by side, with or without NVIDIA Surround or AMD Eyefinity. It is
off until you set it up: Setup > Configure triples.
  - First time? Press "First time? Setup wizard" there. It asks for one thing at a time, with
    a picture, and saves it all at the end. You do not have to use it: everything it asks is
    on that screen too.
  - Choose at the top whether you use Surround or Eyefinity. Not sure? Press "Which one?".
    The guide there tells what each of them is good for, what to set in the NVIDIA Control
    Panel for either one, and which FPS cap to pick.
  - Without Surround: press "Line up my screens" once and say which one is left, center
    and right. Race Mode turns them on if they are off, puts them level, makes the
    center one the main display in Windows and gives them the same refresh rate. It checks that
    each time a triples mode starts, unless you untick that. All three have to be able
    to run the same resolution. A mode without triples gives the side screens back the
    resolution and refresh rate they had. What the button itself changes stays, like a
    change in Windows' own settings.
  - Only that button changes which screen Windows uses as its main display. A triples
    mode never does.
  - Your center screen and your main monitor are two different things. The center screen is
    the middle one of your triples. Your main monitor is what "Back to normal screen" goes
    back to, and you pick it in Setup with "Set as my main monitor".
  - Only want the center screen when you are not racing? Tick "Turn the side screens off in
    other modes".
  - Tick the sims Race Mode may edit. That is Config_DX11.ini for LMU, and
    rendererDX11Monitor.ini plus the field of view in app.ini for iRacing. Your
    originals are saved first, next to them, with _old behind their names.
  - Not found? Press "Show where it is" and pick it. LMU, in Steam: right-click Le Mans
    Ultimate > Manage > Browse local files > UserData. iRacing: Documents\iRacing.
  - Race Mode looks up your monitor and fills in its size and bezel gap, and says so.
    Those numbers can be wrong, so measure your own to be 100% sure and type over them (0
    for the gap with a bezel-free kit). They stay as you type them.
  - Fill in how far your eyes are from the center screen and the angle of the side
    screens.
  - Pick the modes for triples, or let it make one called Triples. Press Done, then Save.
  - Those modes set the sims for three screens. Every other mode puts back what you had.
  - LMU without Surround runs in a window. Race Mode puts that window across your three
    screens once LMU is open. With "Start the sim too" ticked that goes by itself. Do you
    start LMU yourself? Leave Race Mode open, or press the triples mode once more when LMU
    is open. A desktop icon closes Race Mode again by itself, so press that icon once more.
  - LMU only on one or two of your screens? It only reads its settings file when it starts.
    Close LMU, press the triples mode, and start LMU again. "Check my triples" can put its
    window in the right place while LMU is open.
  - Tick "Take the border off LMU's window" and its title bar and edges go as well. Without
    it they stay, just outside your screens. With one more screen next to or above your
    three, you can see them there. Both only change the window, from outside, never the
    game's files or memory. LMU uses Easy Anti-Cheat, and nobody can promise how that will
    always look at it, so taking the border off waits until you tick it.
  - "Check my triples" looks at your screens and your sims and lists what is right and what is
    not: are the screens level and at the same refresh rate, is LMU on Windowed, at the right
    resolution and with Multiview on. Most of it has a "Fix it" button. Your triples mode has
    to be on for all of it. It cannot see your FPS cap.
  - That same check runs each time a triples mode starts, before the sim opens. What is not
    right shows on the main screen.
  - After "Line up my screens" it asks whether all three show a picture. Without an answer in
    15 seconds everything goes back, so a black screen never stays. Then pick a
    refresh rate below the one it tried for your center screen, in Windows, and line them up
    again: until you close Race Mode it goes by that one.
  - "Lines across my screens", in that same box, draws lines and a row of colors over all three
    screens. Raise, lower or tilt your side screens until the lines run on from one to the
    next. Esc or a click closes it.
  - Do not know the angle of your side screens? In the setup wizard you can fill in how far it
    is straight across, from the outer edge of the left screen to that of the right one.
  - "FPS cap and G-SYNC" shows where to cap your frame rate, with a number that suits your
    screen, and opens the NVIDIA Control Panel for you.
  - With Surround or Eyefinity: Race Mode does not turn that on or off itself, so your
    desktop stays wide until you turn it off. A bezel-corrected resolution is noticed,
    and the bezel gap is not used then.
  - The ? on that screen has the steps to do once in each sim.
  - LMU without Surround runs Windowed, not Borderless. Race Mode turns on Multiview too.
    Overlay apps that ask for Borderless, such as RaceLab, work with Windowed too.
    Fine-tune with Ctrl + = or Ctrl + Shift + =.
  - iRacing keeps in its own file where its window goes, so it opens across your three
    screens by itself. Race Mode sets it without a border. In a session? Leave it before you press the mode,
    then join again.
  - iRacing: press Compute once in Settings > Display > Monitor. If iRacing's own window
    is open while Race Mode changes something, it is closed and opened again. VR has a
    settings file of its own, which is never touched.
  - What you fine-tune in a sim is remembered for triples.
  - "Put my original back" restores your own settings, and Race Mode leaves them alone.
  - A copy of each file is also kept before every change, in Settings > LMU backups or
    iRacing backups (the newest ten).


OTHER SIMS ACROSS YOUR TRIPLES (optional)
Tick "Stretch the window of any other sim" in Setup > Configure triples, or "Any other sim" in
the setup wizard there. It is for every sim in the Sim list except LMU and iRacing, which have
their own ticks, and for three screens without Surround.
  - Start the sim in your triples mode. Race Mode takes the border off its window and puts it
    across your three screens. It needs no numbers, and changes no files.
  - In the sim's video settings, pick Borderless or Windowed. A sim that runs full screen is
    left alone, and the Activity tab says so.
  - Does the sim have a triple screen setting of its own? Turn it on, and fill in the angle of
    your side screens there. Without one the picture is only wider, so the sides look
    stretched. A few sims, such as RaceRoom, can fill three screens by themselves: then
    nothing is changed.
  - Which sim: the one picked for that mode in Setup, under Sim. With "Leave as it is", any
    sim you start. A mode that has LMU or iRacing picked leaves the others alone.
  - With "Start the sim too" ticked it goes by itself. Do you start the sim yourself? Leave
    Race Mode open, or press the triples mode once more when the sim is open.
  - Did you change the video settings and is the sim back on one screen? Race Mode puts it
    across again while it is open. Did you close it? Press the triples mode once more.
  - Picture blurry? Pick the resolution for your triples in the sim, if it is in the list.
  - Close the sim and it is undone. Some sims remember the size of their window. Does one
    still open too wide in another mode? Set its resolution once in its video settings.
  - It only changes the window, from outside, never the game's files or memory. Many sims use
    anti-cheat, and nobody can promise how that will always look at it, so it waits until you
    tick it.


SOUND PER MODE (optional)
In Setup, pick the speakers and the microphone for each mode.
  - "Windows default" is where every mode starts: Race Mode leaves your sound as
    Windows has it.
  - Close All Apps, "Back to normal screen" and modes on "Windows default" put back
    what you had before.
  - A headset that is still starting: Race Mode keeps looking for its sound for a little
    over a minute, then leaves things as they are.
  - Most programs follow at once. One where you picked a device yourself keeps that one.


BACK TO NORMAL WHEN THE SIM CLOSES (optional)
Tick "Back to normal when the sim closes" under Sim in Setup. Each mode has its own tick.
  - Close the sim, and about a minute later your normal screen comes back by itself: your
    sound comes back, Quiet PC ends and your sims go back from triples too. Your apps stay
    open. To close those too, press "Back to normal screen".
  - Did the sim crash? Start it again within that minute and nothing changes.
  - It is there for one screen, triples and VR.
  - iRacing and Assetto Corsa close their sim after every race. There it waits until you close
    iRacing's own window too, or the launcher or Content Manager.
  - You can close Race Mode while you race. It then waits out of sight until the sim closes,
    and is gone after that. If no sim is opened within six hours, it stops waiting.
  - After a restart of the PC, press the mode again.


A TIP ABOUT YOUR SCREEN
Does your screen run slower than it can, for example at 60 Hz while it can do 240? Then the
Activity tab says so when a mode starts, and which number to pick in Setup, under Screen
settings. Race Mode does not change it by itself. A mode with its own screen setting, a
triples mode and VR do not get this tip.


HIDE THE TASKBAR (optional)
Tick "Hide the Windows taskbar" under Sim in Setup. In that mode the taskbar only shows when
you move the mouse to the edge of the screen. It comes back with every other mode, Back to
normal screen and Close All Apps. Did you hide it in Windows yourself? Then it stays that way.


FOV CALCULATOR
Setup > Options > FOV calculator. For one screen, normal or ultrawide: fill in how far your
eyes are from it, and it gives the field of view for Le Mans Ultimate, Assetto Corsa,
Competizione, rFactor 2, Automobilista 2, Project CARS and iRacing. It changes nothing.


START THE SIM TOO (optional)
Tick "Start the sim too, after your apps" under Sim in Setup. It is off until you do.
  - The sim opens last, once the apps of that mode are up.
  - Most sims open through Steam. If Steam asks how to start one, pick VR or not. Use the
    sim both ways? Then do not let Steam remember the answer.
  - iRacing opens its own window, where you pick your session. Assetto Corsa opens its
    launcher.
  - Richard Burns Rally is not on Steam, so you start that one yourself.
  - A sim that is already open is left as it is.


SEPARATE GRAPHICS FOR VR AND MONITOR (optional)
Le Mans Ultimate, Assetto Corsa, Assetto Corsa Competizione and RaceRoom use one set of
graphics settings for both. Tick a sim in Setup > Options and press Save, and your VR
modes and your other modes each keep their own.
  - Your first switch saves what you have now for both. Nothing changes yet.
  - Then tune each in the sim as usual. Race Mode keeps the changes.
  - In Le Mans Ultimate only graphics such as shadows, reflections, visible cars, textures
    and the frame cap are swapped. HUD, FOV and controls are never touched.
  - Close the sim before switching. A copy of the file is kept each time in Settings >
    LMU backups or Sim graphics backups (the newest ten).
  - If another app also swaps a sim's graphics, use only one of them.
  - iRacing and Automobilista 2 already keep them apart themselves.


BACKUP AND SHARE
In Setup > Options:
  - Save a backup: one file with all your modes, apps and options, as you last saved them.
    Keep it for yourself, because it shows where your programs are.
  - Share a mode: one mode in a file for a friend. It has the mode's name, screen, sim and
    the names of its apps. Your user name, your PC's name, folders and sound devices are left out.
  - Load a file: opens either one. A backup asks first, then replaces what you have, and
    keeps a copy of that in Settings > Before loading. A shared mode is added next to yours,
    and Race Mode looks for its apps on your PC. Look it over, then press Save.
  - Apps that a friend added by hand are never ticked for you.


HAVING TROUBLE? ASK CLAUDE
The button "Having trouble? Ask Claude", in Setup > Options and under Configure triples,
makes a text for Claude, an AI assistant. It has this manual, how your Race Mode is set up
and the last lines of its Activity log, without your user name, PC name and folders.
  - Type what you need help with, or leave that empty.
  - Press "Copy and open Claude", press Ctrl + V there and send it. You need a Claude
    account. A free one will do.
  - You see the whole text before you copy it. Race Mode itself sends nothing.
  - Claude can make mistakes. Not sure about a step it gives you? Ask it, or ask in the
    Race Mode Discord.


REPORT A PROBLEM
The button on the main screen puts a zip on your Desktop with your PC's main
parts, your last activity logs and your Race Mode settings, with your user name,
PC name and the names of your sound devices taken out. Nothing is sent. Look
through it, then attach it in Discord.


VR HEADSET APPS
Headset software often stays running, or hides in the tray, after you stop
racing in VR. By default Race Mode closes it whenever you press a mode
without a headset, Close All Apps or "Back to normal screen", whether or not it
is on your list.
  - Closed: Bigscreen Beyond, SteamVR, Pimax Play, Meta Quest Link, Virtual
    Desktop, PICO Connect, VIVE, Varjo Base, ALVR and Mixed Reality Portal.
  - SteamVR is asked to close the normal way first, so it can turn your
    controllers off (your SteamVR settings decide that).
  - Not closed by a mode with a headset.
  - Background Windows services from these makers are left running.
  - An app on your list is left open if it is not ticked for that kind of close,
    or if the mode you switch to opens it.
  - To keep them all open, untick "Close VR apps" in Setup > Options and
    press Save.


AI APPS (Claude, ChatGPT, Gemini and more)
AI assistants and local AI programs use memory and processor time, and local ones
such as Ollama and LM Studio also fill the graphics card. By default Race Mode
closes them along with your racing apps whenever you press a mode,
Close All Apps or "Back to normal screen", even right after the PC has started.
  - Closed: the desktop apps for Claude, ChatGPT, Gemini, Copilot and Perplexity,
    and the local AI programs Ollama, LM Studio and Jan.
  - Not closed: Claude Code, Codex and other tools you run from a terminal, and a
    chat open in a web browser (it closes with the browser, if the browser is set
    to close).
  - Like your other apps they are force closed, so save your work first. Race Mode
    lists what it closed in the Activity log.
  - To keep them open, untick "Close AI apps" in Setup > Options and press Save.


SIM AND APP PROFILES (optional)
Sim: pick one for each mode, for example iRacing in VR and
Le Mans Ultimate on the monitor. CrewChief and SimHub then start ready for it.
  iRacing, Le Mans Ultimate, Assetto Corsa, Competizione, EVO and Rally,
  Automobilista 1 and 2, rFactor 1 and 2, RaceRoom, Project Motor Racing,
  Project CARS 2, DiRT Rally 2.0, Richard Burns Rally, BeamNG.drive, F1 23/24/25
  - The line under the choice says which of your apps it will set.
  - CrewChief has no setting here for AC Rally, BeamNG.drive, F1 24 or F1 25,
    so for those it is left as it is.
  - SimHub: for AC Rally, BeamNG, F1 23, F1 25, Project CARS 2, Project Motor
    Racing, Richard Burns Rally, Automobilista 1 and rFactor 1, select the game
    inside SimHub once first. SimHub 9.5.6 or newer is recommended.

App profiles: the button appears in Setup when you list one of these. Choose
what each loads in that mode:
  CrewChief profile, VoiceAttack profile, OBS profile and scene collection,
  Fan Control config file, MSI Afterburner profile slot (1 to 5).
  Type names exactly as the app shows them.

Choices apply when Race Mode starts the app, so keep "Close on switch" ticked
for it. SimHub and Fan Control can also be switched while already open, unless
they run as administrator. Apps with no way to be told (RaceLab, for example)
simply open as usual and keep their own setting.


FINDING YOUR APPS
Race Mode looks on every drive: apps that are running, Program Files, AppData,
Documents, Windows' list of installed programs, Start menu and desktop shortcuts,
and folders such as D:\Games. It knows these:
  Core        Steam, SteamVR, SimHub, CrewChief
  Wheel gear  MOZA Pit House, Fanatec App, FanaLab, Simagic SimPro Manager,
              Simucube Tuner and True Drive, Asetek RaceHub, Conspit Link,
              PXN SimRacing, Cammus, VRS ONE, Heusinkveld SmartControl,
              Cube Controls CubeSet, Ascher Racing, VNM SimCenter,
              Sim-Lab RaceDirector (also for GRID), SIMSONN Manager
  Motion and  SimXperience SimCommander, Sim Racing Studio, Next Level Racing
  haptics     Platform Manager, D-BOX HaptiSync Center, Qubic Manager,
              ButtKicker HaptiConnect
  Race tools  RaceLab, iOverlay, Kapps, Joel Real Timing, TinyPedal, GOFast,
              Garage 61, Trading Paints
  Sound and   Logitech G HUB, SteelSeries GG, Razer Synapse, Corsair iCUE,
  controls    Audeze HQ, Voicemeeter, Wave Link, Stream Deck, VoiceAttack,
              NVIDIA Broadcast, TeamSpeak
  Monitoring  MSI Afterburner, RivaTuner, HWiNFO, CapFrameX, Fan Control, AIDA64,
              HWMonitor, Libre Hardware Monitor, NZXT CAM
  VR          Bigscreen Beyond, Virtual Desktop, Meta Quest Link, Pimax Play,
              PICO Connect, Varjo Base, ALVR, OpenKneeboard
  Everyday    Discord, Chrome, iRacing UI, Content Manager, OBS, Spotify
Missing one? In Setup:
  - Open the app, then press "Find installed apps", or
  - press "Can't find one?" to see where each app usually lives and browse
    straight there, or
  - press "Add app" for anything at all (a desktop shortcut works too).

Starting switches are chosen to be safe, and you can change every one:
  - Wheel software stays open when you change mode (except VNM SimCenter, which
    is restarted).
  - Sound, mouse and keyboard software is never closed.
  - Motion, haptics, setup tools and everyday apps are not opened for you.
  - Monitoring apps are left completely alone.


WHAT THE BUTTONS DO
A mode (VR Gaming, Monitor Gaming or your own)
   Closes the apps ticked "Close on switch", sets the screen, then opens that mode's apps.
   Right after the PC starts, nothing is closed: apps that are already open (SimHub starting
   with Windows, for example) stay open. Closing only happens when you change mode.
   Pressing the mode you are already in only opens apps that are not running.
Back to normal screen
   Closes everything ticked "Close All", then puts your normal screen settings back
   (resolution, refresh rate, scaling, side screens) and sets your sims back from triples.
   Already on your normal screen? Then it just closes your apps.
   Set your main monitor in Setup: open a mode and tick "Set as my main monitor" under its
   screen settings. Or set it by hand in Setup > Options: the same as a mode, or its own
   resolution, refresh rate, scaling and side screens. Set up already in Windows? Press
   "Use my screen as it is now". Left alone, it is that of your monitor mode.
Close All Apps
   Closes everything ticked "Close All". Away from your normal screen, it first
   asks: close the apps and put your normal screen back, just close the apps (your screen is
   left as it is), or cancel. The desktop and taskbar icon asks the same. On your normal
   screen it does not ask.
Quiet PC
   See QUIET PC above.
Check apps
   Shows what was found. Changes nothing.
Setup
   Change anything, any time. Press Save to keep it.
   An app name in orange means it is no longer where it was: remove it and add it again.


RUNNING APPS
The right side of the main screen has two tabs.
  Apps       A tile for each app: filled green when it is running, plain when it is not.
             Play starts a closed app. The round arrow restarts a running app and
             the X closes it. The count on the tab shows how many are running.
  Activity   What Race Mode is doing. It comes up by itself if something needs a look.
Apps with every switch off are not shown. Restart and X force close the app,
like the other buttons. Restarting or closing Steam also closes SteamVR. While a
game is running you can still start a closed app (one that crashed, for example),
but nothing is closed.


START MINIMIZED
Pick it in Setup for any app you want out of the way. Each mode has its own choice, so an
app can go to the tray in VR and to the taskbar on the monitor:
  No        The app opens as usual.
  Taskbar   It is minimized. Overlays need this to keep working.
  Tray      Race Mode clicks the app's X for you. Pick this only if X leaves the
            app running. If X turns out to quit it, it is opened again and
            minimized to the taskbar instead. Pick Tray again to try once more.
            If an app asks whether to quit, pick Taskbar.
Race Mode asks the app to start minimized, then watches for up to a minute and
minimizes or closes its window if it opens anyway. Nothing else waits for this.
  - Want to see an app while the rest is still opening? Open its window yourself
    and Race Mode leaves it open.
  - Tray is already the choice for VR headset programs, Trading Paints and MOZA
    Pit House if they were set to start minimized before version 4.7.
  - Not every app allows it. Some have no minimize button or restore themselves.
    Look for a "start minimized" option inside that app.
  - For an app running as administrator, use the app's own option.
  - It applies only when Race Mode starts the app, not to one already open.
  - After a desktop shortcut or closing the window, Race Mode may stay running
    out of sight for up to a minute to finish the job.


NEW VERSIONS
When it opens, Race Mode asks GitHub for the newest release. If there is one, a
button for it appears at the top: press it, and Race Mode downloads it, installs it
and opens again. This works for the zip version too: it becomes the installed version,
in the same folder, with your settings.
A desktop shortcut leaves the window open the first time a new version is found, so
you can see it.
Nothing about you or your PC is sent beyond what any web request includes, and
without a connection nothing happens. To switch it off, untick "Check for new
versions" in Setup > Options and press Save.


DARK AND LIGHT
Race Mode starts in dark mode. In Setup > Options:
  Light mode      Tick for light colors.
  Match Windows   Tick to switch light and dark automatically with Windows
                  (Settings > Personalization > Colors).
Press Save to keep your choice.


THE SWITCHES IN SETUP
Open in this mode Start this app in the mode picked at the top.
Close on switch   Close this app when you change mode.
Close All         Close this app with the Close All Apps button.
Start minimized   No, Taskbar or Tray: how this app opens when Race Mode starts it.


GOOD TO KNOW
- Apps are FORCE CLOSED. Save your work before switching.
  Chrome, Edge, Firefox, Brave and OBS are closed normally, like clicking X.
- If Race Mode sees a common sim running, it closes nothing and does not switch
  modes (the Play button beside an app still works). Still, close your game
  before switching: not every game can be detected.
- The screen settings of a mode apply to your Windows MAIN display. Only a mode with
  triples also sets the side screens.
- The Race Mode window never fills the screen. On a low resolution or high Windows
  scaling it draws itself smaller, leaving space around it, including right after
  a mode switch changes the screen.
- Resize the window by dragging it. The top and bottom edges make it taller or shorter, which
  shows more or fewer of your apps. The sides and corners make everything larger or smaller.
  Race Mode remembers both. Double-click an edge to go back to the usual size.
- Setup opens taller than the main screen where your screen has room, to show more apps.
- If Windows scaling changes while Race Mode is open, Windows may make its window
  look a little soft. Close it and open it again to sharpen it.
- Race Mode does not touch your graphics control panel or your power plan.
- Race Mode cannot force an app that runs as administrator to close (SimHub is
  asked to close itself instead), and Windows may ask for permission when an app
  like that is opened. See below.
- Spotify works whether it came from spotify.com or the Microsoft Store. Other
  Microsoft Store apps cannot be opened by Race Mode (this includes Thrustmaster's
  My Thrustmaster Panel; the wheel itself does not need it open).
- Using desktop shortcuts? Keep the folder where it is. If you move it,
  open Race Mode and create the shortcuts again.


IF AN APP RUNS AS ADMINISTRATOR
SimHub is closed with its own exit command, so it normally needs no changes.
For other apps, or if that does not work, Race Mode shows a box. You can:
  - Fix it: turn off running as administrator in the app's own settings, then exit
    the app and open it again. If Windows itself is set to run it as administrator,
    the "Fix it for me" button turns that off (Windows may ask permission once).
  - Leave it as is: close the app yourself. Race Mode stops warning you until you
    next press Save in Setup.
SimHub suggests running as administrator if it does not detect a game.


YOUR SETTINGS
Saved in Documents > RaceMode > Settings, so everything stays together. That
folder appears the first time you open Race Mode.
What Race Mode did last time is kept in last-run-log.txt in that folder, in case the
window closed before you could read it. It has the date and time of each step. The
ten logs before it are in the "Earlier logs" folder next to it.

To start fresh and see the first-time setup again: close Race Mode, delete the
"Settings" folder, and open Race Mode. Do you use triples? Press "Back to normal screen"
first, or your sims stay set for three screens.

If Windows will not let Race Mode save there, it uses "Race Mode Settings" in
Documents (or, as a last resort, %APPDATA%\RaceMode) and says so on its main screen.


STYLES
Press the "Style" button at the top of the main screen to see a picture of every style,
then click the one you want. Race Mode reopens in it. Every button does the same thing in
all ten: Minimalist (the 4.0 look), Lap Data, Dash, Telemetry, Carbon (the 3.0 look),
Timing Tower, 80s Dash, Flag Wave, Tachometer and Neon Night.
Each style has its own icons. Those on your desktop, on the taskbar and in the Start menu
change by themselves as soon as Race Mode reopens, after a new style and after an update.
Does the taskbar still show an old one, or a white page? Press "Desktop shortcuts" on the
main screen. Still not right? Unpin that one and pin it again.


UPDATING
Press the button that appears at the top of Race Mode, or run the new installer.
Do you start a mode from its own icon? Then it asks before it starts anything: "Update now", or
"Later" to go on. It asks again next time. Without an answer the mode starts after 15 seconds.
Is GitHub slow to answer? Then your mode starts, and it asks when the mode is ready.
Your settings stay. With the zip, close Race Mode and copy the new files into
Documents > RaceMode, choosing Replace. Do not delete the old folder first, or your
settings go with it.


FONTS AND OTHER PARTS
Some styles bring their own font in their Styles folder, with its license next to it (all
under the SIL Open Font License). Nothing is installed in Windows. The VR folder holds
openvr_api.dll from Valve, with its license.


UNINSTALL
Close your games, then: Windows Settings > Apps > Race Mode > Uninstall. It asks whether to
delete your settings too, sets your sims back from triples, and removes its desktop
icons. Icons you pinned to the taskbar you unpin yourself.
With the zip version, press "Back to normal screen" first if you use triples. Then delete
the RaceMode folder and the desktop shortcuts.
