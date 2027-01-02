# Race Mode

One click switches your Windows PC between your sim racing setups: **VR**, **monitor**, or any mode you make.
It closes your racing apps, sets your screen, and opens everything again.

## Download

Get **RaceMode-Setup-5.5.1.exe** from the [latest release](../../releases/latest) and open it.
Windows 10 or 11. It installs to **Documents > RaceMode** and does not ask for an administrator.

Windows may say "Windows protected your PC", because the installer is not signed.
Choose **More info**, then **Run anyway**.

**Updating from an older version?** Run the installer. It replaces the old files in
**Documents > RaceMode** and keeps your settings (if yours is in another folder, choose that one). From 5.0 on you do not need it: press the update button at the top of Race Mode.

Rather have no installer? **RaceMode-5.5.1.zip** is there too. Extract it, put the **RaceMode** folder in
**Documents** and open **Race Mode.bat**.

## Features

- **Your own modes**: VR Gaming and Monitor Gaming to start with, and up to 12 in all. Each has its own name, picture,
  apps, screen settings and sim, and gets its own desktop icon
- **Quiet PC**: closes background programs such as OneDrive and game launchers, and turns pop-ups off, while you race.
  Turn it on yourself or with a mode. Everything comes back with Close All Apps
- **Sound per mode**: its own speakers and microphone, or the Windows default. Close All Apps puts back what you had
- **Start the sim too**: opens the mode's sim last, once your apps are up (off until you tick it)
- **Back to normal when the sim closes**: a tick for each mode. Close the sim and your normal screen comes back by itself, with your apps left open
- **FOV calculator**: the right field of view for your screen and where you sit, with the number for each sim
- **A look at every start**: tells you when your screen runs slower than it can, or when something about your triples is not right
- **Hide the Windows taskbar** in the modes you pick
- **Triples in Le Mans Ultimate and iRacing**, with or without Surround: Race Mode finds your monitor's size and bezel, you
  enter distance and angle once, and one click sets the sims for three screens. One click on another mode sets them back. Your original settings files are kept.
  It also lines up your screens and puts LMU's window across them, and a guide in the app explains Surround or not, what to set in the NVIDIA Control Panel, and which FPS cap to pick.
  Another sim, such as Assetto Corsa Competizione or Automobilista 2? Tick one box and its window is **stretched across your triples** without Surround. No files are changed.
  First time? A setup wizard asks one thing at a time. **Check my triples** lists what is not right and fixes most of it
- **Separate graphics for VR and monitor** in Le Mans Ultimate, Assetto Corsa, Assetto Corsa Competizione and RaceRoom
- **Having trouble? Ask Claude**: copies a text with the manual and your setup, to paste into Claude for step by step help
- **Backup and share**: all your settings in one file, or one mode in a file for a friend, without your name and folders
- **Race Mode in VR**: opens the window inside SteamVR with Ctrl + Alt + V or keys you pick, also from a button box or Stream Deck, and quits when you are done
- **Back to normal screen**: closes your apps, then puts your normal screen settings back. Already on it? Then it just closes your apps. Tick **Set as my main monitor** on a mode in Setup, or set it by hand under Options with its own resolution, refresh rate, scaling and side screens
- **Close All Apps** for the end of a session; in VR it asks whether to put your monitor screen settings back too
- **Close VR apps**: Bigscreen Beyond, SteamVR, Pimax Play, Meta Quest Link and other headset software are closed when you switch to a mode without a headset and on Close All Apps or Back to normal screen, even when they hide in the tray (a tick box in Setup, under Options)
- **Close AI apps**: Claude, ChatGPT, Gemini, Copilot, Perplexity, Ollama and LM Studio are closed too when you switch mode or press Close All Apps or Back to normal screen (a tick box in Setup, under Options)
- The mode you last used is lit up
- **Running status** tile for each app, with start, restart and close buttons
- **Start minimized** per app and per mode: to the taskbar or to the tray, where the app allows it
- **One-click updates** (the check for new versions can be switched off)
- Ten **styles**, picked from pictures on the main screen: Minimalist, Lap Data, Dash, Telemetry, Carbon, Timing
  Tower, 80s Dash, Flag Wave, Tachometer and Neon Night (fonts under the SIL Open Font License, in each
  style's `Fonts` folder)
- **Dark** and **light** mode, with an option to match Windows automatically
- Closes SimHub even when it runs as administrator; for other administrator apps it explains what to do, with a one-click fix where Windows allows it
- **Resizable window**: drag the top or bottom edge to see more of your apps, or a corner to make everything larger
- The window sizes itself for low resolutions and high Windows scaling, without filling the screen
- Finds your apps on **any drive**
- **Can't find one?** shows where each app usually installs and browses straight there
- Add any other app
- Per mode: resolution, refresh rate, Windows scaling and **sim**
- **Side screens** on or off per mode, for up to four screens
- **Opens on**: pick the screen each app's window moves to
- **Show screen numbers**, to see which screen is which
- Pick a sim per mode (iRacing, LMU, Assetto Corsa titles, RaceRoom, AMS2, rFactor 2 and more)
  and CrewChief and SimHub start ready for it
- **App profiles** per mode for CrewChief, VoiceAttack, OBS, Fan Control and MSI Afterburner
- Pressing the mode you are in only opens what is missing
- Closes nothing and does not switch modes while a supported game is running
- Desktop shortcuts for one-click switching
- Nothing keeps running in the background: Race Mode quits when it is done. With **Back to normal when the sim closes** ticked it waits until you close the sim
- Settings are saved in a **Settings** folder inside the Race Mode folder

## Apps it knows

| Group | Apps |
| --- | --- |
| Core | Steam, SteamVR, SimHub, CrewChief |
| Wheel gear | MOZA, Fanatec, Simagic, Simucube, Asetek, Conspit, PXN, Cammus, VRS, Heusinkveld, Cube Controls, Ascher Racing, VNM, Sim-Lab and GRID (RaceDirector), SIMSONN, Logitech G HUB |
| Motion and haptics | SimXperience SimCommander, Sim Racing Studio, Next Level Racing, D-BOX, Qubic, ButtKicker |
| Race tools | RaceLab, iOverlay, Kapps, Joel Real Timing, TinyPedal, GOFast, Garage 61, Trading Paints, VoiceAttack |
| Sound and controls | SteelSeries GG, Razer Synapse, Corsair iCUE, Audeze HQ, Voicemeeter, Wave Link, Stream Deck, NVIDIA Broadcast, TeamSpeak |
| Monitoring | MSI Afterburner, RivaTuner, HWiNFO, CapFrameX, Fan Control, AIDA64, HWMonitor, Libre Hardware Monitor, NZXT CAM |
| VR | Bigscreen Beyond, Virtual Desktop, Meta Quest Link, Pimax Play, PICO Connect, Varjo Base, ALVR, OpenKneeboard |
| Everyday | Discord, Chrome, iRacing UI, Content Manager, OBS, Spotify |

Anything else can be added with **Add app**. Spotted one that is not found?
Open an issue with the app's name and where it is installed.

## Before you use it

Apps set to close are **force closed**, so save your work first.
Web browsers are closed normally. See `README.txt` for the full list of limits.

## Testing

Double-click `tests\Run self test.bat` on Windows. It changes no screen settings and
closes none of your apps. The same test runs on GitHub after every upload (see **Actions**).
