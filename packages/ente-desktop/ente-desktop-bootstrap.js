// Linux desktop integration for Ente Photos.
//
// Upstream creates its window with titleBarStyle "hidden" and a Window Controls
// Overlay, and the web app draws its own title strip sized by
// env(titlebar-area-height). This file runs before the app's entry point, from
// app.asar, and on Linux:
//
//   1. gives the main window the window manager's frame. Without the overlay
//      env(titlebar-area-height) falls back to 0, so the in-page strip collapses;
//   2. keeps the window background in step with the app's light/dark theme;
//   3. turns off electron-updater, which would otherwise download upstream's
//      own pacman package and install it over this one with pkexec;
//   4. points "Launch at login" at /usr/bin/ente-desktop, so the autostart
//      entry goes through the launcher and its flags.
//
// No upstream file is modified. patch-asar.js writes this file into app.asar and
// fills in the original entry point.
"use strict";

const path = require("path");
const Module = require("module");

const ORIGINAL_MAIN = "__ORIGINAL_MAIN__";
const LAUNCHER = "/usr/bin/ente-desktop";

// Colors upstream uses for the window background (createMainWindow).
function background(nativeTheme) {
  return nativeTheme.shouldUseDarkColors ? "black" : "white";
}

function withNativeFrame(options) {
  const { titleBarStyle, titleBarOverlay, trafficLightPosition, ...rest } = options;
  // The application menu (File / Edit / View / Help) stays reachable with Alt.
  return { ...rest, frame: true, autoHideMenuBar: true };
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
      super(options.frame === false ? options : withNativeFrame(options));
    }

    // Upstream calls this over IPC whenever the page's theme changes, after it
    // has set nativeTheme.themeSource. There is no overlay to recolor, so the
    // window background is updated instead; it shows during resizes.
    setTitleBarOverlay() {
      this.setBackgroundColor(background(nativeTheme));
    }
  }
  // Electron's getAllWindows() and getFocusedWindow() keep only windows whose
  // constructor is named "BrowserWindow".
  Object.defineProperty(FramedBrowserWindow, "name", { value: "BrowserWindow" });

  patchedElectron = Object.create(electron, {
    BrowserWindow: { value: FramedBrowserWindow, enumerable: true },
  });
  return patchedElectron;
}

function patchAutoLaunch(AutoLaunch) {
  class PackagedAutoLaunch extends AutoLaunch {
    constructor(opts = {}) {
      super({ ...opts, path: opts.path ?? LAUNCHER });
    }
  }
  return PackagedAutoLaunch;
}

if (process.platform === "linux") {
  // pacman updates this package. Report the running version as the latest one,
  // so the app logs "already at latest version" and never downloads anything.
  const { app } = require("electron");
  const { AppUpdater } = require("electron-updater");
  AppUpdater.prototype.checkForUpdates = async function () {
    return { isUpdateAvailable: false, updateInfo: { version: app.getVersion() } };
  };

  // ENTE_CSD=1 keeps upstream's frameless window.
  const frame = process.env.ENTE_CSD !== "1";
  const load = Module._load;
  let autoLaunch = null;
  Module._load = function (request) {
    const loaded = load.apply(this, arguments);
    if (frame && (request === "electron" || request === "electron/main")) {
      return patchElectron(loaded);
    }
    if (request === "auto-launch") {
      autoLaunch ??= patchAutoLaunch(loaded);
      return autoLaunch;
    }
    return loaded;
  };
}

require(path.join(__dirname, ORIGINAL_MAIN));
