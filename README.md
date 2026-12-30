![Pixel art of a blue cat driving a red car toward three colorful ghosts](assets/kar-banner.png)

# kar — kud3n's Arch Repository

[![Build & Publish Arch Packages](https://github.com/kud3n013/kar/actions/workflows/build.yml/badge.svg)](https://github.com/kud3n013/kar/actions/workflows/build.yml)
[![Documentation](https://img.shields.io/badge/docs-package%20index-blue)](docs/README.md)
[![GitHub Pages](https://img.shields.io/badge/site-GitHub%20Pages-informational)](https://kud3n013.github.io/kar/)
[![GitHub Release](https://img.shields.io/github/v/release/kud3n013/kar?label=packages)](https://github.com/kud3n013/kar/releases/tag/packages)
[![Active Packages](https://img.shields.io/badge/packages-68%20active-success)](docs/README.md)

Automated, self-updating Arch Linux binary package repository. Packages are continuously built inside isolated `archlinux:base-devel` containers and published directly to pacman-compatible GitHub Release endpoints.

---

## 🚀 Quick Setup

Packages and the database are signed with the repository key
`CFB7 9154 3B4B 2D28 21E9  127A C012 A947 6C17 0A37` ([`keys/archrepo.asc`](keys/archrepo.asc)).

1. Import and locally sign the key:
   ```bash
   curl -sSfL -o /tmp/archrepo.asc https://github.com/kud3n013/kar/releases/download/packages/archrepo.asc
   sudo pacman-key --add /tmp/archrepo.asc
   sudo pacman-key --lsign-key CFB791543B4B2D2821E9127AC012A9476C170A37
   ```

2. Add the repository configuration to `/etc/pacman.conf`:
   ```ini
   [archrepo]
   SigLevel = Required
   Server = https://github.com/kud3n013/kar/releases/download/packages
   ```

3. Synchronize: `sudo pacman -Syy`

**Already using archrepo?** Keep the `[archrepo]` section name and update the `Server` URL to the one above. Import the key (step 1), then change `SigLevel = Optional TrustAll` to `SigLevel = Required` in your `[archrepo]` section.

---

## 📦 Packages

Each package entry below provides direct links to its dedicated documentation in [`docs/`](docs/README.md), real-time CI container build status, current packaged version, package type, and standalone installation command:

- **Build Status**: [![build: passing](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) Built & published in release &bull; [![build: failing](https://img.shields.io/badge/build-failing-red)](https://github.com/kud3n013/kar/actions/workflows/build.yml) Build failure / under remediation
- **Package Type**: [![type: modified](https://img.shields.io/badge/type-modified-orange)](#) Enhanced with custom patches, LD_PRELOAD libraries, or desktop integration fixes &bull; [![type: original](https://img.shields.io/badge/type-original-blue)](#) Pure upstream software packaging

### 🚀 Applications & Standalone Packages

- [**`ab-download-manager`**](docs/ab-download-manager.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-1.11.4--2-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-modified-orange)](docs/ab-download-manager.md) `sudo pacman -S ab-download-manager`
  - Open-source download manager with multi-connection acceleration, queues and browser integration, with software rendering by default to avoid a black window on Wayland and NVIDIA, fractional HiDPI scaling, and updates handled by pacman. Upstream: [amir1376/ab-download-manager](https://github.com/amir1376/ab-download-manager)
- [**`agy-swap`**](docs/agy-swap.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-2.27.0--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-modified-orange)](docs/agy-swap.md) `sudo pacman -S agy-swap`
  - Switch Google Antigravity accounts across the CLI and IDE, monitor Gemini, Claude/GPT, and Argon quotas, and auto-rotate sessions. The command is `agy-swap`. Upstream: [aklkbqx/agy-swap](https://github.com/aklkbqx/agy-swap)
- [**`antigravity`**](docs/antigravity.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-2.43.0--2-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-modified-orange)](docs/antigravity.md) `sudo pacman -S antigravity`
  - Google's agentic development platform with the window manager's title bar and live light/dark theme following the desktop. Upstream: [Google Antigravity](https://antigravity.google)
- [**`antigravity-cli`**](docs/antigravity-cli.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-1.4.4--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-modified-orange)](docs/antigravity-cli.md) `sudo pacman -S antigravity-cli`
  - Google Antigravity CLI (`agy`) terminal coding agent, with its self-updater turned off so pacman handles updates. Upstream: [Google Antigravity](https://antigravity.google/product/antigravity-cli)
- [**`bbctl`**](docs/bbctl.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-0.15.0--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-original-blue)](docs/bbctl.md) `sudo pacman -S bbctl`
  - Beeper Bridge Manager: run official Beeper bridges or any 3rd-party Matrix application service on your own machine, connected to your beeper.com account. The command is `bbctl`. Upstream: [beeper/bridge-manager](https://github.com/beeper/bridge-manager)
- [**`beeper`**](docs/beeper.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-4.3.366--2-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-modified-orange)](docs/beeper.md) `sudo pacman -S beeper`
  - Unified multi-network messaging client with XDG desktop portal dark theme sync and Wayland auto-hinting. Upstream: [Automattic / Beeper](https://www.beeper.com/changelog)
- [**`cadcraft`**](docs/cadcraft.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-0.11.0--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-modified-orange)](docs/cadcraft.md) `sudo pacman -S cadcraft`
  - CADCraft, ArtCraft's open-source 2D CAD and drafting app (AutoCAD alternative) with live light/dark switching through the XDG portal. Upstream: [storytold/cadcraft](https://github.com/storytold/cadcraft)
- [**`chatgpt-desktop`**](docs/chatgpt-desktop.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-26.1218.102019--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-modified-orange)](docs/chatgpt-desktop.md) `sudo pacman -S chatgpt-desktop`
  - ChatGPT and Codex for Linux with the window manager’s title bar and the in-app menu intact. Upstream: [OpenAI](https://chatgpt.com/download)
- [**`claude-desktop`**](docs/claude-desktop.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-6.28899.6--2-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-modified-orange)](docs/claude-desktop.md) `sudo pacman -S claude-desktop`
  - Official Claude desktop app (Chat, Cowork and Claude Code) repackaged from Anthropic's Debian build, with a Wayland launcher, Cowork VM shims and the window manager's title bar in place of the app's frameless one. Upstream: [Anthropic](https://claude.ai/download)
- [**`craft-anything`**](docs/craft-anything.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-0.3.0--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-original-blue)](docs/craft-anything.md) `sudo pacman -S craft-anything`
  - Craft Anything, ArtCraft's open-source tool that studies how a website, app or game works, then has a coding agent build your own version and checks it against the original. Upstream: [storytold/craft-anything](https://github.com/storytold/craft-anything)
- [**`cursor`**](docs/cursor.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-3.36.4--3-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-modified-orange)](docs/cursor.md) `sudo pacman -S cursor`
  - AI-first code editor from the official Linux .deb, with the window manager's title bar, the `grok-build` command, GTK3 crash prevention and a Wayland flags loader. Upstream: [Cursor · Download](https://cursor.com/download)
- [**`cursor-cli`**](docs/cursor-cli.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-2026.12.02--4-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-modified-orange)](docs/cursor-cli.md) `sudo pacman -S cursor-cli`
  - Cursor CLI (`agent` and `cursor-agent`) from the download page's Terminal install, with auto-update turned off so pacman handles updates. Upstream: [Cursor · Download](https://cursor.com/download)
- [**`deckcraft`**](docs/deckcraft.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-0.10.0--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-original-blue)](docs/deckcraft.md) `sudo pacman -S deckcraft`
  - DeckCraft, ArtCraft's open-source presentation editor (PowerPoint alternative). Upstream: [storytold/deckcraft](https://github.com/storytold/deckcraft)
- [**`designcraft`**](docs/designcraft.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-0.12.0--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-original-blue)](docs/designcraft.md) `sudo pacman -S designcraft`
  - DesignCraft, ArtCraft's open-source page layout and publishing app (InDesign alternative). Upstream: [storytold/designcraft](https://github.com/storytold/designcraft)
- [**`effectcraft`**](docs/effectcraft.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-0.15.0--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-modified-orange)](docs/effectcraft.md) `sudo pacman -S effectcraft`
  - EffectCraft, ArtCraft's open-source motion graphics and visual effects compositor (After Effects alternative) with live light/dark switching through the XDG portal. Upstream: [storytold/effectcraft](https://github.com/storytold/effectcraft)
- [**`ente-desktop`**](docs/ente-desktop.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-2.0.0--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-modified-orange)](docs/ente-desktop.md) `sudo pacman -S ente-desktop`
  - Ente Photos, the end-to-end encrypted photo backup app, with the window manager's title bar in place of the app's frameless one and its self-updater turned off so pacman handles updates. Upstream: [ente/ente](https://github.com/ente/ente/tree/main/desktop)
- [**`figcraft`**](docs/figcraft.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-0.10.0--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-original-blue)](docs/figcraft.md) `sudo pacman -S figcraft`
  - FigCraft, ArtCraft's open-source interface design and prototyping tool (Figma alternative). Upstream: [storytold/figcraft](https://github.com/storytold/figcraft)
- [**`filmcraft`**](docs/filmcraft.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-0.11.0--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-modified-orange)](docs/filmcraft.md) `sudo pacman -S filmcraft`
  - FilmCraft, ArtCraft's open-source video editor with color and sound (Premiere Pro alternative) with live light/dark switching through the XDG portal. Upstream: [storytold/filmcraft](https://github.com/storytold/filmcraft)
- [**`folio`**](docs/folio.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-0.8.1--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-original-blue)](docs/folio.md) `sudo pacman -S folio`
  - Omarchy's file manager, shown as Files: columns, list and grid, previews, and an xdg-desktop-portal file chooser. Upstream: [omacom/folio](https://github.com/omacom/folio)
- [**`freedownloadmanager`**](docs/freedownloadmanager.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-6.36.0.7128--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-modified-orange)](docs/freedownloadmanager.md) `sudo pacman -S freedownloadmanager`
  - Modern download accelerator and BitTorrent client with system dark mode detection via portal. Upstream: [Free Download Manager](https://www.freedownloadmanager.org/)
- [**`galaxybudsclient`**](docs/galaxybudsclient.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-5.2.1--3-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-modified-orange)](docs/galaxybudsclient.md) `sudo pacman -S galaxybudsclient`
  - Unofficial Samsung Galaxy Buds manager with dynamic Wayland HiDPI auto-scaling detection and persistent tray menu hook. Upstream: [timschneeb/GalaxyBudsClient](https://github.com/timschneeb/GalaxyBudsClient)
- [**`gdlauncher-carbon`**](docs/gdlauncher-carbon.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-2.0.40--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-original-blue)](docs/gdlauncher-carbon.md) `sudo pacman -S gdlauncher-carbon`
  - Powerful Minecraft custom launcher with modern UI, Wayland support, and clean uninstallation scriptlet. Upstream: [GDLauncher](https://gdlauncher.com)
- [**`ghidra`**](docs/ghidra.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-12.2--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-modified-orange)](docs/ghidra.md) `sudo pacman -S archrepo/ghidra`
  - NSA's software reverse engineering framework (disassembler, decompiler, debugger) from the official release, with a JDK 25+ dependency, HiDPI scaling from the desktop and blank-window fixes for tiling window managers. Upstream: [NationalSecurityAgency/ghidra](https://github.com/NationalSecurityAgency/ghidra)
- [**`gridcraft`**](docs/gridcraft.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-0.11.1--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-original-blue)](docs/gridcraft.md) `sudo pacman -S gridcraft`
  - GridCraft, ArtCraft's open-source spreadsheet app (Excel alternative). Upstream: [storytold/gridcraft](https://github.com/storytold/gridcraft)
- [**`horizon-rust`**](docs/horizon-rust.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-0.2.163--2-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-original-blue)](docs/horizon-rust.md) `sudo pacman -S horizon-rust`
  - Launcher for Horizon, Minecraft: Java Edition rewritten from scratch in Rust; installs and updates the game from your own copy of Minecraft. Upstream: [horizon-rust/horizon](https://github.com/horizon-rust/horizon)
- [**`howdy-next`**](docs/howdy-next.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-3.5.1--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-modified-orange)](docs/howdy-next.md) `sudo pacman -S howdy-next`
  - C++ rewrite of Howdy facial-recognition authentication for Linux PAM, patched to eliminate OpenCV 5 DNN warning spam. Upstream: [nathawatc/howdy-next](https://github.com/nathawatc/howdy-next)
- [**`hyprscreenshot`**](docs/hyprscreenshot.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-0.1.0--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-original-blue)](docs/hyprscreenshot.md) `sudo pacman -S hyprscreenshot`
  - Hyprland's hyprtoolkit screenshot tool for Wayland: select, annotate, decorate, copy or save, with OCR preview. Upstream: [hyprwm/hyprscreenshot](https://github.com/hyprwm/hyprscreenshot)
- [**`jellyfin-desktop`**](docs/jellyfin-desktop.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-2.1.0pre2--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-original-blue)](docs/jellyfin-desktop.md) `sudo pacman -S jellyfin-desktop`
  - Jellyfin media client with an embedded mpv player for direct play and hardware decoding. Tracks the Qt 6 (2.x) pre-releases. Upstream: [jellyfin/jellyfin-desktop](https://github.com/jellyfin/jellyfin-desktop)
- [**`kast`**](docs/kast.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-0.6.2--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-original-blue)](docs/kast.md) `sudo pacman -S kast`
  - Arch/CachyOS setup TUI with an App Vault backup engine and Proton Drive backups. Upstream: [kud3n013/kast](https://github.com/kud3n013/kast)
- [**`lightcraft`**](docs/lightcraft.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-0.12.0--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-modified-orange)](docs/lightcraft.md) `sudo pacman -S lightcraft`
  - LightCraft, ArtCraft's open-source photo library and raw developer (Lightroom alternative) with live light/dark switching through the XDG portal. Upstream: [storytold/lightcraft](https://github.com/storytold/lightcraft)
