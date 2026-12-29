// Owl exposes Electron's CommonJS API. Only the main and detached windows
// request a caption overlay. Leave quick chat, popups and capture windows alone.
"use strict";

if (process.platform === "linux" && process.env.CHATGPT_CSD !== "1") {
  const Module = require("node:module");
  const electron = require("electron");
  class BrowserWindow extends electron.BrowserWindow {
    constructor(options = {}) {
      const { titleBarStyle, titleBarOverlay, ...rest } = options;
      if (titleBarStyle !== "hidden" || !titleBarOverlay || options.transparent) {
        super(options);
        return;
      }
      super({ ...rest, frame: true, autoHideMenuBar: true });
      // ChatGPT refreshes overlay colors and dimensions on theme and zoom changes.
      this.setTitleBarOverlay = () => {};
    }
  }

  const patched = Object.create(electron, {
    BrowserWindow: { value: BrowserWindow, enumerable: true },
  });
  const load = Module._load;
  Module._load = function (request, ...args) {
    return request === "electron" ? patched : load.call(this, request, ...args);
  };
}

require("./.vite/build/early-bootstrap.js");
