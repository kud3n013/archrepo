# Archived Packages 📦🗄️

This directory contains package recipes and maintenance scripts for packages that are **no longer actively distributed** in the `archrepo` pacman repository.

## Why Are Packages Archived?
Packages in this directory:
- Are **excluded** from the automated build and release matrix.
- Are **omitted** from `archrepo.db` — users cannot install them via `sudo pacman -S <package>`.
- Have had their compiled binary assets purged from GitHub Releases.
- Preserve all their PKGBUILDs, launcher scripts, configuration files, and patches in git history for future reference.

---

## Current Archived Packages

| Package | Original Upstream | Reason for Archiving |
|---|---|---|
| [`antigravity-swap`](./antigravity-swap/) | [hrmasss/antigravity-swap](https://github.com/hrmasss/antigravity-swap) | Wrong upstream; the package to use is `agy-swap`. |
| [`dbusmenu-shortcut-shim`](./dbusmenu-shortcut-shim/) | [kud3n013/dbusmenu-shortcut-shim](https://github.com/kud3n013/dbusmenu-shortcut-shim) | Global Menu mods removed; no package needs it any more. |
| [`hyprmod`](./hyprmod/) | [BlueManCZ/hyprmod](https://github.com/BlueManCZ/hyprmod) | Archived per maintainer request. |
| [`proton-pass-cli`](./proton-pass-cli/) | [Proton Pass CLI](https://protonpass.github.io/pass-cli) | Archived per maintainer request. |
| [`steam-globalmenu`](./steam-globalmenu/) | [kud3n013/steam-dbusmenu-export](https://github.com/kud3n013/steam-dbusmenu-export) | Global Menu mods removed per maintainer request. |
| [`stirling-pdf-desktop`](./stirling-pdf-desktop/) | [Stirling-Tools/Stirling-PDF](https://github.com/Stirling-Tools/Stirling-PDF) | Archived per maintainer request. |
| [`zed-globalmenu`](./zed-globalmenu/) | [Zed](https://zed.dev) | Global Menu mods removed; replaced by the unpatched `zed` package. |
| [`zen-browser`](./zen-browser/) | [zen-browser/desktop](https://github.com/zen-browser/desktop) | Archived per maintainer request. |

---

## How to Reactivate an Archived Package

To reactivate any package from this archive:

1. Move the package directory back to `packages/`:
   ```bash
   git mv archive/[package-name] packages/
   ```

2. Update the package list in [`README.md`](../README.md).

3. Commit and push to `main`. The CI workflow will automatically compile, index, and publish the package back into `archrepo.db`.
