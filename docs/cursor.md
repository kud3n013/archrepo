# Cursor (`cursor`)

[![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/archrepo/actions/workflows/build.yml)
[![version](https://img.shields.io/badge/version-3.36.4--3-blue)](https://github.com/kud3n013/archrepo/releases/tag/packages)
[![type](https://img.shields.io/badge/type-modified-orange)](#desktop-environment-integration)
[![upstream](https://img.shields.io/badge/upstream-website-informational)](https://www.cursor.com)

AI-first code editor built for pair programming with artificial intelligence, packaged from the official Debian x86_64 release with the window manager's title bar, GTK3 crash prevention, and native Wayland flags support.

---

## 📥 Installation

```bash
sudo pacman -S cursor
```

---

## 🔍 Package Information

| Attribute | Value |
|---|---|
| **Package Name** | `cursor` |
| **Current Version** | `3.36.4-3` |
| **Package Type** | **Modified** |
| **Build Status** | `passing` |
| **Upstream Project** | [Cursor · Download](https://cursor.com/download) |
| **Category** | Development / IDE |

---

### Overview
Cursor is an AI-powered code editor based on VS Code, engineered from the ground up for deep AI integration, intelligent autocomplete, conversational codebase indexing, and multi-file editing.

### Desktop Environment Integration
- **Title bar**: Windows get the window manager's frame, and the minimize, maximize and close buttons Cursor draws in the page are hidden. This covers the editor, editors moved to their own window, and both versions of the Agents window: the built-in one and the newer "Molten" one (`resources/app/molten`), which Cursor turns on per account. The in-page bar with the menu and layout buttons stays. Cursor treats `"window.titleBarStyle": "native"` as `custom`, so a setting can't do this. No upstream file is edited apart from `main` in `package.json`, which `patch-titlebar.js` points at `cursor-bootstrap.js`; the build fails if upstream changes the code the bootstrap relies on.
- **GTK3 Module Pinning (Crash Prevention)**: Pins all `/usr/lib/gtk-3.0/modules/*.so` via `LD_PRELOAD` under KDE Plasma to prevent `dlclose()` unmapping segfaults (Signal 11 `SEGV_ACCERR`) during dynamic theme switches.
- **Native Wayland**: In any Wayland session, runs on native Wayland (`--ozone-platform-hint=auto` and `--enable-wayland-ime`).
- **`grok-build`**: The command shipped in the official `.deb`. `grok-build` and `grok-build editor` open the editor. `grok-build agent` runs `cursor-agent` from the `cursor-cli` package instead of downloading a copy into the home directory.
- **Intelligent CLI routing**: `cursor --help` and `cursor --version` skip GUI flags. `cursor agent` runs the `cursor-cli` package.

---

## ⚙️ Configuration & Flags

Configuration file: `~/.config/cursor-flags.conf`

```bash
# Display server backend (Wayland / X11)
# Cursor launcher enables native Wayland automatically when WAYLAND_DISPLAY is present.
--ozone-platform-hint=auto
--enable-wayland-ime

# Optional: High-DPI UI scaling
# --force-device-scale-factor=1.5

# Optional: Password store backend (gnome-libsecret, kwallet5, kwallet6, basic)
# --password-store=basic
```

Environment variables:

| Variable | Effect |
|---|---|
| `CURSOR_CSD=1` | Keep upstream's frameless window and in-page buttons |

## 🔗 Related Links

- [Upstream download page](https://cursor.com/download)
- [Cursor CLI package](cursor-cli.md)
- [archrepo Releases](https://github.com/kud3n013/archrepo/releases/tag/packages)
- [Back to archrepo README](../README.md)
