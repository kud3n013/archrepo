# Antigravity Swap (`antigravity-swap`)

[![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/archrepo/actions/workflows/build.yml)
[![version](https://img.shields.io/badge/version-0.3.2--2-blue)](https://github.com/kud3n013/archrepo/releases/tag/packages)
[![type](https://img.shields.io/badge/type-modified-orange)](#overview)
[![upstream](https://img.shields.io/badge/upstream-github-informational)](https://github.com/hrmasss/antigravity-swap)

Multi-account switcher for the Antigravity CLI (`agy`), with automatic rotation and quota-aware failover.

---

## 📥 Installation

```bash
sudo pacman -S antigravity-swap
```

The CLI it switches is a separate package: `sudo pacman -S antigravity-cli`.

---

## 🔍 Package Information

| Attribute | Value |
|---|---|
| **Package Name** | `antigravity-swap` |
| **Commands** | `agy-swap`, `aswap`, `antigravity-swap` |
| **Current Version** | `0.3.2-2` |
| **Package Type** | **Modified** |
| **Build Status** | `passing` |
| **Upstream Project** | [hrmasss/antigravity-swap](https://github.com/hrmasss/antigravity-swap) |
| **License** | MIT |
| **Category** | CLI Tool |

---

### Overview
Repackages the upstream `aswap-linux-x86_64` PyInstaller binary. `/usr/bin/agy-swap`, `/usr/bin/aswap` and `/usr/bin/antigravity-swap` are the same wrapper. `upgrade`, `update` and `--upgrade` tell you to use pacman instead of re-running upstream's `install.sh`, which would overwrite the binary.

### Packaging Details
- **Source**: the `aswap-linux-x86_64` asset from the GitHub release, verified with the SHA-256 in that release's `SHA256SUMS`. The MIT license is taken from the matching tag.
- **Dependencies**: glibc and zlib, which the PyInstaller bootloader links. `antigravity-cli` is optional; every command that talks to agy needs it on `PATH`.
- **Replaces** an `antigravity-swap-bin` package and provides `agy-swap` and `aswap`.
- **Updates**: the upstream bot follows the latest GitHub release.

### Notes
- If you previously ran upstream's `install.sh`, remove `~/.local/bin/aswap`. It comes before `/usr/bin` on most `PATH`s and would shadow this package.
- Account logins and quota caches live under `${XDG_DATA_HOME:-~/.local/share}/antigravity-swap/`. `aswap export` writes those logins in plaintext.

---

## 🔗 Related Links

- [Upstream repository](https://github.com/hrmasss/antigravity-swap)
- [Releases](https://github.com/hrmasss/antigravity-swap/releases)
- [archrepo Releases](https://github.com/kud3n013/archrepo/releases/tag/packages)
- [Back to archrepo README](../README.md)
