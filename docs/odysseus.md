# Odysseus (`odysseus`)

[![build](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/kud3n013/archrepo/actions/workflows/build.yml)
[![version](https://img.shields.io/badge/version-r2594.9d0d372--1-blue)](https://github.com/kud3n013/archrepo/releases/tag/packages)
[![type](https://img.shields.io/badge/type-modified-orange)](#overview)
[![upstream](https://img.shields.io/badge/upstream-website-informational)](https://odysseusai.dev/)

Self-hosted AI workspace (chat, agents, deep research, RAG, cookbook) packaged as a hardened systemd service with an isolated virtualenv.

---

## 📥 Installation

```bash
sudo pacman -S odysseus
```

---

## 🔍 Package Information

| Attribute | Value |
|---|---|
| **Package Name** | `odysseus` |
| **Current Version** | `r2594.9d0d372-1` |
| **Package Type** | **Modified** |
| **Build Status** | `passing` |
| **Upstream Project** | [odysseus-dev/odysseus](https://github.com/odysseus-dev/odysseus) |
| **Category** | Core Application |

---

### Overview
Odysseus is a self-hosted AI workspace: a FastAPI web app that talks to local (Ollama, LM Studio, llama.cpp) or remote LLM backends and adds agents, tools, deep research, document RAG, memory and a model cookbook. Upstream ships Docker Compose and a per-user script; this package runs it as a system service instead.

### Modifications in `archrepo`
- Tracks the upstream `main` branch (`r<commits>.<sha>` versions), checked by CI through `upstream.json`.
- Installs the app read-only in `/usr/lib/odysseus/app` with its Python dependencies in a private venv at `/usr/lib/odysseus/venv` (test-only requirements dropped).
- Keeps all state in `/var/lib/odysseus` (database, settings, uploads, agent workspace, logs) and model caches in `/var/cache/odysseus`.
- Runs as the unprivileged `odysseus` system user (`sysusers.d`, `tmpfiles.d`).
- Ships `odysseus.service`: first-run setup (data dirs, database schema, admin account) runs as `ExecStartPre` on every start, as in the upstream Docker image; the server binds to `127.0.0.1:7000` behind `ProtectSystem=strict`, `ProtectHome`, `PrivateTmp` and `NoNewPrivileges`.
- Configuration in `/etc/odysseus/odysseus.env` (kept on upgrade), with authentication forced on and the localhost auth bypass off.
- Provides/conflicts with the stale AUR `odysseus-ai` and `odysseus-ai-git` packages.

---

## ⚙️ Configuration & Flags

Configuration file: `/etc/odysseus/odysseus.env` (most settings live in the web UI).

```bash
# Optional: choose the first admin password before the first start
sudoedit /etc/odysseus/odysseus.env   # ODYSSEUS_ADMIN_PASSWORD=...

# Start service
sudo systemctl enable --now odysseus

# Otherwise the first start prints a temporary admin password
journalctl -u odysseus | grep -i 'temporary password'

# Access web interface at http://127.0.0.1:7000 (user: admin)
```

**Web search** with the `searxng` package: add the JSON output format to `/etc/searxng/settings.yml`, restart searxng, and keep `SEARXNG_INSTANCE=http://127.0.0.1:8888` in the env file.

```yaml
search:
  formats: [html, json]
```

**Document RAG and semantic memory** need a ChromaDB server (for example the `chromadb/chroma` container published on port 8100); set `CHROMADB_HOST`/`CHROMADB_PORT` if it lives elsewhere. Without it those features fall back to keyword search.

**Exposing it:** keep the bind on loopback and put a TLS reverse proxy in front; then set `ALLOWED_ORIGINS` and `SECURE_COOKIES=true`. Odysseus has an admin-only shell tool that runs commands as the `odysseus` user.

**Python upgrades:** the venv is tied to the system Python version, so a major Python update needs a package rebuild.

## 🔗 Related Links

- [Upstream Repository](https://github.com/odysseus-dev/odysseus)
- [Upstream Website](https://odysseusai.dev/)
- [archrepo Releases](https://github.com/kud3n013/archrepo/releases/tag/packages)
- [Back to archrepo README](../README.md)
