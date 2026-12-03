# Files (`folio`)

[![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/archrepo/actions/workflows/build.yml)
[![version](https://img.shields.io/badge/version-0.8.1--1-blue)](https://github.com/kud3n013/archrepo/releases/tag/packages)
[![type](https://img.shields.io/badge/type-original-blue)](#overview)
[![upstream](https://img.shields.io/badge/upstream-github-informational)](https://github.com/omacom/folio)

Omarchy's file manager, shown in the menu as **Files**. Qt Quick and C++, built from the upstream release.

---

## 📥 Installation

```bash
sudo pacman -S folio
```

The launcher name is **Files**. The command is `folio`.

---

## 🔍 Package Information

| Attribute | Value |
|---|---|
| **Package Name** | `folio` |
| **Current Version** | `0.8.1-1` |
| **Package Type** | **Original** |
| **Build Status** | `passing` |
| **Upstream Project** | [omacom/folio](https://github.com/omacom/folio) |
| **License** | MIT |
| **Category** | Core Application |

---

### Overview
Files is a keyboard-first file manager: Finder-style columns, an in-place list and a grid, Space to preview, and a sidebar for home, pins, Recents, Trash and drives. `folio chooser` is an xdg-desktop-portal file chooser for other apps' Open and Save dialogs.

### Packaging Details
- **Source**: the `v0.8.1` GitHub release tarball (`archive/refs/tags/v0.8.1.tar.gz`), verified with SHA-256. The same checksum is in [omarchy-pkgs](https://github.com/omacom/omarchy-pkgs/blob/master/pkgbuilds/folio/PKGBUILD).
- **Build**: CMake with `-DCMAKE_BUILD_TYPE=None` and `-DBUILD_TESTING=OFF`, then `cmake --install`. That installs the binary, both desktop files, the portal file, D-Bus services, the icon, docs and bundled plugins.
- **Installed paths**: `/usr/bin/folio`, `/usr/share/applications/folio.desktop` (Name=Files), `/usr/share/applications/folio-chooser.desktop`, `/usr/share/xdg-desktop-portal/portals/folio.portal`, `/usr/share/folio/plugins/`.
- **Runtime dependencies**: Qt 6 (base, declarative, imageformats, multimedia, svg, wayland), glib2, fontconfig, wayland, zlib, hicolor-icon-theme, sh (the bundled plugins' scripts) and libarchive (`bsdtar`, which Folio runs to compress, extract and list archives). The upstream MIT license is installed under `/usr/share/licenses/folio/`.
- **Optional**: `qt6-webengine` for PDF previews, `ffmpegthumbnailer` / `papers` / `poppler` / `glycin` for thumbnails, `gvfs` for remote folders, `udisks2` for mount, eject, format and burn, `xdg-terminal-exec` for Open Terminal Here, and `tailscale` + `jq`, `dropbox-cli` or `localsend` for the bundled plugins. `dropbox-cli` and `localsend` are the commands the plugins run; they are not in the official Arch repositories.
- **Conflicts** with `nautilus`: both install `/usr/share/dbus-1/services/org.freedesktop.FileManager1.service` ("Show in folder").
- **Same package name elsewhere**: the AUR package `folio` is an unrelated GNOME Markdown notes app ([toolstack/folio](https://github.com/toolstack/folio)). Its version (`25.02`) sorts newer than `0.8.1`, so an installed copy is not replaced by `pacman -Syu`. This package is Omarchy's file manager.
- **Updates**: the upstream bot follows the latest GitHub release. Tags are `v<version>`; `pkgver` is the version without the `v`.

### File chooser
To use Files for other apps' Open and Save dialogs, set the portal preference (Hyprland example from upstream):

```ini
[preferred]
default=hyprland;gtk
org.freedesktop.impl.portal.FileChooser=folio
```

in `~/.config/xdg-desktop-portal/hyprland-portals.conf`, then `systemctl --user restart xdg-desktop-portal`.

---

## 🔗 Related Links

- [Upstream Repository](https://github.com/omacom/folio)
- [Omarchy package recipe](https://github.com/omacom/omarchy-pkgs/blob/master/pkgbuilds/folio/PKGBUILD)
- [archrepo Releases](https://github.com/kud3n013/archrepo/releases/tag/packages)
- [Back to archrepo README](../README.md)
