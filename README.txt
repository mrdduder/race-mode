RACE MODE 2.0
One click switches your PC between VR and monitor sim racing.
For Windows 10 and 11. Nothing to install.


GET STARTED
1. Before unzipping: right-click the zip > Properties > tick "Unblock" > OK.
   (If there is no Unblock box, carry on.)
2. Right-click the zip > Extract All. Put the "RaceMode" folder somewhere it can stay.
3. Open the folder and double-click "Race Mode.bat".
   Tip: have your sim apps open the first time, so every one of them is found.
4. Setup opens the first time:
     - Pick the screen settings for VR and for Monitor, or leave them as they are.
       If VR changes your screen, set Monitor to your normal setting so it switches back.
     - Optionally choose which game CrewChief starts with in each mode.
     - Check the apps it found, add any others with "Add app", and set the switches.
     - Press Save.
5. Optional: press "Create desktop shortcuts" for one-click icons on your desktop.


FINDING YOUR APPS
Race Mode looks on every drive: apps that are running, Program Files, AppData,
Documents, Windows' list of installed programs, Start menu and desktop shortcuts,
and folders such as D:\Games. It knows these:
  Core        Steam, SteamVR, SimHub, CrewChief
  Wheel gear  MOZA Pit House, Fanatec App, FanaLab, Simagic SimPro Manager,
              Simucube Tuner and True Drive, Asetek RaceHub, Conspit Link,
              PXN SimRacing, Cammus, VRS ONE, Heusinkveld SmartControl,
              Cube Controls CubeSet, Ascher Racing, VNM SimCenter
  Motion      SimXperience SimCommander, Sim Racing Studio
  Race tools  RaceLab, iOverlay, Kapps, Joel Real Timing, TinyPedal, GOFast,
              Garage 61, Trading Paints
  Sound and   Logitech G HUB, SteelSeries GG, Razer Synapse, Corsair iCUE,
  controls    Audeze HQ, Voicemeeter, Wave Link, Stream Deck, VoiceAttack,
              NVIDIA Broadcast, TeamSpeak
  Monitoring  MSI Afterburner, RivaTuner, HWiNFO, CapFrameX, Fan Control, AIDA64,
              HWMonitor, Libre Hardware Monitor, NZXT CAM
  VR          Virtual Desktop, Meta Quest Link, Pimax Play, PICO Connect,
              Varjo Base, OpenKneeboard
  Everyday    Discord, Chrome, iRacing UI, Content Manager, OBS, Spotify
Missing one? In Setup:
  - Open the app, then press "Find installed apps", or
  - press "Can't find one?" to see where each app usually lives and browse
    straight there, or
  - press "Add app" for anything at all (a desktop shortcut works too).

Starting switches are chosen to be safe, and you can change every one:
  - Wheel software stays open when you change mode.
  - Sound, mouse and keyboard software is never closed.
  - Motion, setup tools and everyday apps are not opened for you.
  - Monitoring apps are left completely alone.


WHAT THE BUTTONS DO
VR Gaming / Monitor Gaming
   Closes the apps ticked "Close on switch", sets the screen, then opens that mode's apps.
   Pressing the mode you are already in only opens apps that are not running.
Close All Apps
   Closes everything ticked "Close All". Your screen is left as it is.
Check apps
   Shows what was found. Changes nothing.
Setup
   Change anything, any time. Press Save to keep it.
   An app name in orange means it is no longer where it was: remove it and add it again.


THE SWITCHES IN SETUP
Open in VR        Start this app in VR mode.
Open on Monitor   Start this app in Monitor mode.
Close on switch   Close this app when you change mode.
Close All         Close this app with the Close All Apps button.


GOOD TO KNOW
- Apps are FORCE CLOSED. Save your work before switching.
  Chrome, Edge, Firefox and Brave are closed normally, like clicking X.
- Nothing happens while a supported game is running: iRacing, Le Mans Ultimate,
  Assetto Corsa, Assetto Corsa Competizione, Assetto Corsa EVO, Automobilista 2,
  rFactor 2, RaceRoom.
  Check that other games are closed yourself.
- Screen settings apply to your Windows MAIN display only.
- Race Mode does not touch your graphics control panel or your power plan.
- An app that runs as administrator cannot be closed by Race Mode, and Windows may
  ask for permission when it is opened.
- Microsoft Store apps cannot be opened by Race Mode (this includes
  Thrustmaster's My Thrustmaster Panel; the wheel itself does not need it open).
- Using desktop shortcuts? Keep the folder where it is. If you move it,
  open Race Mode and create the shortcuts again.


YOUR SETTINGS
Saved in %APPDATA%\RaceMode, separate from the app, so they stay when you download
a newer version. To start fresh, delete that folder.


UNINSTALL
Delete the RaceMode folder, the %APPDATA%\RaceMode folder, and the desktop shortcuts.