- [**`linux-enable-ir-emitter`**](docs/linux-enable-ir-emitter.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-7.0.0beta2--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-original-blue)](docs/linux-enable-ir-emitter.md) `sudo pacman -S linux-enable-ir-emitter`
  - Turns on the infrared emitter of IR cameras that Linux leaves dark, for Howdy face login. Tracks the v7 beta (Rust rewrite with a TUI configurator). Upstream: [EmixamPP/linux-enable-ir-emitter](https://github.com/EmixamPP/linux-enable-ir-emitter)
- [**`lumo-desktop`**](docs/lumo-desktop.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-0.5.9--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-original-blue)](docs/lumo-desktop.md) `sudo pacman -S lumo-desktop`
  - Official Lumo desktop app, Proton's private AI assistant, repackaged from Proton's Debian build. Upstream: [Lumo](https://proton.me/lumo)
- [**`millennium`**](docs/millennium.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-3.5.0--2-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-original-blue)](docs/millennium.md) `sudo pacman -S millennium`
  - Steam Client modding framework for custom skins, themes, and community plugins. Upstream: [SteamClientHomebrew/Millennium](https://github.com/SteamClientHomebrew/Millennium)
- [**`obsidian`**](docs/obsidian.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-1.15.1--2-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-modified-orange)](docs/obsidian.md) `sudo pacman -S obsidian`
  - Powerful Markdown knowledge base with XDG portal dark/light theme switching. Upstream: [Obsidian](https://obsidian.md)
- [**`odysseus`**](docs/odysseus.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-r2594.9d0d372--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-modified-orange)](docs/odysseus.md) `sudo pacman -S odysseus`
  - Self-hosted AI workspace (chat, agents, research, RAG) as a hardened systemd service with an isolated venv. Upstream: [odysseus-dev/odysseus](https://odysseusai.dev/)
- [**`openheadphones`**](docs/openheadphones.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-0.3.1--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-modified-orange)](docs/openheadphones.md) `sudo pacman -S openheadphones`
  - Unofficial open-source tray app for JBL earbuds and headphones (battery, noise cancelling, equalizer, touch gestures, settings), with its UI font found on Arch. Upstream: [edsuuu/OpenHeadphones](https://github.com/edsuuu/OpenHeadphones)
- [**`pdfcraft`**](docs/pdfcraft.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-0.12.0--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-modified-orange)](docs/pdfcraft.md) `sudo pacman -S pdfcraft`
  - PdfCraft, ArtCraft's open-source PDF reader and editor (Acrobat alternative) with live light/dark switching through the XDG portal. Upstream: [storytold/pdfcraft](https://github.com/storytold/pdfcraft)
