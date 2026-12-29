# ChatGPT Desktop (`chatgpt-desktop`)

[![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml)
[![version](https://img.shields.io/badge/version-26.1218.102019--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages)
[![type](https://img.shields.io/badge/type-modified-orange)](#native-window-controls)
[![upstream](https://img.shields.io/badge/upstream-website-informational)](https://chatgpt.com/download)

This unofficial Arch package repacks OpenAI’s Linux desktop app, including the Codex interface, from the [stable amd64 Debian repository](https://persistent.oaistatic.com/codex-app-prod/linux/deb/dists/stable/main/binary-amd64/Packages).

## Installation

```bash
sudo pacman -S chatgpt-desktop
```

If several repositories offer this package, select the kar repository explicitly using its name in `pacman.conf`. For example, use `sudo pacman -S archrepo/chatgpt-desktop` if it is listed as `[archrepo]`. Fully quit the app and reopen it with `chatgpt` or the ChatGPT desktop entry.

## Package information

| Attribute | Value |
|---|---|
| Version | `26.1218.102019-1` |
| Package type | Modified |
| License | OpenAI proprietary |
| Install path | `/usr/lib/chatgpt` |
| Launcher | `/usr/bin/chatgpt` |
| Updates | pacman |

## Native window controls

The main and detached windows request the window manager’s frame. The app’s own minimize, maximize and close overlay disappears. Navigation and menu controls remain in the app. A tiling compositor such as Hyprland may leave the window without a title bar.

The package adds a CommonJS bootstrap to `resources/app.asar` and changes its entry point. The build checks the window options and compares unpacked native modules with the originals. The separate web interface archive is unchanged.

To restore the original controls for one launch, quit all ChatGPT windows and run `CHATGPT_CSD=1 chatgpt`.

## Launcher settings

The launcher reads one argument per line from `~/.config/chatgpt-flags.conf` (or `$XDG_CONFIG_HOME/chatgpt-flags.conf`), falling back to `/etc/chatgpt-flags.conf`. It selects Wayland when available unless you specify an Ozone platform. To use XWayland, add `--ozone-platform=x11`.
