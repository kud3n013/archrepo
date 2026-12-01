# Rust Anything (`rust-anything`)

[![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/archrepo/actions/workflows/build.yml)
[![version](https://img.shields.io/badge/version-5.1.0--1-blue)](https://github.com/kud3n013/archrepo/releases/tag/packages)
[![type](https://img.shields.io/badge/type-original-blue)](#overview)
[![upstream](https://img.shields.io/badge/upstream-github-informational)](https://github.com/erkamyaman/rust-anything)

Rust Anything ports an app to Rust one unit at a time: it records what the original's functions return on generated and given inputs, scaffolds a Rust crate with bindings, has a coding agent write the port, and only switches callers over when every recorded case matches. Supports TypeScript/JavaScript, Python, C, Go, Ruby, Java, Kotlin, PHP, C#, PowerShell and Swift. Also runs as an MCP server for coding agents.

---

## 📥 Installation

```bash
sudo pacman -S rust-anything
```

---

## 🔍 Package Information

| Attribute | Value |
|---|---|
| **Package Name** | `rust-anything` |
| **Commands** | `rust-anything` |
| **Current Version** | `5.1.0-1` |
| **Package Type** | **Original** |
| **Build Status** | `passing` |
| **Upstream Project** | [erkamyaman/rust-anything](https://github.com/erkamyaman/rust-anything) ([rustanything.ai](https://rustanything.ai/)) |
| **License** | MIT OR Apache-2.0 |
| **Category** | Development / CLI Tool |

---

### Overview
Repackages upstream's prebuilt Linux binary unmodified. Run `rust-anything setup` once to register its MCP server and skill with Claude Code, Codex, Cursor, Gemini CLI and OpenCode, then `rust-anything doctor` to see which language runtimes are missing.

### Packaging Details
- **Source**: `rust-anything-v<version>-x86_64-unknown-linux-gnu.tar.gz` from the [GitHub release](https://github.com/erkamyaman/rust-anything/releases), verified with SHA-256 (matches upstream's `SHA256SUMS`).
- **Dependencies**: the binary links only glibc (2.34+) and libgcc; `procps-ng` provides the `ps` it uses to watch recorded processes.
- **Optional dependencies**: everything else is a tool it runs only when the original needs it: `rust` or `rustup` (cargo, rustfmt, clippy; needed to build and gate any port), `rust-wasm` and `wasm-bindgen` for WebAssembly bindings, one runtime per source language (`nodejs`, `python`, `gcc`, `go`, `ruby`, `jdk-openjdk`, `kotlin`, `php`, `dotnet-sdk`, `powershell-bin` from the AUR), `bubblewrap` for `record --sandbox`, `git` for the map and audit log, and `android-tools` for on-device recording.
- **Updates**: the upstream bot follows the latest GitHub release of `erkamyaman/rust-anything`.
- **Replaces** the AUR package `rust-anything-bin`.

### Notes
- Recording runs the original's real code. Upstream advises working on a copy; `--sandbox` uses bubblewrap, and upstream notes its Linux sandbox path is not yet tested.
- Don't also install it with `cargo install` or `npm i -g rust-anything`: pacman owns this copy and its updates.
- Upstream bugs go to [erkamyaman/rust-anything](https://github.com/erkamyaman/rust-anything/issues).

---

## 🔗 Related Links

- [Upstream repository](https://github.com/erkamyaman/rust-anything)
- [Documentation](https://rustanything.ai/)
- AUR: [`rust-anything-bin`](https://aur.archlinux.org/packages/rust-anything-bin), [`rust-anything`](https://aur.archlinux.org/packages/rust-anything) (built from source)
- [archrepo Releases](https://github.com/kud3n013/archrepo/releases/tag/packages)
- [Back to archrepo README](../README.md)
