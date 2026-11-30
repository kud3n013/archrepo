# Zalo for Linux (`zalo-for-linux`)

[![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/archrepo/actions/workflows/build.yml)
[![version](https://img.shields.io/badge/version-26.11.20--1-blue)](https://github.com/kud3n013/archrepo/releases/tag/packages)
[![type](https://img.shields.io/badge/type-original-blue)](#changes-from-upstream)
[![upstream](https://img.shields.io/badge/upstream-github-informational)](https://github.com/VN-Linux-Family/zalo-for-linux)

Zalo messaging client for Linux, repackaged from the community port's ZaDark AppImage. The app is installed as upstream ships it: its own Linux title bar, theme sync and menus.

---

## 📥 Installation

```bash
sudo pacman -S zalo-for-linux
```

---

## 🔍 Package Information

| Attribute | Value |
|---|---|
| **Package Name** | `zalo-for-linux` |
| **Current Version** | `26.11.20-1` |
| **Package Type** | **Original (repackaged AppImage, unmodified `app.asar`)** |
| **Build Status** | `passing` |
| **Upstream Project** | [VN-Linux-Family/zalo-for-linux](https://github.com/VN-Linux-Family/zalo-for-linux) |
| **Category** | Communication |
| **Electron Runtime** | 43, bundled by upstream |

---

### Overview
Upstream ports Zalo's macOS app to Linux and ships it as an AppImage in two variants. This package uses the ZaDark one (`Zalo-<ver>+ZaDark-<zadark>-<commit>-x86_64.AppImage`), never the `-Original-` one.

The AppImage is a uruntime executable with a DwarFS image appended. No DwarFS tool is in the Arch repos, so `prepare()` uses the runtime's own `--appimage-extract`. The runtime is statically linked and needs no FUSE. Inside is a plain electron-builder AppDir: the Electron binary uses the system dynamic loader.

Since 26.11.20 upstream runs on Electron 43 and draws its own Linux title bar with a Window Controls Overlay. Its own patches also sync the window with the system light/dark setting.

### Changes from upstream
- **Runs against the system libraries.** The application tree goes to `/opt/zalo-for-linux` without upstream's `usr/` folder (GTK2 `libappindicator`/`libindicator`, `gconf`, copies of `libnotify`, `libXss` and `libXtst`; nothing loads them). The launcher sets no `LD_LIBRARY_PATH` or `GSETTINGS_SCHEMA_DIR`.
- **Launcher** `/usr/bin/zalo` reads the flags file and runs native Wayland in a Wayland session. A `--ozone-platform…` flag in `zalo-flags.conf` or on the command line always wins.
- **Build-time check.** `prepare()` fails if Electron stops linking GTK directly (see [GTK modules](#gtk-modules)).
- **Icon** from the AppImage (512 px).

### GTK modules
Unlike the `claude-desktop` and `obsidian` launchers, this one does not pin GTK modules with `LD_PRELOAD`. That workaround is for Electron builds that load GTK with `dlopen()` and unload it again. Zalo's Electron links GTK directly and never unloads it, and the build fails if that changes. If Zalo ever crashes on a theme switch under X11, preload the modules, for example:

```bash
LD_PRELOAD=/usr/lib/gtk-3.0/modules/libcolorreload-gtk-module.so zalo
```

### Not shipped from upstream
- `usr/` from the AppImage (see above), `AppRun`, and the AppImage's own desktop file.

---

## ⚙️ Configuration & Flags

Configuration file: `~/.config/zalo-flags.conf` (wins over `/etc/zalo-flags.conf`). One flag per line.

```bash
# Force a display backend:
# --ozone-platform=wayland
# --ozone-platform=x11

# High-DPI scaling:
# --force-device-scale-factor=1.5
```

### Optional dependencies
- **Voice and video calls:** `python`, `opus`, `libpulse` (`pactl`, `pacat`, `parec`)
- **Screenshots:** `python` (XDG screenshot portal), `grim` (wlroots compositors), `imagemagick` (X11)
- Pasting images needs nothing extra: upstream uses Electron's clipboard API.

### Testing notes
Zalo keeps its data in `$XDG_CONFIG_HOME/ZaloData`, outside Electron's `--user-data-dir`. So a test instance needs its own `XDG_CONFIG_HOME` as well, or it shares data with your real profile.

---

## 🔗 Related Links

- [Upstream Repository](https://github.com/VN-Linux-Family/zalo-for-linux)
- [archrepo Releases](https://github.com/kud3n013/archrepo/releases/tag/packages)
- [Back to archrepo README](../README.md)