- [**`photocraft`**](docs/photocraft.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-0.13.0--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-modified-orange)](docs/photocraft.md) `sudo pacman -S photocraft`
  - PhotoCraft, ArtCraft's open-source layered image and photo editor (Photoshop alternative) with the window manager's title bar and live light/dark switching through the XDG portal. Upstream: [storytold/photocraft](https://github.com/storytold/photocraft)
- [**`proton-drive-cli`**](docs/proton-drive-cli.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-0.9.0--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-original-blue)](docs/proton-drive-cli.md) `sudo pacman -S proton-drive-cli`
  - Official Proton Drive command-line client for browsing, uploading, downloading and sharing files. Upstream: [Proton Drive CLI](https://proton.me/download/drive/cli/index.html)
- [**`proton-mail`**](docs/proton-mail.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-1.15.1--2-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-modified-orange)](docs/proton-mail.md) `sudo pacman -S proton-mail`
  - Official Proton Mail and Proton Calendar desktop app, repackaged from Proton's Debian build with a system tray icon and close-to-tray. Upstream: [Proton Mail](https://proton.me/mail)
- [**`proton-pass`**](docs/proton-pass.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-1.42.0--2-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-original-blue)](docs/proton-pass.md) `sudo pacman -S proton-pass`
  - Official Proton Pass password manager, repackaged from Proton's Debian build and updated as soon as Proton publishes a release. Upstream: [Proton Pass](https://proton.me/pass)
