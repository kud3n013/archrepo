// Linux desktop integration for Google Antigravity.
//
// Upstream creates its windows frameless with a Window Controls Overlay and draws
// its own menu bar (Antigravity / File / View / Window) inside the page. This file
// runs before the app's entry point, from app.asar, and on Linux:
//
//   1. gives app windows the window manager's frame (the in-page menu bar stays),
//   2. keeps the window background in step with the system light/dark setting.
//
// No upstream file is modified. patch-asar.js writes this file into app.asar and
// fills in the original entry point.
"use strict";

const fs = require("fs");
const path = require("path");
const Module = require("module");

const ORIGINAL_MAIN = "__ORIGINAL_MAIN__";

// Colors upstream uses for the window background (dist/utils.js createWindow).
const BACKGROUND = { dark: "#131313", light: "#FAFAFA" };

function appModule(name) {
  return require(path.join(__dirname, path.dirname(ORIGINAL_MAIN), name));
}

// The page follows the desktop theme unless the user picked Light or Dark in the
// app's settings (no themeMode at all also means "follow the system"). Upstream's
// main process reads the same setting but treats a missing value as dark.
function followsSystemTheme() {
  let mode = "";
  try {
    const settingsPath = appModule("paths").getSettingsPbPath();
    mode = JSON.parse(fs.readFileSync(settingsPath, "utf8"))?.userSettings?.themeMode ?? "";
  } catch {}
  return !mode.includes("LIGHT") && !mode.includes("DARK");
}

function systemBackground(nativeTheme) {
  return nativeTheme.shouldUseDarkColors ? BACKGROUND.dark : BACKGROUND.light;
}

// Upstream's native frame is Windows-only through titleBarOverlay; on Linux the page
// would otherwise draw a frameless window with Chromium's overlay controls.
function withNativeFrame(options, nativeTheme) {
  const { titleBarStyle, titleBarOverlay, trafficLightPosition, ...rest } = options;
  const framed = { ...rest, frame: true, autoHideMenuBar: true };
  if (followsSystemTheme()) {
    framed.backgroundColor = systemBackground(nativeTheme);
  }
  return framed;
}

let patchedElectron = null;

function patchElectron(electron) {
  if (patchedElectron) {
    return patchedElectron;
  }
  const { BrowserWindow, nativeTheme } = electron;

  // A subclass, not a wrapper, so statics and instanceof keep working.
  class FramedBrowserWindow extends BrowserWindow {
    constructor(options = {}) {
      super(options.frame === false ? options : withNativeFrame(options, nativeTheme));
    }

    // Only meaningful with a Window Controls Overlay.
    setTitleBarOverlay() {}
  }
  // Electron's getAllWindows() and getFocusedWindow() keep only windows whose
  // constructor is named "BrowserWindow". Without this they return nothing, and
  // upstream's tray "Open" and IPC handlers stop finding the window.
  Object.defineProperty(FramedBrowserWindow, "name", { value: "BrowserWindow" });

  // The page follows the desktop theme by itself: Chromium reads the XDG portal's
  // color-scheme and updates prefers-color-scheme live. The window background is
  // only set at creation, so it is kept in step here to avoid a wrong-colored flash
  // behind the page on resize.
  nativeTheme.on("updated", () => {
    if (!followsSystemTheme()) {
      return;
    }
    for (const win of BrowserWindow.getAllWindows()) {
      win.setBackgroundColor(systemBackground(nativeTheme));
    }
  });

  patchedElectron = Object.create(electron, {
    BrowserWindow: { value: FramedBrowserWindow, enumerable: true },
  });
  return patchedElectron;
}

// ANTIGRAVITY_CSD=1 keeps upstream's frameless window.
if (process.platform === "linux" && process.env.ANTIGRAVITY_CSD !== "1") {
  const load = Module._load;
  Module._load = function (request, parent, isMain) {
    const loaded = load.apply(this, arguments);
    return request === "electron" ? patchElectron(loaded) : loaded;
  };
}

require(path.join(__dirname, ORIGINAL_MAIN));
