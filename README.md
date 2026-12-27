# Race Mode

One click switches your Windows PC between **VR** and **monitor** sim racing.
It closes your racing apps, sets your screen, and opens everything again.

## Download

Get **RaceMode-4.8.0.zip** from the [latest release](../../releases/latest).
Windows 10 or 11. Nothing to install.

1. Right-click the zip, choose **Properties**, tick **Unblock** if you see it.
2. Right-click the zip, choose **Extract All**.
3. Open the extracted folder. **Cut** the **RaceMode** folder that has **Race Mode.bat** in it
   and **paste** it into your **Documents** folder. Your settings are saved inside that folder,
   so move it before you open the app.
4. Open **Documents > RaceMode**, double-click **Race Mode.bat** and follow Setup.

To update, copy the new files into **Documents > RaceMode** and choose **Replace**.
Your settings stay.

## Features

- **VR Gaming** and **Monitor Gaming** buttons: close, change screen, reopen
- **Switch VR to Monitor**: puts your monitor screen settings back without opening or closing any apps, from its own card or desktop icon
- **Close All Apps** for the end of a session; in VR it asks whether to put your monitor screen settings back too
- **Close VR apps**: Bigscreen Beyond, SteamVR, Pimax Play, Meta Quest Link and other headset software are closed on Monitor Gaming and Close All Apps, even when they hide in the tray (a tick box in Setup)
- **Close AI apps**: Claude, ChatGPT, Gemini, Copilot, Perplexity, Ollama and LM Studio are closed too when you switch mode or press Close All Apps (a tick box in Setup)
- The mode you last used shows as a wider, lit up card
- **Running status** tile for each app, with start, restart and close buttons
- **Start minimized** per app: to the taskbar or to the tray, where the app allows it
- **New version notice** with a one-click download (can be switched off)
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