- [**`proton-pass-cli`**](docs/proton-pass-cli.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-2.8.1--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-modified-orange)](docs/proton-pass-cli.md) `sudo pacman -S proton-pass-cli`
  - Official Proton Pass command-line client (`pass-cli`), with the session kept in the Secret Service when one is available so it survives reboots, and update checks left to pacman. Upstream: [Proton Pass CLI](https://protonpass.github.io/pass-cli)
- [**`reclaim`**](docs/reclaim.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-0.2.8--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-original-blue)](docs/reclaim.md) `sudo pacman -S reclaim`
  - Read-only file recovery for drives and disk images, built from the upstream Rust release. Upstream: [sudo-py-dev/reclaim](https://github.com/sudo-py-dev/reclaim)
- [**`rust-anything`**](docs/rust-anything.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-5.1.0--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-original-blue)](docs/rust-anything.md) `sudo pacman -S rust-anything`
  - Rust Anything ports an app to Rust one piece at a time, recording the original's behavior and switching callers over only when the port matches every recorded case. Upstream: [erkamyaman/rust-anything](https://github.com/erkamyaman/rust-anything)
- [**`searxng`**](docs/searxng.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-r9799.12f8b65--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-modified-orange)](docs/searxng.md) `sudo pacman -S searxng`
  - Privacy metasearch engine with systemd service unit, isolated venv, and auto-generated secret keys. Upstream: [searxng/searxng](https://searxng.github.io/searxng/)
- [**`serein`**](docs/serein.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-1.0.0pre.nightly.20261121.100--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-original-blue)](docs/serein.md) `sudo pacman -S serein`
  - Unofficial native Discord client written in Rust, repackaged from upstream's nightly Arch build. Upstream: [ViceVerse-cz/Serein](https://github.com/ViceVerse-cz/Serein)
