# Reclaim (`reclaim`)

[![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/archrepo/actions/workflows/build.yml)
[![version](https://img.shields.io/badge/version-0.2.8--1-blue)](https://github.com/kud3n013/archrepo/releases/tag/packages)
[![type](https://img.shields.io/badge/type-original-blue)](#overview)
[![upstream](https://img.shields.io/badge/upstream-github-informational)](https://github.com/sudo-py-dev/reclaim)

Read-only file recovery for drives and disk images. Rust and Slint, built from the upstream release.

---

## 📥 Installation

```bash
sudo pacman -S reclaim
```

The command and the menu name are both `reclaim` / **Reclaim**.

---

## 🔍 Package Information

| Attribute | Value |
|---|---|
| **Package Name** | `reclaim` |
| **Current Version** | `0.2.8-1` |
| **Package Type** | **Original** |
| **Build Status** | `passing` |
| **Upstream Project** | [sudo-py-dev/reclaim](https://github.com/sudo-py-dev/reclaim) |
| **License** | MIT |
| **Category** | Core Application |

---

### Overview
Reclaim scans unused space on NTFS, FAT, exFAT, ext2/3/4 and HFS+ volumes, and raw disk images, then saves the files you pick. Scanning only reads the source. Save recovered files to a different drive.

### Packaging Details
- **Source**: the `v0.2.8` GitHub release tarball (`archive/refs/tags/v0.2.8.tar.gz`), verified with SHA-256. `cargo build --frozen --release --locked` uses the committed `Cargo.lock` and upstream's release profile (fat LTO, stripped).
- **Installed paths**: `/usr/bin/reclaim`, `/usr/share/applications/io.github.reclaim.Reclaim.desktop`, the 256×256 icon `io.github.reclaim.Reclaim.png`, and the MIT and DejaVu license texts.
- **Runtime libraries**: fontconfig and glibc are linked. libx11, libxcb, libxkbcommon, libxkbcommon-x11, wayland, libglvnd, libxcursor, libxi and libxrandr are loaded when a window opens.
- **Optional**: `udisks2` and `polkit` to open a drive the user cannot read directly; `xdg-desktop-portal` (and `xdg-desktop-portal-gtk`) for the folder picker.
- **Name**: no package named `reclaim` is in the official Arch repositories or the AUR. The name is unchanged.
- **Updates**: the upstream bot follows the latest GitHub release. The in-app updater installs upstream's Debian package. On Arch, leave that control alone and update with pacman.
- There is no `--help` or `--version` flag. Without a D-Bus session address the program exits and says a desktop session is required.

---

## 🔗 Related Links

- [Upstream Repository](https://github.com/sudo-py-dev/reclaim)
- [Release v0.2.8](https://github.com/sudo-py-dev/reclaim/releases/tag/v0.2.8)
- [archrepo Releases](https://github.com/kud3n013/archrepo/releases/tag/packages)
- [Back to archrepo README](../README.md)
