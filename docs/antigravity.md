# Google Antigravity (`antigravity`)

[![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/archrepo/actions/workflows/build.yml)
[![version](https://img.shields.io/badge/version-2.43.0--2-blue)](https://github.com/kud3n013/archrepo/releases/tag/packages)
[![type](https://img.shields.io/badge/type-modified-orange)](#modifications-in-archrepo)
[![upstream](https://img.shields.io/badge/upstream-website-informational)](https://antigravity.google)

Google's agentic development platform, packaged from the official Linux x64 tarball with the window manager's title bar and a light/dark theme that follows the desktop.

---

## 📥 Installation

```bash
sudo pacman -S antigravity
```

---

## 🔍 Package Information

| Attribute | Value |
|---|---|
| **Package Name** | `antigravity` |
| **Current Version** | `2.43.0-2` |
| **Package Type** | **Modified** |
| **Upstream Project** | [Google Antigravity](https://antigravity.google) |
| **Install Path** | `/opt/antigravity` |
| **Launcher** | `/usr/bin/antigravity` |

---

## Modifications in `archrepo`

No upstream file is edited. `patch-asar.js` adds `antigravity-bootstrap.js` to `app.asar` and points `package.json`'s `main` at it; the bootstrap then loads the original `dist/main.js`. The build fails if the entry point moves, if upstream's window button code changes, or if `app.asar.unpacked` comes out different from upstream's.

On Linux the bootstrap:

- **Title bar.** App windows get the window manager's frame instead of upstream's frameless window, and the page no longer draws its own minimize, maximize and close buttons.
- **Menu.** The app's own in-page menu bar is kept as upstream draws it.
- **Theme.** The page already follows the desktop: Electron 44 reads the XDG portal's `color-scheme` and updates `prefers-color-scheme` live. The main window's background color comes from the page. For SSH windows and dialogs the bootstrap keeps it in step when the app's theme is set to follow the system (the default).

The launcher (`antigravity.sh`):

- reads flags from `~/.config/antigravity-flags.conf`, or `/etc/antigravity-flags.conf` if the user file is missing;
- runs native Wayland in a Wayland session, unless an `--ozone-platform` flag is set;
- under X11, pins the GTK3 modules with `LD_PRELOAD` (Electron's `dlclose()` of GTK otherwise crashes);
- sets `CHROME_DESKTOP=antigravity.desktop`, which also makes the packaged entry the `antigravity://` sign-in handler.

---

## ⚙️ Configuration

Flags file: `~/.config/antigravity-flags.conf` (one flag per line).

```bash
# Force a display backend
--ozone-platform=wayland
# HiDPI scaling
--force-device-scale-factor=1.5
```

Environment variables:

| Variable | Effect |
|---|---|
| `ANTIGRAVITY_CSD=1` | Keep upstream's frameless window and in-page buttons |

---

## 🔗 Related Links

- [Upstream website](https://antigravity.google)
- [archrepo Releases](https://github.com/kud3n013/archrepo/releases/tag/packages)
- [Back to archrepo README](../README.md)
