# Cursor (`cursor`)

[![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/archrepo/actions/workflows/build.yml)
[![version](https://img.shields.io/badge/version-3.32.25--2-blue)](https://github.com/kud3n013/archrepo/releases/tag/packages)
[![type](https://img.shields.io/badge/type-modified-orange)](#overview)
[![upstream](https://img.shields.io/badge/upstream-website-informational)](https://www.cursor.com)

AI-first code editor built for pair programming with artificial intelligence, packaged from the official Debian x86_64 release with GTK3 crash prevention, and native Wayland flags support.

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
| **Current Version** | `3.32.25-2` |
| **Package Type** | **Modified (launcher only)** |
| **Build Status** | `passing` |
| **Upstream Project** | [Cursor · Download](https://cursor.com/download) |
| **Category** | Development / IDE |

---

### Overview
Cursor is an AI-powered code editor based on VS Code, engineered from the ground up for deep AI integration, intelligent autocomplete, conversational codebase indexing, and multi-file editing.

### Desktop Environment Integration
- **Unmodified app**: Cursor's files are installed as shipped in the official `.deb`; its own menu bar and title bar are unchanged.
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

## 🔗 Related Links

- [Upstream download page](https://cursor.com/download)
- [Cursor CLI package](cursor-cli.md)
- [archrepo Releases](https://github.com/kud3n013/archrepo/releases/tag/packages)
- [Back to archrepo README](../README.md)
