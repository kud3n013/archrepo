# Cursor CLI (`cursor-cli`)

[![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/archrepo/actions/workflows/build.yml)
[![version](https://img.shields.io/badge/version-2026.12.02--3-blue)](https://github.com/kud3n013/archrepo/releases/tag/packages)
[![type](https://img.shields.io/badge/type-modified-orange)](#overview)
[![upstream](https://img.shields.io/badge/upstream-website-informational)](https://cursor.com/download)

Terminal coding agent from the Cursor download page. The commands are `cursor-cli`, `agent`, and `cursor-agent`.

---

## 📥 Installation

```bash
sudo pacman -S cursor-cli
```

The editor package is separate: `sudo pacman -S cursor`. `cursor agent` and `grok-build agent` use this CLI.

---

## 🔍 Package Information

| Attribute | Value |
|---|---|
| **Package Name** | `cursor-cli` |
| **Commands** | `cursor-cli`, `agent`, `cursor-agent` |
| **Current Version** | `2026.12.02-3` |
| **Package Type** | **Modified** |
| **Build Status** | `passing` |
| **Upstream Project** | [Cursor · Download](https://cursor.com/download) |
| **Category** | CLI Tool |

---

### Overview
Repackages the Linux x64 agent archive that `https://cursor.com/install` downloads (`downloads.cursor.com/lab/<date>-<hash>/linux/x64/agent-cli-package.tar.gz`). The files live in `/opt/cursor-cli`. `/usr/bin/cursor-cli`, `/usr/bin/cursor-agent`, and `/usr/bin/agent` are the same wrapper. It passes `--disable-auto-update`, so the CLI does not replace itself under `~/.local`. `/usr/bin` is already on `PATH`; the package does not edit shell startup files.

### Notes
- A previous `curl -fsSL https://cursor.com/install | bash` leaves `~/.local/bin/agent` and `~/.local/bin/cursor-agent` ahead of `/usr/bin` on many `PATH`s. Remove those files so this package is the one that runs.
- `grok-build agent` from the `cursor` package calls `/usr/bin/cursor-agent`.

---

## 🔗 Related Links

- [Upstream download page](https://cursor.com/download)
- [Cursor CLI](https://cursor.com/cli)
- [archrepo Releases](https://github.com/kud3n013/archrepo/releases/tag/packages)
- [Back to archrepo README](../README.md)
