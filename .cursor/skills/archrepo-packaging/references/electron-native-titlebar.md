# Native (WM) title bar for frameless Electron apps

Apps should follow the system title bar like Zotero. The repo pattern is a bootstrap loaded before the app entry point. The only upstream file that may change is `main` in `package.json`.

A patch can break in two ways: the `bump/<pkg>` PR fails with a `❌ Build of ... failed` comment, or the build passes and the window stays frameless. Antigravity's main window moved from `BrowserWindow` to `BaseWindow`; a BrowserWindow-only swap then did nothing while the build passed.

Every patch must fail the build when an unpatched frameless `BrowserWindow` or `BaseWindow` appears. Upstream main-window code may still contain `frame:!1` / `frame:false`; the bootstrap has to intercept that construction. Fail if those sites are no longer covered, or if the expected hook/marker count is wrong. Keep each package's current guards. Never weaken one to make a bump pass.

## The three patched packages

| Package | Patch files | What it patches | Opt-out |
|---|---|---|---|
| `cursor` | `patch-titlebar.js`, `cursor-bootstrap.js` | Unpacked `resources/app` (no asar). ESM `registerHooks` on `electron` and `electron/main`. Frames windows with `titleBarStyle: "hidden"` and not `transparent` (those windows also set `frame: false`). Also rewrites `setWindowOpenHandler` for pop-outs. Hides in-page buttons (`.window-controls-container`, `glass-window-controls`). Covers the editor, Agents (`--glass`) and pop-outs. | `CURSOR_CSD=1` |
| `antigravity` | `patch-asar.js`, `antigravity-bootstrap.js` | asar bootstrap. `Module._load` for `electron` only. Subclasses **`BaseWindow`** (main window + web views) and **`BrowserWindow`** (SSH windows and dialogs). Skips `frame === false`. Turns off in-page buttons via `customWindowControls`. Theme background on BrowserWindows. | `ANTIGRAVITY_CSD=1` |
| `claude-desktop` | `patch-titlebar.js`, `titlebar-bootstrap.js`, `theme-sync.js` | asar bootstrap plus theme/tray module. `Module._load` for `electron` only. Subclasses `BrowserWindow`. Frames windows unless `frame: false`, `transparent`, `alwaysOnTop` or `type` is set (Quick Entry, Cowork glow, indicator). Injects CSS into every web contents (the in-page bar is a hosted view). | `CLAUDE_DESKTOP_CSD=1` (`CLAUDE_DESKTOP_THEME_SYNC=0` leaves theme/tray) |

### Real build guards (do not weaken)
- **cursor** `patch-titlebar.js`: missing `main`, already patched, `package.json` `type` is not `module`, missing entry file, markers `titleBarStyle="hidden"` in `out/main.js`, `window-controls-container` in `workbench.desktop.main.js`, `"data-component":"glass-window-controls"` in `workbench.glass.main.js`, placeholder not exactly once. `prepare()` wipes `usr` so a second run is not "already patched".
- **antigravity** `patch-asar.js`: missing `main`, already patched, missing entry, markers in `customWindowControls.js` / `preload.js` / `utils.js`, placeholder not exactly once. PKGBUILD: `app.asar.unpacked` file list before vs after; launcher exec target exists (`antigravity-app`, PR #607).
- **claude-desktop** `patch-titlebar.js`: missing `main`, already patched, `archrepo-theme-sync.js` already present, missing entry, placeholder not exactly once. PKGBUILD: tray icons `TrayIconLinux.png` and `TrayIconLinux-Dark.png`; unpacked file list.

Those marker checks are the current fail-the-build net. When repairing, also fail if main-window code still constructs a frameless `BrowserWindow` or `BaseWindow` the bootstrap does not hook (`new BaseWindow`, `frame:!1`, `frame:false`, `titleBarStyle`). Cursor's current markers would not catch a move to `BaseWindow`.

PR #567: optional upstream files (`LICENSES.chromium.html`) and new unpacked asar members (`icon.ico`) must be handled in the PKGBUILD, or the bump fails.

## Recipe for a new app
1. If the app ships `app.asar`: `asar extract` -> patch script writes `archrepo-bootstrap.js`, repoints `package.json` `main`, fails if already patched or placeholder count != 1 -> `node --check` -> `asar pack`. Diff `app.asar.unpacked` before/after (see antigravity). If the app is unpacked (`resources/app`, as Cursor), patch that tree in `prepare()`.
2. Intercept Electron before the app creates windows. CommonJS: `Module._load` for `electron` (and `electron/main` if the app loads that; ente-desktop does). ES modules (`import ... from "electron"`): `registerHooks`, as Cursor; `Module._load` does not see those imports. Antigravity and claude-desktop currently hook `electron` only.
3. Subclass every window class the app uses: `BrowserWindow`, and `BaseWindow` when the main window is a BaseWindow holding `WebContentsView`s. Drop `titleBarStyle`, `titleBarOverlay`, `trafficLightPosition`; set `frame: true, autoHideMenuBar: true`. Leave true overlays alone (popups / `transparent` / `alwaysOnTop`). Do not skip every `frame: false` window if that is how the main window is created (Cursor). Set `constructor.name` to `BrowserWindow` or `BaseWindow` or `getAllWindows()` / `getFocusedWindow()` return nothing.
4. Override `setTitleBarOverlay()` — it throws without WCO.
5. Gate on `process.platform === 'linux'` and `<APP>_CSD=1`; document it in the flags file and docs.
6. Add build guards that fail when the construction path or the names the bootstrap relies on change.

## Check the renderer first
Grep the web source for `titlebar-area`/`app-region`. If the in-page title strip is sized with `env(titlebar-area-height, 0px)`, dropping WCO collapses it automatically. If it uses fixed padding or draws its own minimize/maximize/close buttons, hide or restyle those in the bootstrap (Cursor, Antigravity, Claude).

## Verify
Follow references/headless-gui-verification.md. Cursor refuses `--remote-debugging-port`; inspect it by appending test code to a scratch copy of `archrepo-bootstrap.js` and calling `webContents.executeJavaScript`. Antigravity accepts `--remote-debugging-port`. Screenshot patched and opt-out runs. On a cloud VM use software rendering; if KWin cannot run, title the PR `[not runtime-tested]` and say why.
