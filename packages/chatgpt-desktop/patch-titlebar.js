"use strict";
const fs = require("node:fs");
const path = require("node:path");
const [root, bootstrap] = process.argv.slice(2);
const manifest = path.join(root, "package.json");
const pkg = JSON.parse(fs.readFileSync(manifest, "utf8"));
if (pkg.type !== "commonjs" || pkg.main !== ".vite/build/early-bootstrap.js") {
  throw new Error("ChatGPT entry point changed or was already patched");
}
const main = path.join(root, pkg.main);
if (!fs.readFileSync(main, "utf8").includes('require("electron")')) {
  throw new Error("ChatGPT no longer imports Electron via CommonJS");
}
// Vite filenames include a content hash. Check the actual window options.
const build = path.dirname(main);
const chunks = fs.readdirSync(build).filter(name => name.endsWith(".js"));
const overlay = 'titleBarStyle:"hidden",titleBarOverlay:';
const matches = chunks.some(name => {
  const js = fs.readFileSync(path.join(build, name), "utf8");
  if (!js.includes(".BrowserWindow(")) return false;
  // Check each case separately so the detached overlay cannot mask a change
  // to the primary window.
  return ["primary", "detached"].every(kind => {
    const marker = `case"${kind}":`;
    return js.split(marker).slice(1).some(rest => {
      const next = rest.indexOf('case"');
      return next >= 0 && rest.slice(0, next).includes(overlay);
    });
  });
});
if (!matches) throw new Error("Review ChatGPT primary and detached window decorations");
pkg.main = "kar-bootstrap.js";
fs.copyFileSync(bootstrap, path.join(root, pkg.main), fs.constants.COPYFILE_EXCL);
fs.writeFileSync(manifest, JSON.stringify(pkg, null, 2) + "\n");
