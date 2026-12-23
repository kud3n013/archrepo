---
name: archrepo-packaging
description: Use when adding, changing, or debugging archrepo packages.
---

# archrepo packaging (kud3n013/archrepo)

## When to Use
Adding, repackaging, or modifying any package under `packages/` in the archrepo repo, especially Electron/GUI apps the user wants integrated with the desktop (WM title bar, system theme, Wayland). Also standalone CLI binaries (Go/Rust release assets) and packages compiled from upstream source (CMake/Cargo; see references/source-builds.md). Also when a package didn't auto-update to a new upstream release ("why isn't X updated?"): follow references/upstream-bot-debugging.md (watcher -> build -> bump PR). Also when an installed archrepo app "won't launch": see "Installed app won't launch" below. `pacman -Qi <pkg>` showing `Packager: Unknown Packager` means it's an archrepo build.

Repo: the current clone of kud3n013/archrepo (repository root). Long-form rules live in `templates/NEW_PACKAGE_PROMPT_TEMPLATE.md`; this skill is the fast path plus pitfalls.

## Procedure
1. `git pull --ff-only` first (main is often behind CI bump commits). Leave unrelated untracked package dirs alone.
2. Research upstream: find the release repo (`gh api repos/<o>/<r>/releases/latest --jq '.tag_name,(.assets[].name)'`), the AUR baseline (check several candidate names at once: `curl -s "https://aur.archlinux.org/rpc/v5/info?arg[]=<name>"` for `<cmd>`, `<cmd>-bin`, `<repo-name>`; the cgit PKGBUILD URL returns HTML for missing packages), runtime needs (grep the source for `exec.Command`/`LookPath`, or in C/C++ quoted command names plus `dlopen`/`execvp`/`popen` -> optdepends) and any self-updater, and the app source for window creation (`BrowserWindow(`, `titleBarStyle`, `frame`, updater). GitHub org renames happen (ente-io -> ente); use the name the API returns.
3. Copy the closest sibling package rather than `tools/scaffold.sh` output: `agy-swap` (static CLI binary; wrapper only because it self-updates), `proton-pass-cli` (CLI binary + completions generated in build()), `proton-pass` (plain .deb repack), `antigravity` / `ente-desktop` (asar bootstrap: native title bar), `claude-desktop` (heavier asar patch), `hyprscreenshot` (CMake source build), `reclaim` (Cargo source build). Reuse their launcher `.sh` and `-flags.conf` text with names swapped.
4. Layout: `PKGBUILD`, `<pkg>.sh` (-> /usr/bin), `<pkg>-flags.conf` (-> /etc, in backup=), `<pkg>.desktop`, `upstream.json`, `.SRCINFO`, plus patch files. Commit `.SRCINFO` (`makepkg --printsrcinfo > .SRCINFO`); the bump pipeline updates it. No `.install` needed for non-AppImage Electron apps.
   CLI layout: `PKGBUILD`, `upstream.json`, and `.SRCINFO`. Install the binary straight to `/usr/bin` unless it self-updates (then binary in `/usr/lib/<pkg>/` + a refusing `/usr/bin` wrapper, as agy-swap). Rename sources `<cmd>-${pkgver}::…` and `LICENSE-${pkgver}::https://raw.githubusercontent.com/<o>/<r>/v${pkgver}/LICENSE`; `options=(!strip !debug !lto)` for prebuilt Go binaries; x86_64 only like the rest of the repo.