- [**`sine`**](docs/sine.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-2.3.3--2-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-original-blue)](docs/sine.md) `sudo pacman -S sine`
  - Mod and theme manager for Firefox-based browsers (Zen Browser, Floorp, LibreWolf, Firefox). Upstream: [CosmoCreeper/Sine](https://github.com/CosmoCreeper/Sine)
- [**`sine-fork`**](docs/sine-fork.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-2.3.4.1.r1331.g79e4674--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-modified-orange)](docs/sine-fork.md) `sudo pacman -S sine-fork`
  - Sine built from kud3n's fork: the installer is built from source and installs the fork's engine instead of downloading upstream's; replaces `sine`. Upstream: [kud3n013/Sine](https://github.com/kud3n013/Sine) (fork of [CosmoCreeper/Sine](https://github.com/CosmoCreeper/Sine))
- [**`soundcraft`**](docs/soundcraft.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-0.12.1--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-original-blue)](docs/soundcraft.md) `sudo pacman -S soundcraft`
  - SoundCraft, ArtCraft's open-source digital audio workstation (Pro Tools alternative). Upstream: [storytold/soundcraft](https://github.com/storytold/soundcraft)
- [**`triggers-client`**](docs/triggers-client.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-4.7.0--2-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-modified-orange)](docs/triggers-client.md) `sudo pacman -S triggers-client`
  - Official launcher for the Triggers Minecraft server, repackaged from upstream's Debian build with pacman-managed updates. Upstream: [Triggers](https://saominecraft.com/us)
- [**`vectorcraft`**](docs/vectorcraft.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-0.15.0--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-original-blue)](docs/vectorcraft.md) `sudo pacman -S vectorcraft`
  - VectorCraft, ArtCraft's open-source vector illustration editor (Illustrator alternative). Upstream: [storytold/vectorcraft](https://github.com/storytold/vectorcraft)
- [**`whisperx`**](docs/whisperx.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-3.8.6--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-original-blue)](docs/whisperx.md) `sudo pacman -S whisperx`
  - WhisperX speech recognition CLI with word-level timestamps and speaker diarization, in a self-contained Python 3.13 with CPU PyTorch. Upstream: [m-bain/whisperX](https://github.com/m-bain/whisperX)
- [**`wordcraft`**](docs/wordcraft.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-0.10.0--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-original-blue)](docs/wordcraft.md) `sudo pacman -S wordcraft`
  - WordCraft, ArtCraft's open-source word processor (Word alternative). Upstream: [storytold/wordcraft](https://github.com/storytold/wordcraft)
