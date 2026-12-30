# Jellyfin Desktop (`jellyfin-desktop`)

[![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml)
[![version](https://img.shields.io/badge/version-2.1.0pre2--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages)
[![type](https://img.shields.io/badge/type-original-blue)](#overview)
[![upstream](https://img.shields.io/badge/upstream-github-informational)](https://github.com/jellyfin/jellyfin-desktop)

Jellyfin media client built with Qt WebEngine and an embedded mpv player, compiled from the upstream tag.

---

## 📥 Installation

```bash
sudo pacman -S jellyfin-desktop
```

The command is `jellyfin-desktop`. The menu entry is **Jellyfin Desktop**.

---

## 🔍 Package Information

| Attribute | Value |
|---|---|
| **Package Name** | `jellyfin-desktop` |
| **Current Version** | `2.1.0pre2-1` |
| **Package Type** | **Original** |
| **Build Status** | `passing` |
| **Upstream Project** | [jellyfin/jellyfin-desktop](https://github.com/jellyfin/jellyfin-desktop) |
| **License** | GPL-2.0-only |
| **Category** | Multimedia (Media Client) |

---

### Overview
Connects to a Jellyfin server and plays media through mpv, with hardware decoding, audio passthrough and more formats without transcoding. It needs a Jellyfin server; Arch ships one as `jellyfin-server`.

Settings, logs and an optional `mpv.conf` are kept per profile in `~/.local/share/jellyfin-desktop/profiles/<profile-id>/`. Settings from the older Jellyfin Media Player are not migrated.

### Packaging Details
- **Version**: upstream marks every 2.x release as a pre-release, and its latest stable release (1.12.0) is the retired Qt 5 app. This package follows the 2.x tags. The tag `v2.1.0-pre2` becomes `2.1.0pre2`, which pacman sorts before the final `2.1.0`.
- **Source**: the tag tarball, verified with SHA-256 and built unpatched with CMake and Ninja (build type `None`, so makepkg's flags apply). Upstream's update check is left off.
- **Runtime libraries**: mpv, MpvQt, Qt 6 WebEngine, SDL2 (game controllers) and libcec (HDMI-CEC) from the Arch repositories.
- **Optional**: `lirc` for infrared remotes.
- **Name**: the AUR has `jellyfin-desktop` and `jellyfin-desktop-git`. This package conflicts with the `-git` variant.
- **Updates**: the upstream bot lists the repository's `v*` tags with `git ls-remote` and takes the newest `vX.Y.Z` or `vX.Y.Z-preN`.
- **Library bumps**: the binary links `libmpv.so.2`, `libMpvQt.so.4` and `libcec.so.8`. The dependencies are not pinned to these sonames, so `pacman -Syu` is never blocked. If Arch moves to a new soname before the next upstream release, the package needs a `pkgrel` rebuild.

---

## 🔗 Related Links

- [Upstream Repository](https://github.com/jellyfin/jellyfin-desktop)
- [Release v2.1.0-pre2](https://github.com/jellyfin/jellyfin-desktop/releases/tag/v2.1.0-pre2)
- [AUR Package](https://aur.archlinux.org/packages/jellyfin-desktop)
- [kar Releases](https://github.com/kud3n013/kar/releases/tag/packages)
- [Back to kar README](../README.md)
