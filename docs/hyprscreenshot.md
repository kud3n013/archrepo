# hyprscreenshot (`hyprscreenshot`)

[![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/archrepo/actions/workflows/build.yml)
[![version](https://img.shields.io/badge/version-0.1.0--1-blue)](https://github.com/kud3n013/archrepo/releases/tag/packages)
[![type](https://img.shields.io/badge/type-original-blue)](#overview)
[![upstream](https://img.shields.io/badge/upstream-github-informational)](https://github.com/hyprwm/hyprscreenshot)

Screenshot utility for Wayland compositors from the Hyprland project, built with hyprtoolkit from the upstream release.

---

## 📥 Installation

```bash
sudo pacman -S hyprscreenshot
```

The command is `hyprscreenshot`. The menu entry is **Screenshot**.

---

## 🔍 Package Information

| Attribute | Value |
|---|---|
| **Package Name** | `hyprscreenshot` |
| **Current Version** | `0.1.0-1` |
| **Package Type** | **Original** |
| **Build Status** | `passing` |
| **Upstream Project** | [hyprwm/hyprscreenshot](https://github.com/hyprwm/hyprscreenshot) |
| **License** | BSD-3-Clause |
| **Category** | Utility (Screenshot) |

---

### Overview
Select a region, a monitor or every monitor, annotate the capture, add rounded corners or a shadow, then copy it, save it, or both. It can also capture without interaction (`--region`, `--monitor`, `--all`), write the PNG to stdout (`--stdout`), send a notification (`--notify`) and show the text in the selection with OCR (`--ocr eng`). Run `hyprscreenshot --help` for all options.

Example Hyprland binding:

```ini
bind = , Print, exec, hyprscreenshot
```

### Packaging Details
- **Source**: the `v0.1.0` GitHub release tarball (`archive/refs/tags/v0.1.0.tar.gz`), verified with SHA-256, built with CMake and Ninja (build type `None`, so makepkg's flags apply).
- **Installed paths**: `/usr/bin/hyprscreenshot`, `/usr/share/applications/hyprscreenshot.desktop` and the BSD-3-Clause license.
- **Runtime libraries**: hyprtoolkit (>= 0.8.0), hyprutils (>= 0.14.3), cairo, pixman, libpng and libxkbcommon from the Arch repositories.
- **Optional**: `wl-clipboard` (copy to clipboard), `libnotify` (`--notify`), `tesseract` plus a language pack such as `tesseract-data-eng` (OCR). `libtesseract.so.5` is loaded at runtime when present; without it the slower `tesseract` command is used.
- **Name**: the AUR also has `hyprscreenshot`, `hyprscreenshot-bin` and `hyprscreenshot-git`. This package conflicts with the `-bin` and `-git` variants and replaces `-bin`.
- **Updates**: the upstream bot follows the latest GitHub release.
- **Library bumps**: the binary links `libhyprtoolkit.so.8` and `libhyprutils.so.13`. The dependencies are not pinned to these sonames, so `pacman -Syu` is never blocked. If Arch moves to a new soname before the next upstream release, the package needs a `pkgrel` rebuild.

---

## 🔗 Related Links

- [Upstream Repository](https://github.com/hyprwm/hyprscreenshot)
- [Release v0.1.0](https://github.com/hyprwm/hyprscreenshot/releases/tag/v0.1.0)
- [AUR Package](https://aur.archlinux.org/packages/hyprscreenshot)
- [archrepo Releases](https://github.com/kud3n013/archrepo/releases/tag/packages)
- [Back to archrepo README](../README.md)