- [**`zalo-for-linux`**](docs/zalo-for-linux.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-26.11.20--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-original-blue)](docs/zalo-for-linux.md) `sudo pacman -S zalo-for-linux`
  - Zalo messaging client with ZaDark, repackaged from upstream's AppImage with a launcher and flags file. Upstream: [VN-Linux-Family/zalo-for-linux](https://github.com/VN-Linux-Family/zalo-for-linux)
- [**`zed`**](docs/zed.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-1.21.0--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-original-blue)](docs/zed.md) `sudo pacman -S archrepo/zed`
  - High-performance, multiplayer code editor from the creators of Atom and Tree-sitter, repackaged from upstream's official Linux release. Upstream: [Zed](https://zed.dev)
- [**`z-library`**](docs/z-library.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-3.3.2--2-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-modified-orange)](docs/z-library.md) `sudo pacman -S z-library`
  - Z-Library desktop app with the window manager's title bar and pacman-managed updates; bundled Tor and Xray for Linux only. Upstream: [Z-Library](https://z-lib.fm)
- [**`zotero`**](docs/zotero.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-10.0.8--2-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-modified-orange)](docs/zotero.md) `sudo pacman -S zotero`
  - Reference manager with native title bar decorations and Hyprland/KDE auto-theming. Upstream: [Zotero](https://www.zotero.org)

---

### 🧩 Plugins & Add-ons

- [**`freedownloadmanager-elephant`**](docs/freedownloadmanager-elephant.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-1.3.8--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-original-blue)](docs/freedownloadmanager-elephant.md) `sudo pacman -S freedownloadmanager-elephant`
  - Free Download Manager add-on for downloading online videos powered by `yt-dlp`. Upstream: [meowcateatrat/elephant](https://github.com/meowcateatrat/elephant)
- [**`kwin-effects-better-blur-dx`**](docs/kwin-effects-better-blur-dx.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-2.6.0--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-original-blue)](docs/kwin-effects-better-blur-dx.md) `sudo pacman -S kwin-effects-better-blur-dx`
  - KWin Blur fork for Plasma 6 with force blur, refraction and rounded corners, rebuilt automatically for every new Arch `kwin`. Upstream: [xarblu/kwin-effects-better-blur-dx](https://github.com/xarblu/kwin-effects-better-blur-dx)
- [**`kwin-scripts-krohnkite`**](docs/kwin-scripts-krohnkite.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-0.9.10.0--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-original-blue)](docs/kwin-scripts-krohnkite.md) `sudo pacman -S kwin-scripts-krohnkite`
  - Dynamic tiling extension for KWin (KDE Plasma 6) ported from Krohnkite. Upstream: [anametologin/krohnkite](https://codeberg.org/anametologin/krohnkite)
- [**`kwin-scripts-krohnkite-fork`**](docs/kwin-scripts-krohnkite-fork.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-0.9.10.0.r45.gfef8405--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-modified-orange)](docs/kwin-scripts-krohnkite-fork.md) `sudo pacman -S kwin-scripts-krohnkite-fork`
  - Krohnkite built from kud3n's fork with extra pointer options; replaces `kwin-scripts-krohnkite`. Upstream: [kud3n/Krohnkite](https://codeberg.org/kud3n/Krohnkite) (fork of [anametologin/Krohnkite](https://codeberg.org/anametologin/Krohnkite))
- [**`zotero-better-bibtex`**](docs/zotero-better-bibtex.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-9.0.64--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-original-blue)](docs/zotero-better-bibtex.md) `sudo pacman -S zotero-better-bibtex`
  - Better BibTeX LaTeX bibliography and citation key management extension for Zotero. Upstream: [retorquere/zotero-better-bibtex](https://github.com/retorquere/zotero-better-bibtex)
- [**`zotero-better-notes`**](docs/zotero-better-notes.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-3.3.3--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-original-blue)](docs/zotero-better-notes.md) `sudo pacman -S zotero-better-notes`
  - Advanced note-taking and knowledge management extension for Zotero with markdown export. Upstream: [windingwind/zotero-better-notes](https://github.com/windingwind/zotero-better-notes)
- [**`zotero-mcp`**](docs/zotero-mcp.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-0.13.1--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-original-blue)](docs/zotero-mcp.md) `sudo pacman -S zotero-mcp`
  - Model Context Protocol (MCP) server & standalone CLI connecting AI assistants and LLMs to Zotero libraries. Upstream: [54yyyu/zotero-mcp](https://github.com/54yyyu/zotero-mcp)
- [**`zotero-ocr`**](docs/zotero-ocr.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-0.9.6--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-original-blue)](docs/zotero-ocr.md) `sudo pacman -S zotero-ocr`
  - PDF Optical Character Recognition plugin for Zotero configured with poppler and tesseract. Upstream: [UB-Mannheim/zotero-ocr](https://github.com/UB-Mannheim/zotero-ocr)
- [**`zotero-open-pdf`**](docs/zotero-open-pdf.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-1.0.14--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-original-blue)](docs/zotero-open-pdf.md) `sudo pacman -S zotero-open-pdf`
  - Open PDF, EPUB and snapshot attachments in Zotero's internal viewer, the system viewer or custom external viewers. Upstream: [retorquere/zotero-open-pdf](https://github.com/retorquere/zotero-open-pdf)
