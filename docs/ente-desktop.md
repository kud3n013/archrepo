# Ente Photos (`ente-desktop`)

[![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/archrepo/actions/workflows/build.yml)
[![version](https://img.shields.io/badge/version-2.0.0--1-blue)](https://github.com/kud3n013/archrepo/releases/tag/packages)
[![type](https://img.shields.io/badge/type-modified-orange)](#modifications-in-archrepo)
[![upstream](https://img.shields.io/badge/upstream-GitHub-informational)](https://github.com/ente/ente/tree/main/desktop)

Desktop app for Ente Photos, the end-to-end encrypted photo storage and backup service, with the window manager's title bar and updates handled by pacman.

---

## 📥 Installation

```bash
sudo pacman -S ente-desktop
```

---

## 🔍 Package Information

| Attribute | Value |
|---|---|
| **Package Name** | `ente-desktop` |
| **Current Version** | `2.0.0-1` |
| **Package Type** | **Modified** |
| **Upstream Project** | [ente/ente (desktop)](https://github.com/ente/ente/tree/main/desktop), builds on [ente/photos-desktop](https://github.com/ente/photos-desktop/releases) |
| **Install Path** | `/opt/ente-desktop` |
| **Launcher** | `/usr/bin/ente-desktop` |

---

### Overview
The package takes the `ente-<version>-x64.pacman` that upstream's electron-builder publishes on `ente/photos-desktop` and installs its files under `/opt/ente-desktop`. It keeps the bundled Electron: the bundled `ffmpeg`, `vips` and ONNX Runtime are built for it. The nightly check follows `ente/photos-desktop` GitHub releases.

The package is named `ente-desktop` (command `ente-desktop`) because `ente` is the command of the separate Ente CLI.

## Modifications in `archrepo`

No upstream file is edited. `patch-asar.js` adds `ente-desktop-bootstrap.js` to `app.asar` and points `package.json`'s `main` at it; the bootstrap then loads the original `app/main.js`.

On Linux the bootstrap:

- **Title bar.** The main window gets the window manager's frame (as Zotero does in this repository) instead of upstream's frameless window with Chromium's overlay buttons. The page sizes its title strip with `env(titlebar-area-height)`, which is 0 without the overlay, so the strip disappears instead of leaving an empty band. The File / Edit / View / Help menu bar is hidden until Alt is pressed.
- **Theme.** The app follows the system theme by default (Electron reads the XDG portal's `color-scheme`). When the theme changes, the window background is updated with it; upstream recolored the overlay buttons at that point.
- **Updates.** electron-updater is turned off. Upstream would download its own `ente` pacman package and install it with `pkexec`, replacing this one.
- **Launch at login.** The autostart entry (`~/.config/autostart/ente-desktop.desktop`) runs `/usr/bin/ente-desktop --hidden`, so it goes through the launcher and its flags.

The launcher (`ente-desktop.sh`):

- reads flags from `~/.config/ente-desktop-flags.conf`, or `/etc/ente-desktop-flags.conf` if the user file is missing;
- runs native Wayland in a Wayland session, unless an `--ozone-platform` flag is set;
- under X11, pins the GTK3 modules with `LD_PRELOAD` (Electron's `dlclose()` of GTK otherwise crashes);
- sets `CHROME_DESKTOP=ente-desktop.desktop`, which makes the packaged entry the `ente://` handler used for passkey sign-in.

### Desktop integration
- **Tray.** Closing the window hides it to the tray icon, as upstream does. Quit from the tray menu. GNOME needs the AppIndicator extension (`gnome-shell-extension-appindicator`).
- **Window class.** The Wayland app ID is `ente`; the desktop entry sets `StartupWMClass=ente` so docks group the window with its launcher.

---

## ⚙️ Configuration

Flags file: `~/.config/ente-desktop-flags.conf` (one flag per line).

```bash
# Force a display backend
--ozone-platform=x11
# HiDPI scaling
--force-device-scale-factor=1.5
```

Environment variables:

| Variable | Effect |
|---|---|
| `ENTE_CSD=1` | Keep upstream's frameless window |

---

## 🔗 Related Links

- [Ente Photos](https://ente.com)
- [Upstream source (ente/ente, desktop)](https://github.com/ente/ente/tree/main/desktop)
- [Upstream releases (ente/photos-desktop)](https://github.com/ente/photos-desktop/releases)
- [archrepo Releases](https://github.com/kud3n013/archrepo/releases/tag/packages)
- [Back to archrepo README](../README.md)
