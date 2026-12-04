# Proton Pass CLI (`proton-pass-cli`)

[![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/archrepo/actions/workflows/build.yml)
[![version](https://img.shields.io/badge/version-2.8.1--1-blue)](https://github.com/kud3n013/archrepo/releases/tag/packages)
[![type](https://img.shields.io/badge/type-modified-orange)](#overview)
[![upstream](https://img.shields.io/badge/upstream-website-informational)](https://protonpass.github.io/pass-cli)

Official Proton Pass command-line client for managing vaults, items and secrets from the terminal and from scripts.

---

## 📥 Installation

```bash
sudo pacman -S proton-pass-cli
```

---

## 🔍 Package Information

| Attribute | Value |
|---|---|
| **Package Name** | `proton-pass-cli` |
| **Current Version** | `2.8.1-1` |
| **Package Type** | **Modified** |
| **Build Status** | `passing` |
| **Upstream Project** | [Proton Pass CLI](https://protonpass.github.io/pass-cli) |
| **License** | GPL-3.0-or-later |
| **Category** | CLI Tool |

---

### Overview
Repackages Proton's prebuilt `pass-cli` binary (x86_64, glibc). The command is `pass-cli`, with `proton-pass-cli` as an alias; run `pass-cli login` to sign in.

### Packaging Details
- **Source**: the binary comes from `proton.me/download/pass-cli/<ver>/`, the same file and SHA-256 that Proton publishes in [`versions.json`](https://proton.me/download/pass-cli/versions.json) and on the GitHub release. The license is taken from the matching `protonpass/pass-cli` tag.
- **Launcher**: `/usr/bin/pass-cli` is a small shell launcher; the real binary is `/usr/lib/proton-pass-cli/pass-cli`.
  - Upstream keeps the session key in the kernel keyring, which is cleared on reboot and logs you out. When a Secret Service (GNOME Keyring, KWallet, KeePassXC) is running or can be started on the session bus and `PROTON_PASS_LINUX_KEYRING` is unset, the launcher sets it to `dbus` so the session survives reboots.
  - `PROTON_PASS_NO_UPDATE_CHECK=1` is set by default, because pacman handles updates and `pass-cli update` cannot replace a file under `/usr`.
- **Completions** for bash, zsh and fish are generated from the binary at build time.
- **Replaces** the AUR package `proton-pass-cli-bin`, and conflicts with the unrelated AUR `pass-cli`, which also installs `/usr/bin/pass-cli`.
- **Updates**: the upstream bot reads the version from Proton's `versions.json`.

---

## ⚙️ Configuration

The launcher reads `/etc/proton-pass-cli.conf`, then `~/.config/proton-pass-cli.conf`. Variables already set in the environment win over both. Any `PROTON_PASS_*` option from the [upstream configuration page](https://protonpass.github.io/pass-cli/get-started/configuration/) can go in these files.

```bash
# Session key storage: dbus (Secret Service, survives reboots) or kernel (cleared on reboot)
PROTON_PASS_LINUX_KEYRING=dbus

# Key provider: keyring (default), fs (key file in the session directory, for headless machines) or env
PROTON_PASS_KEY_PROVIDER=keyring
```

With `dbus`, pass-cli fails instead of falling back when the Secret Service is locked or missing. Set `PROTON_PASS_LINUX_KEYRING=kernel` to go back to upstream's default.

---

## 🔗 Related Links

- [Upstream Documentation](https://protonpass.github.io/pass-cli)
- [protonpass/pass-cli](https://github.com/protonpass/pass-cli)
- [AUR: proton-pass-cli-bin](https://aur.archlinux.org/packages/proton-pass-cli-bin)
- [archrepo Releases](https://github.com/kud3n013/archrepo/releases/tag/packages)
- [Back to archrepo README](../README.md)