- [**`zotero-pdf-translate`**](docs/zotero-pdf-translate.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-2.4.7--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-original-blue)](docs/zotero-pdf-translate.md) `sudo pacman -S zotero-pdf-translate`
  - In-app translation plugin for Zotero supporting PDFs, EPubs, metadata, and annotations via 20+ translation backends. Upstream: [windingwind/zotero-pdf-translate](https://github.com/windingwind/zotero-pdf-translate)
- [**`zotmoov`**](docs/zotmoov.md) [![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/kar/actions/workflows/build.yml) [![version](https://img.shields.io/badge/version-1.2.32--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages) [![type](https://img.shields.io/badge/type-original-blue)](docs/zotmoov.md) `sudo pacman -S zotmoov`
  - Automatic attachment mover and folder organizer for Zotero based on collection or item rules. Upstream: [wileyyugioh/zotmoov](https://github.com/wileyyugioh/zotmoov)

---

<details>
<summary><b>🗄️ Archived Packages (6)</b></summary>

The following packages have been retired from active distribution and their binary packages pruned from the database:

- [**`antigravity-swap`**](docs/antigravity-swap.md) [![status](https://img.shields.io/badge/status-archived-lightgrey)](archive/README.md) [![version](https://img.shields.io/badge/version-0.3.2--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages) &bull; Location: [`archive/antigravity-swap/`](archive/antigravity-swap/) &bull; Upstream: [hrmasss/antigravity-swap](https://github.com/hrmasss/antigravity-swap) (Wrong upstream; use `agy-swap`)
- [**`hyprmod`**](docs/hyprmod.md) [![status](https://img.shields.io/badge/status-archived-lightgrey)](archive/README.md) [![version](https://img.shields.io/badge/version-0.4.0--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages) &bull; Location: [`archive/hyprmod/`](archive/hyprmod/) &bull; Upstream: [BlueManCZ/hyprmod](https://github.com/BlueManCZ/hyprmod) (Retired per maintainer request)
- [**`katlendar`**](docs/katlendar.md) [![status](https://img.shields.io/badge/status-archived-lightgrey)](archive/README.md) [![version](https://img.shields.io/badge/version-0.1.0beta.13--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages) &bull; Location: [`archive/katlendar/`](archive/katlendar/) &bull; Upstream: [kud3n013/katlendar](https://github.com/kud3n013/katlendar) (Archived per maintainer request)
- [**`stirling-pdf-desktop`**](docs/stirling-pdf-desktop.md) [![status](https://img.shields.io/badge/status-archived-lightgrey)](archive/README.md) [![version](https://img.shields.io/badge/version-3.0.1--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages) &bull; Location: [`archive/stirling-pdf-desktop/`](archive/stirling-pdf-desktop/) &bull; Upstream: [Stirling-Tools/Stirling-PDF](https://github.com/Stirling-Tools/Stirling-PDF) (Archived per maintainer request)
- [**`zed`**](docs/zed.md) [![status](https://img.shields.io/badge/status-archived-lightgrey)](archive/README.md) [![version](https://img.shields.io/badge/version-1.21.0--1-blue)](https://github.com/kud3n013/kar/releases/tag/packages) &bull; Location: [`archive/zed/`](archive/zed/) &bull; Upstream: [Zed](https://zed.dev) (Archived per maintainer request)
- [**`zen-browser`**](docs/zen-browser.md) [![status](https://img.shields.io/badge/status-archived-lightgrey)](archive/README.md) [![version](https://img.shields.io/badge/version-1.22.2b--4-blue)](https://github.com/kud3n013/kar/releases/tag/packages) &bull; Location: [`archive/zen-browser/`](archive/zen-browser/) &bull; Upstream: [zen-browser/desktop](https://github.com/zen-browser/desktop) (Archived per maintainer request)

See [`archive/README.md`](archive/README.md) for instructions on restoring archived packages.

</details>

---

## 📁 Repository Structure

```text
kar/
├── docs/              # Comprehensive package documentation & customization guides
├── packages/          # Active package build recipes (PKGBUILD, scripts, flags)
├── archive/           # Retired package recipes (excluded from builds & database)
├── keys/              # Public repository signing key (archrepo.asc)
├── tools/             # Maintainer developer utilities (clean.sh, scaffold.sh)
├── templates/         # Package creation prompt template for AI assistants
└── .github/           # CI/CD workflows and automated release scripts
```

---

## 📖 Documentation & Flags System

All packages are documented with installation guides, architectural details, and configuration references in the [`docs/`](docs/README.md) directory.

### Intelligent Flags System
Many GUI and Electron packages in `kar` ship with an intelligent flags loader:
- **System Defaults**: `/etc/<package>-flags.conf`
- **User Overrides**: `~/.config/<package>-flags.conf`

Users can easily customize Wayland options, HiDPI scaling factors, and environment variables without needing root permissions or editing desktop files:
```bash
# Example ~/.config/obsidian-flags.conf
--ozone-platform-hint=auto
--enable-wayland-ime
--force-device-scale-factor=1.5
```

---

## 🛠️ Maintainer Guide

### Adding a Package
1. **Scaffold:**
   ```bash
   ./tools/scaffold.sh my-package owner/repo
   ```
2. **Configure:** Edit `packages/my-package/PKGBUILD` and optional `upstream.json`.
   `upstream.json` may also set `"rebuild_on": "kwin"` to rebuild the package whenever Arch's `kwin` version changes (for KWin plugins; the PKGBUILD then needs a literal `_kwinver=` line). The upstream bot dispatches those rebuilds.
3. **Document:** Add `docs/my-package.md` and link it in `README.md` and `docs/README.md`.
4. **Commit & Push:**
   ```bash
   git add packages/my-package/ docs/my-package.md README.md docs/README.md
   git commit -m "feat(my-package): add package recipe and documentation"
   git push origin main
   ```
   The CI pipeline automatically detects the package, builds it in an Arch container, updates `archrepo.db`, and publishes to GitHub Releases.

### Helper Tools
- **Purge local build artifacts:** `./tools/clean.sh` (supports `--dry-run`, `--pkg <name>`, `--force`)
- **Manual CI build:** `gh workflow run build.yml -f package="<name> [<name>...]" [-f force_rebuild=true]`
- **Manual upstream check:** `gh workflow run upstream-watch.yml -f sweeps=1 [-f dry_run=true]`

---

## ⚙️ Architecture

- **Dual-Tier Storage:** GitHub Releases (`packages` tag) stores `.pkg.tar.zst` binaries and databases (`archrepo.db`, `archrepo.files`), bypassing repository size limits. GitHub Pages hosts the web index.
- **Smart Build Caching:** If a target `${pkgver}-${pkgrel}` binary is already published in Releases, compilation is skipped.
- **Signed Packages:** Build jobs run with a read-only token and no secrets; the publish job signs every package and the database with the repository key (`ARCHREPO_SIGNING_KEY` secret).
- **Upstream Bot:** The `upstream-watch` workflow checks every package's upstream (GitHub/Codeberg releases, redirects, feeds, branch snapshots) every 5 minutes and dispatches one `build.yml` run for just the packages with a new version. That run bumps versions and checksums (`updpkgsums`) and builds the update. Each update goes through a pull request on `bump/<pkg>`; a failed build leaves that pull request open and is retried every 6 hours until a build succeeds. GitHub delays or drops frequent cron runs, so one watcher run sweeps every 5 minutes for about 5.5 hours and then starts the next; the `*/5` cron only restarts the chain if it breaks.
- **KWin Rebuilds:** Packages marked `"rebuild_on": "kwin"` in `upstream.json` (KWin effects link against its private API) are rebuilt when Arch ships a new `kwin`. The upstream bot compares Arch's `kwin` with the recorded `_kwinver` on every sweep, and the rebuild goes through the same `bump/<pkg>` pull request.
- **Release Pruning:** Release packages the database no longer references (superseded versions, archived packages) are pruned automatically.

---

## 📜 License

Packaging configurations, launchers, and automation scripts are released under the [MIT License](LICENSE). Packaged software is subject to its respective upstream licenses.
