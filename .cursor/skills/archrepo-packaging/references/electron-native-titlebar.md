# Native (WM) title bar for frameless Electron apps

User wants apps to "follow the system title bar like Zotero". For Electron apps the repo pattern is a bootstrap in app.asar, never editing upstream files.

## Recipe (copy from packages/antigravity or packages/ente-desktop)
1. `prepare()`: `asar extract resources/app.asar app-src` -> `node patch-asar.js app-src <pkg>-bootstrap.js` (writes `archrepo-bootstrap.js`, repoints package.json `main`, fails if already patched or placeholder count != 1) -> `node --check` -> `asar pack`. If `app.asar.unpacked` exists, record the file list + exec bits before and diff after repack (see antigravity); if it doesn't exist, fail the build if it ever appears.
2. Bootstrap hooks `Module._load` and, for requests `electron` AND `electron/main` (compiled TS often imports `electron/main`), returns `Object.create(electron, {BrowserWindow: {value: Framed}})`.
3. `class Framed extends BrowserWindow`: drop `titleBarStyle`, `titleBarOverlay`, `trafficLightPosition`; set `frame: true, autoHideMenuBar: true` (keeps the app menu on Alt). Skip when caller passed `frame:false` explicitly (popups). `Object.defineProperty(Framed, 'name', {value:'BrowserWindow'})` or getAllWindows()/getFocusedWindow() return nothing.
4. Override `setTitleBarOverlay()` — it throws without WCO. Use it as the theme-change hook: `this.setBackgroundColor(nativeTheme.shouldUseDarkColors ? dark : light)`.
5. Gate on `process.platform === 'linux'` and an opt-out env var `<APP>_CSD=1`; document it in the flags file and docs.

## Check the renderer first
Grep the web source for `titlebar-area`/`app-region`. If the in-page title strip is sized with `env(titlebar-area-height, 0px)`, dropping WCO collapses it automatically. If it uses fixed padding, the page needs a CSS injection too.

## Verify
Via `--remote-debugging-port`: `navigator.windowControlsOverlay.visible` must be false and `outerHeight` smaller than the screen by the WM title bar; screenshot both modes (references/headless-gui-verification.md).
