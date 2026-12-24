**English** · [Русский](README.ru.md) · [简体中文](README.zh-Hans.md) · [Español](README.es.md) · [Português](README.pt.md)

<img align="right" width="108" src="Resources/Owl.png" alt="RedEyes">

# RedEyes

Keep your MacBook awake for active Codex work or Android USB charging, including with the lid closed.

**[Download for Apple silicon](https://github.com/cnc-club/RedEyes/releases/latest/download/RedEyes-Mac-arm64.zip)** · [SHA-256](https://github.com/cnc-club/RedEyes/releases/latest/download/SHA256SUMS.txt) · [0BSD](LICENSE)

| Active sessions | USB timer |
| :---: | :---: |
| <img src="docs/screenshots/en-active.png" width="348" alt="Active sessions"> | <img src="docs/screenshots/en-phone.png" width="348" alt="USB timer"> |

These screenshots show the app with sample data.

## Getting started

1. Use a MacBook with Apple silicon (M1 or later) and macOS 14 or newer. Extract the ZIP and move RedEyes.app to Applications. This build is locally signed and not notarized by Apple. macOS may ask you to approve it. You can also build from source.
2. Open RedEyes from the Dock or click the owl in the menu bar. Click **Set up** once and approve the closed-lid service in macOS. Leave the lid open until the app says **You can close the lid**.
3. Launch a local Codex task. Only running sessions count. Scheduled jobs, idle tabs, and completed or interrupted work are excluded. RedEyes releases its sleep request when the last task finishes, unless charging is still active.
4. For Android, connect the phone by USB before closing the lid. Check charging on the phone. Detection depends on USB descriptors. For a power-only cable or an unrecognized device, use **Charging timer** for 30 minutes to 4 hours. A detected phone keeps the Mac awake until unplugged, even at full charge. The timer runs independently. RedEyes can’t control USB wattage or read the phone’s charge.
5. Choose the language from the gear menu. Login launch is on by default. Closing the window keeps RedEyes running. Turning it off or quitting with ⌘Q releases sleep prevention. Other apps can still prevent sleep.

## Power and privacy

Keep the Mac ventilated and out of bags while awake. RedEyes allows sleep on critical overheating or at 10% battery or less when unplugged. While preventing sleep, RedEyes requests display sleep if the MacBook lid is closed and its built-in screen is still on. With an external display connected, macOS manages the screens.

RedEyes reads status metadata in local Codex databases, checks session locks and USB descriptors, and makes no network requests. It doesn’t read messages or require Android debugging. Codex’s internal schema may change. If status is unavailable, check before closing the lid.

Only the small helper runs as administrator. It temporarily sets macOS SleepDisabled and restores it when the client disconnects or stops renewing its lease. The service persists across restarts. To uninstall, disable Open at login, use **Remove lid service** in the gear menu, quit, and move the app to Trash.

## Build and test

Requires Apple Command Line Tools. For a local build, run these commands in the project directory.

```sh
./build.sh
./test.sh
open RedEyes.app
```

## License

[Zero-Clause BSD](LICENSE) · [cnc-club/RedEyes](https://github.com/cnc-club/RedEyes)

If you redistribute or adapt RedEyes, a link to the original project is appreciated and entirely optional.
