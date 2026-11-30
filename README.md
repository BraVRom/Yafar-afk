# YAFAR — Yet Another Fortnite AFK Reminder

**YAFAR** is a lightweight, unofficial Windows reminder utility for Fortnite players. It provides two independent, recurring timers for Gold XP Coins and AFK reminders. No installation or administrator privileges are required.

## Features

- Independent Gold Coins and AFK reminders, with configurable intervals (up to 120 minutes).
- Visual pop-up notifications and sound alerts.
- Optional **Always on top** mode.
- English and Spanish interface, switchable without restarting.
- Compact mode for a smaller window.
- Portable distribution and open-source PowerShell/WPF implementation.

YAFAR is a reminder only. It does not detect actual player inactivity, simulate keyboard or mouse input, read game memory, inject code or collect XP automatically. Timer intervals are user-configured and may not match the rules of every Creative map. YAFAR is not affiliated with Epic Games; compatibility with any anti-cheat system is not guaranteed.

## Download and use

1. Download the portable ZIP from [GitHub Releases](https://github.com/BraVRom/Yafar-afk/releases).
2. Extract the entire archive into a folder.
3. Run `Yafar.exe` and set the desired intervals in minutes.
4. Start either timer or both. Each timer repeats until stopped.
5. Choose **EN / ES**, **Always on top** or **Compact** as desired.

Keep the `Assets` folder next to the executable:

```text
YAFAR/
├── Yafar.exe
└── Assets/
    ├── background.png
    ├── xp.png
    ├── logo.ico
    └── reminder.wav
```

The reminder window stays above normal desktop windows when pinned. Exclusive fullscreen applications may still cover it.

## Requirements

- Windows 10 or Windows 11 with Windows PowerShell 5.1 and .NET Framework/WPF.
- No installation or administrator privileges for normal use.

## Run from source

Open Windows PowerShell in the repository folder:

```powershell
powershell.exe -STA -File .\Yafar.ps1
```

If your execution policy blocks the downloaded script, review its contents before running it with a process-only policy override.

## Build the portable executable

From Windows PowerShell 5.1:

```powershell
Install-Module ps2exe -Scope CurrentUser
Import-Module ps2exe
.\Build.ps1
```

The build script creates `Yafar.exe` and a portable ZIP under `dist/`. PS2EXE is required for building, not for running the packaged utility.

## Antivirus notices

Unsigned executables packaged with PS2EXE may trigger heuristic or reputation-based alerts. An alert is not automatically a false positive. Review the [source code](Yafar.ps1), build it yourself if preferred, and follow your security software's guidance. Builds are not guaranteed to be byte-for-byte identical.

## Contributing

Bug reports and feature requests are welcome via [GitHub Issues](https://github.com/BraVRom/Yafar-afk/issues).

## License and author

Source code is licensed under the [MIT License](LICENSE). Third-party artwork and trademarks remain subject to their respective rights.

Developed by **[Br4hx](https://github.com/BraVRom)**.
