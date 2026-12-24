// Native window frames for Cursor on Linux.
//
// Cursor creates its windows frameless (frame: false, titleBarStyle "hidden") and
// draws minimize, maximize and close buttons in the page. It also treats
// "window.titleBarStyle": "native" as "custom", so no setting brings the window
// manager's title bar back. This file runs before the app's entry point and:
//
//   1. gives those windows the window manager's frame,
//   2. hides the window buttons in the page. The rest of the in-page bar (menu,
//      layout buttons, command center) stays.
//
// No upstream file is edited apart from "main" in package.json, which
// patch-titlebar.js points here. It also fills in the original entry point.
import fs from "node:fs";
import Module, { createRequire, registerHooks } from "node:module";

const ORIGINAL_MAIN = "__ORIGINAL_MAIN__";

// .window-controls-container is the editor window's (VS Code's title bar).
// The Agents window comes in two versions, and the signed-in account decides which
// one opens: the built-in one (glass-window-controls) or "Molten", a separate app in
// resources/app/molten (window-controls). patch-titlebar.js checks that all three
// names still exist upstream.
//
// Molten drops the end padding of a header that holds the buttons, so an empty 12px
// box, its usual padding, keeps the last toolbar icon off the window edge.
const HIDE_WINDOW_BUTTONS_CSS = `
.monaco-workbench .part.titlebar .window-controls-container,
[data-component="glass-window-controls"],
[data-component="window-controls"] > * { display: none !important; }
[data-component="window-controls"] { box-sizing: border-box !important; width: 12px !important; }`;

// The editor and the built-in Agents window set titleBarStyle "hidden". Molten's main
// window only sets frame: false. The hidden windows Cursor renders images in are
// frameless too, but they skip the taskbar. Other windows are framed already.
function hidesTitleBar(options) {
  return (options?.titleBarStyle === "hidden" || options?.frame === false)
    && !options.transparent && !options.skipTaskbar;
}

function withNativeFrame(options) {
  const { titleBarStyle, titleBarOverlay, trafficLightPosition, ...rest } = options;
  return { ...rest, frame: true, autoHideMenuBar: true };
}

function patchElectron(electron) {
  // A subclass, not a wrapper, so statics and instanceof keep working. It must be
  // named BrowserWindow: Electron's getAllWindows(), getFocusedWindow() and
  // fromWebContents() keep only windows whose constructor.name is "BrowserWindow".
  class BrowserWindow extends electron.BrowserWindow {
    constructor(options = {}) {
      super(hidesTitleBar(options) ? withNativeFrame(options) : options);
    }

    // Throws on a window without a Window Controls Overlay.
    setTitleBarOverlay() {}
  }

  // Molten's main window is a BaseWindow holding web views.
  class BaseWindow extends electron.BaseWindow {
    constructor(options = {}) {
      super(hidesTitleBar(options) ? withNativeFrame(options) : options);
    }

    setTitleBarOverlay() {}
  }

  electron.app.on("web-contents-created", (_event, contents) => {
    // Editors moved to their own window are opened with window.open(). Electron
    // creates those itself, from the options the open handler returns.
    const setWindowOpenHandler = contents.setWindowOpenHandler;
    contents.setWindowOpenHandler = function (handler) {
      return setWindowOpenHandler.call(this, handler && ((details) => {
        const response = handler(details);
        const options = response?.overrideBrowserWindowOptions;
        return hidesTitleBar(options)
          ? { ...response, overrideBrowserWindowOptions: withNativeFrame(options) }
          : response;
      }));
    };

    // Navigation drops inserted CSS, so it is inserted again on every page load.
    contents.on("dom-ready", () => {
      contents.insertCSS(HIDE_WINDOW_BUTTONS_CSS).catch((error) => {
        fs.writeSync(2, `[archrepo] insertCSS failed: ${error}\n`);
      });
    });
  });

  return Object.create(electron, {
    BrowserWindow: { value: BrowserWindow, enumerable: true },
    BaseWindow: { value: BaseWindow, enumerable: true },
  });
}

// The app is an ES module, so its `import ... from "electron"` doesn't go through
// Module._load. A resolve hook sends those imports to a generated module that
// re-exports the patched object.
function redirectElectronImports(patched, names) {
  const key = Symbol.for("archrepo.electron");
  const moduleURL = "archrepo-electron:main";
  const source = [
    `const electron = globalThis[Symbol.for("archrepo.electron")];`,
    `export default electron;`,
    ...names.map((name) => `export const ${name} = electron.${name};`),
  ].join("\n");

  globalThis[key] = patched;
  registerHooks({
    resolve(specifier, context, nextResolve) {
      if ((specifier === "electron" || specifier === "electron/main") && context.conditions.includes("import")) {
        return { url: moduleURL, format: "module", shortCircuit: true };
      }
      return nextResolve(specifier, context);
    },
    load(url, context, nextLoad) {
      return url === moduleURL ? { format: "module", source, shortCircuit: true } : nextLoad(url, context);
    },
  });
}

// Molten is CommonJS and calls require("electron").
function redirectElectronRequires(patched) {
  const load = Module._load;
  Module._load = function (request, ...args) {
    return request === "electron" || request === "electron/main"
      ? patched
      : load.call(this, request, ...args);
  };
}

// CURSOR_CSD=1 keeps upstream's frameless windows.
if (process.platform === "linux" && process.env.CURSOR_CSD !== "1") {
  const electron = createRequire(import.meta.url)("electron");
  const patched = patchElectron(electron);
  redirectElectronImports(patched, Object.keys(electron).filter((name) => name !== "default"));
  redirectElectronRequires(patched);
}

await import(new URL(ORIGINAL_MAIN, import.meta.url).href);