5. Build and inspect: `updpkgsums && makepkg -f --noconfirm`, `tar -tf *.pkg.tar.zst`, `makepkg --printsrcinfo > .SRCINFO`, `bash -n` the launcher, `node --check` JS. For binaries, compare the sum with upstream's `sha256sums.txt`/`checksums.txt` and run the extracted `usr/bin/<cmd> --version`. Test the bot config with `bash .github/scripts/check-upstream.sh packages/<pkg>` (takes the directory path, not the name). Then `rm -rf src pkg *.pkg.tar.zst <downloaded source>`.
6. Verify the GUI change for real (references/headless-gui-verification.md) — don't claim a title-bar/theme change from code reading alone.
7. Docs: `docs/<pkg>.md` (copy a sibling's sections), an alphabetical entry in `README.md` (bump the `packages-N active` badge) and a row in `docs/README.md`. Both are hand-maintained. Type badge: `modified` (orange) when patched/integrated or replacing a differently-named AUR package; `original` (blue, `type-original-blue`) for an unpatched upstream build/repack, including when the AUR has a package of the same name (hyprscreenshot, kwin-effects-better-blur-dx); use the same type in all three places. The badge count = tracked package dirs (`git ls-files packages | cut -d/ -f2 | sort -u | wc -l`, then +1 for the new one); untracked WIP dirs don't count.
8. Supervised sessions only (the maintainer's own sessions): always finish with commit + push + merge, without asking (user's standing rule for this repo, applies to CI/script fixes too): `git switch -c <type>/<topic>`, `git add` only the package dir and the three doc files by path (the worktree often has unrelated modified/untracked files), commit (`feat(<pkg>): ...`, `fix(ci): ...`), `git push -u`, `gh pr create --fill --base main`, `gh pr merge <n> --merge --delete-branch`, then `git switch main && git pull --ff-only`. Then confirm CI picked it up: `gh run list --limit 4`, then `timeout 540 gh run watch <id> --exit-status` on the push-triggered Build & Publish run and report its build/publish job results.
   Unattended runs (Grok Build automations, scheduled or event-triggered agents) must never merge or push to `main`. They open or update a `fix/<pkg>-<version>` PR and stop; a reviewer merges.

## Stuck CI
- Packages not updating: read the latest Upstream Watch run log (`gh run view <id> --log | grep 'new upstream\|wait for the next sweep'`). "A build.yml run is queued or in progress" every sweep for days = a ghost build.yml run stuck `queued` with no jobs (can't be cancelled/deleted). upstream-watch.sh ignores runs older than STALE_HOURS (12h).
- The watcher re-fetches origin/main every sweep, so merged script fixes apply within ~5 min without restarting it.
- Failed bump (PR left open, `<pkg>-bump-failed` artifact has only PKGBUILD/.SRCINFO): the real error is in the job log (`gh run view --job <id> --log | grep -n 'ERROR\|cannot stat\|differs'`). Fix on main, test locally by overlaying `git diff main origin/bump/<pkg> -- packages/<pkg>/PKGBUILD` onto a scratch copy, merge, then `gh workflow run build.yml -f package='<pkgs>' -f check_upstream=true` instead of waiting RETRY_HOURS; publish merges the bump PR.
- Guard optional upstream files (`[ -f ] && install`), e.g. license files that vanish between releases. asar repacks must reproduce upstream's unpacked set (`--unpack-dir` + `--unpack <glob>`); new unpacked files break the diff check.
- Feed-based checks (proton-*-json) must filter to Stable releases; Proton lists 0%-rollout Alpha builds first.

## Failed bump PRs (`bump/<pkg>`, "❌ Build of ... failed")
- Read the cause with `gh run view <id> --log-failed | tail`; usually upstream changed the release layout (e.g. dropped a LICENSE file), which CI can't fix because `validate-bump.sh` only lets version/checksum lines change.
- Never commit to `bump/<pkg>`: `build.yml` rebuilds that branch from `main` and force-pushes it, so work there is lost. Fix on `fix/<pkg>-<version>` from `main`. If the bump itself is failing, include the version bump: `.github/scripts/check-upstream.sh packages/<pkg> --apply`, then `updpkgsums`, then `makepkg --printsrcinfo > .SRCINFO`. `--apply` sets `pkgrel` itself. If the version is already on `main`, raise `pkgrel` instead. Bump to the *latest* upstream release (the bot PR goes stale), update the doc's version/license, and open a PR against `main`. After the fix merges, close the stale `bump/<pkg>` PR. Then confirm the push-to-main build run succeeds.

## Installed app won't launch (after a bot bump)
1. Run the launcher from a shell, outside the Hermes cwd: `cd ~; timeout 20 /usr/bin/<pkg> 2>&1 | tail`. A `line N: /opt/<pkg>/<bin>: No such file or directory` error means upstream renamed the binary and the launcher still calls the old name.
2. Confirm with `ls /opt/<pkg>`, `pacman -Qk <pkg>` (0 missing = the package is complete, so the launcher is wrong) and `grep <pkg> /var/log/pacman.log | tail` to see which bump started it.
3. Fix `<pkg>.sh` on main (exec target + header comment) and bump `pkgrel`, then follow Procedure steps 5 and 8.
4. Add a build-time guard in `package()`: `[[ -x "${pkgdir}/opt/${pkgname}/<bin>" ]] || { echo 'launcher exec target missing' >&2; return 1; }`. The bump bot can only change version and checksum lines, so a rename upstream (e.g. antigravity 2.42 `antigravity` -> `antigravity-app`) otherwise ships a launcher that silently does nothing.
   Better: parse the target from the launcher so the two can't drift (antigravity does this: `sed -n 's|^exec \(/opt/[^ ]*\) .*|\1|p' "${srcdir}/${pkgname}.sh"`). Prove it with `makepkg -Rf --skipchecksums` after temporarily reverting the launcher's exec line (package() must abort), then restore it.
   The `cachyos` repo also ships `antigravity` at the same version; archrepo wins only because it's listed first in pacman.conf (`pacman -Sp --print-format '%r %v' antigravity` to check).
5. Workaround the user can use until CI publishes the fix: run `/opt/<pkg>/<new-bin> --ozone-platform-hint=auto` directly.
- Don't `strings` or `--version` an Electron binary to identify it: it dumps hundreds of KB of JS or tries to open a display. Use `file` instead.

## Rules and pitfalls
- Package naming: no `-bin`; `provides/conflicts/replaces` the AUR `-bin` name. If the upstream binary name collides with another tool's command (e.g. a CLI), use `<app>-desktop` for pkgname, launcher and .desktop file. With no AUR precedent, name a CLI after its command (e.g. the binary name rather than the GitHub repo name) and add the repo/project name to `provides`/`conflicts`.
- `upstream.json` `{"check":"github-release","repo":"o/r"}` strips a leading `v` from the tag; custom checks live in `.github/scripts/check-upstream.sh`.
- Prefer the bundled Electron when upstream bundles native helpers (ffmpeg, vips, onnxruntime, .node addons) built against it; derive `depends` from `objdump -p <binary> | grep NEEDED` and `ldd` the helpers.
- electron-builder `.pacman`/`.deb` assets: set `noextract=` and `bsdtar -xf <file> -C data opt usr` so upstream's .PKGINFO/.INSTALL don't land in $srcdir.
- Always disable electron-updater in deb/pacman repacks: with `resources/package-type` = pacman/deb it downloads upstream's package and installs it via pkexec over ours. Patch `require('electron-updater').AppUpdater.prototype.checkForUpdates` to resolve `{isUpdateAvailable:false, updateInfo:{version: app.getVersion()}}` (returning null makes apps log errors daily).
- Electron's Wayland app_id follows the app name (package.json name), not `CHROME_DESKTOP`; set `StartupWMClass` to the class `hyprctl clients -j` reports. Still export `CHROME_DESKTOP=<pkg>.desktop` so `setAsDefaultProtocolClient` registers the packaged entry.
- `auto-launch` writes Exec=process.execPath (bypasses the launcher): inject `path: '/usr/bin/<pkg>'` via the bootstrap's module hook.
- AppStream file: rewrite `<launchable type="desktop-id">` to the new .desktop name; install as `usr/share/metainfo/<component-id>.metainfo.xml`.
- Tray/notifications: Electron uses SNI and DBus notifications natively — don't add libappindicator/libnotify optdepends; add `gnome-shell-extension-appindicator` for GNOME.

## References
- references/electron-native-titlebar.md — asar bootstrap that swaps a frameless/WCO window for the WM title bar ("like Zotero").
- references/headless-gui-verification.md — screenshot the app in a throwaway headless KWin without touching the user's session.
- references/source-builds.md — CMake/Cargo source builds: PKGBUILD shape, deriving depends from NEEDED, soname-bump policy, live-Wayland smoke test.
- references/upstream-bot-debugging.md — trace a missed auto-bump through upstream-watch -> build.yml -> bump PR, incl. stuck ghost build runs.
