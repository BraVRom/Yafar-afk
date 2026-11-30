# YAFAR: Yet Another Fortnite AFK Reminder

![YAFAR logo](Assets/logo.ico)

[![Release](https://img.shields.io/github/v/release/BraVRom/Yafar-afk)](https://github.com/BraVRom/Yafar-afk/releases/latest)
![Platform](https://img.shields.io/badge/platform-Windows-blue)
[![License](https://img.shields.io/github/license/BraVRom/Yafar-afk)](LICENSE)

YAFAR is a lightweight, portable Windows application that reminds Fortnite players to collect Gold XP Coins and move their character in Creative maps. Set your timers and let YAFAR handle the reminders.

**[Download the latest release](https://github.com/BraVRom/Yafar-afk/releases/latest)**

## Screenshots

![YAFAR main window](screenshots/1.png)

<details>
<summary>More screenshots</summary>

![Timer interface](screenshots/2.png)

![YAFAR running alongside Fortnite](screenshots/3.png)

</details>

These screenshots show the original interface. Version 1.1.0 added language and display options, and version 1.2.0 embeds all resources.

## Features

- Independent, recurring Gold Coins and AFK reminders.
- Custom intervals of up to 120 minutes.
- Visual notifications and sound alerts.
- Optional Always on Top mode.
- English and Spanish support with instant language switching.
- Compact mode for a smaller window.
- Single-file portable executable with embedded resources. No installation or administrator privileges required.

## Getting started

1. Download `Yafar-v1.2.0.exe` from [GitHub Releases](https://github.com/BraVRom/Yafar-afk/releases/latest).
2. Run the executable directly. No ZIP extraction or Assets folder required.
3. Set the desired intervals in minutes and start either timer or both.
4. Select EN or ES, Always on Top or Compact mode as needed.

All images, the icon and reminder sound are embedded in the executable. Timers repeat until stopped. Exclusive fullscreen applications may cover the pinned window.

## Requirements

- Windows 10 or Windows 11.
- Windows PowerShell 5.1 and .NET Framework/WPF.
- No administrator privileges for normal use.

## Run from source

Open Windows PowerShell in the repository folder:

```powershell
powershell.exe -STA -File .\Yafar.ps1
```

If execution is blocked, review the script before using a process-only execution policy override.

## Build from source

Using Windows PowerShell 5.1:

```powershell
Install-Module ps2exe -Scope CurrentUser
Import-Module ps2exe
.\Build.ps1
```

The build creates `Yafar.exe` in the project folder and `Yafar-v1.2.0.exe` with its SHA256 checksum in `dist/`. All four resources are embedded at build time. The `Assets` folder is needed only for building or running from source. PS2EXE is only required to build the application.

## FAQ

**Does YAFAR automate gameplay?**

No. It only displays reminders at user-defined intervals. It does not detect actual player inactivity, simulate input, read game memory or collect XP automatically. YAFAR is unofficial and anti-cheat compatibility is not guaranteed.

**Why might antivirus software flag the executable?**

Unsigned executables packaged using PS2EXE may trigger heuristic or reputation-based alerts. Review the [source code](Yafar.ps1), check the release checksum and build it yourself if preferred. An alert is not necessarily a false positive, and builds may not be byte-for-byte identical.

## Project

- [Changelog](CHANGELOG.md)
- [Report a bug or suggest a feature](https://github.com/BraVRom/Yafar-afk/issues)
- [Source code](Yafar.ps1)
- [MIT License](LICENSE)

Third-party artwork and trademarks belong to their respective owners. YAFAR is not affiliated with Epic Games.

Developed by **[Br4hx](https://github.com/BraVRom)**.
