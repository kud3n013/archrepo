// patch-titlebar.js <resources/app dir> <cursor-bootstrap.js>
//
// Adds the bootstrap next to Cursor's package.json and points "main" at it.
// It fails if the entry point is missing, the tree is already patched, the app is no
// longer an ES module, the template placeholder is not found exactly once, or the
// names the bootstrap relies on are gone from upstream's code. A version bump that
// changes these then breaks the build instead of shipping a patch that does nothing.
"use strict";

const fs = require("fs");
const path = require("path");

const BOOTSTRAP_NAME = "archrepo-bootstrap.js";
const PLACEHOLDER = '"__ORIGINAL_MAIN__"';

// File -> text the bootstrap depends on.
const MARKERS = [
  ["out/main.js", 'titleBarStyle="hidden"'],
  ["out/vs/workbench/workbench.desktop.main.js", "window-controls-container"],
  ["out/vs/workbench/workbench.glass.main.js", '"data-component":"glass-window-controls"'],
];

function fail(message) {
  console.error(`patch-titlebar: ${message}`);
  process.exit(1);
}

const [appDir, template] = process.argv.slice(2);
if (!appDir || !template) {
  fail("usage: patch-titlebar.js <app dir> <bootstrap template>");
}

const pkgPath = path.join(appDir, "package.json");
const pkg = JSON.parse(fs.readFileSync(pkgPath, "utf8"));
const original = pkg.main;

if (!original) {
  fail("package.json has no main entry");
}
if (path.basename(original) === BOOTSTRAP_NAME) {
  fail("the app is already patched");
}
if (pkg.type !== "module") {
  fail(`package.json type is ${pkg.type}, expected module`);
}
if (!fs.existsSync(path.join(appDir, original))) {
  fail(`main entry not found: ${original}`);
}
for (const [file, text] of MARKERS) {
  if (!fs.readFileSync(path.join(appDir, file)).includes(text)) {
    fail(`${file} no longer contains ${text}`);
  }
}

const source = fs.readFileSync(template, "utf8");
if (source.split(PLACEHOLDER).length !== 2) {
  fail("template placeholder must appear exactly once");
}

fs.writeFileSync(path.join(appDir, BOOTSTRAP_NAME), source.replace(PLACEHOLDER, () => JSON.stringify(original)));
pkg.main = `./${BOOTSTRAP_NAME}`;
fs.writeFileSync(pkgPath, JSON.stringify(pkg, null, 2) + "\n");

console.log(`patch-titlebar: main ${original} -> ${pkg.main}`);
