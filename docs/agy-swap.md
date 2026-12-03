# agy-swap (`agy-swap`)

[![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/archrepo/actions/workflows/build.yml)
[![version](https://img.shields.io/badge/version-2.27.0--1-blue)](https://github.com/kud3n013/archrepo/releases/tag/packages)
[![type](https://img.shields.io/badge/type-modified-orange)](#overview)
[![upstream](https://img.shields.io/badge/upstream-github-informational)](https://github.com/aklkbqx/agy-swap)

Switch Google Antigravity accounts across the CLI and IDE, monitor Gemini, Claude/GPT, and Argon quotas, and auto-rotate sessions from the terminal.

---

## 📥 Installation

```bash
sudo pacman -S agy-swap
```

The command is `agy-swap`.

---

## 🔍 Package Information

| Attribute | Value |
|---|---|
| **Package Name** | `agy-swap` |
| **Command** | `agy-swap` |
| **Current Version** | `2.27.0-1` |
| **Package Type** | **Modified** |
| **Build Status** | `passing` |
| **Upstream Project** | [aklkbqx/agy-swap](https://github.com/aklkbqx/agy-swap) |
| **License** | MIT |
| **Category** | CLI Tool |

---

### Overview
Repackages the upstream static `agy-swap_v<version>_linux_amd64` binary. `/usr/bin/agy-swap` is a wrapper. It turns off the daily version check unless `AGY_SWAP_NO_UPDATE_CHECK` is already set, and `agy-swap update` tells you to use pacman instead of replacing the binary.

### Packaging Details
- **Source**: the `agy-swap_v<version>_linux_amd64` asset from the GitHub release, verified with the SHA-256 in that release's `checksums.txt`. The MIT license is taken from the matching tag.
- **Dependencies**: none. The binary is static. `antigravity-cli` and `antigravity` are optional; `agy-swap` drives whichever of them is installed. `org.freedesktop.secrets` is optional and is used when the vault is set to the Secret Service (`AGY_SWAP_VAULT=keychain`).
- **Replaces** an `agy-swap-bin` package.
- **Updates**: the upstream bot follows the latest GitHub release.

### Notes
- If you previously ran upstream's installer, remove `~/.local/bin/agy-swap`. It comes before `/usr/bin` on most `PATH`s and would shadow this package.
- `agy-swap install-agy` downloads Google's `agy` into `~/.local/bin`, which would also shadow `antigravity-cli`. Install that CLI with `sudo pacman -S antigravity-cli` instead.
- Account tokens live in `vault.json` under agy-swap's data directory, mode `0600`. Treat that file like an SSH key.

---

## 🔗 Related Links

- [Upstream repository](https://github.com/aklkbqx/agy-swap)
- [Website](https://agy-swap.aklkbqx.com)
- [Releases](https://github.com/aklkbqx/agy-swap/releases)
- [archrepo Releases](https://github.com/kud3n013/archrepo/releases/tag/packages)
- [Back to archrepo README](../README.md)
