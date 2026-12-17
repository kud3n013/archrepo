# Beeper Bridge Manager (`bbctl`)

[![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/archrepo/actions/workflows/build.yml)
[![version](https://img.shields.io/badge/version-0.15.0--1-blue)](https://github.com/kud3n013/archrepo/releases/tag/packages)
[![type](https://img.shields.io/badge/type-original-blue)](#overview)
[![upstream](https://img.shields.io/badge/upstream-github-informational)](https://github.com/beeper/bridge-manager)

Run official Beeper bridges or any 3rd-party Matrix application service on your own machine, connected to your beeper.com account, without hosting a homeserver.

---

## 📥 Installation

```bash
sudo pacman -S bbctl
```

The command is `bbctl`. Start with `bbctl login`, then `bbctl run sh-<name>`.

---

## 🔍 Package Information

| Attribute | Value |
|---|---|
| **Package Name** | `bbctl` |
| **Command** | `bbctl` |
| **Current Version** | `0.15.0-1` |
| **Package Type** | **Original** |
| **Build Status** | `passing` |
| **Upstream Project** | [beeper/bridge-manager](https://github.com/beeper/bridge-manager) |
| **License** | Apache-2.0 |
| **Category** | CLI Tool |

---

### Overview
Packages the upstream static `bbctl-linux-amd64` binary as `/usr/bin/bbctl`, unchanged. bbctl has no self-updater, so no wrapper is needed.

### Packaging Details
- **Source**: the `bbctl-linux-amd64` asset from the GitHub release, matching the SHA-256 in that release's `sha256sums.txt`. The Apache-2.0 license is taken from the matching tag.
- **Dependencies**: none. The binary is static.
- **Optional**: `python` for the Python bridges (heisenbridge, googlechat; Arch's `python` includes `venv`), `ffmpeg` for bridges that convert media, and `go` + `git` for `bbctl run --local-dev`.
- **Provides** `beeper-bridge-manager`. There is no AUR package to replace.
- **Updates**: the upstream bot follows the latest GitHub release.

### Notes
- bbctl only works with the beeper.com server, not with self-hosted Synapse or other homeservers.
- Bridges are downloaded to `~/.local/share/bbctl`; access tokens are stored in `~/.config/bbctl/config.json`. Treat that file like a password.
- `bbctl run` stays in the foreground. Run it under tmux or a systemd user service to keep a bridge up.

---

## 🔗 Related Links

- [Upstream repository](https://github.com/beeper/bridge-manager)
- [Releases](https://github.com/beeper/bridge-manager/releases)
- [Self-hosting support room](https://matrix.to/#/#self-hosting:beeper.com)
- [archrepo Releases](https://github.com/kud3n013/archrepo/releases/tag/packages)
- [Back to archrepo README](../README.md)
