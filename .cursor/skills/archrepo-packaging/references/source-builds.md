# Packages built from upstream source (CMake / Rust)

Use for anything compiled in `build()` instead of repacking a release asset. Siblings: `hyprscreenshot` (CMake + Ninja, C++), `kwin-effects-better-blur-dx` (CMake, private-ABI rebuilds), `reclaim` (Cargo, offline `cargo fetch` in prepare()).

## PKGBUILD shape
- Source the tag tarball: `"${pkgname}-${pkgver}.tar.gz::${url}/archive/refs/tags/v${pkgver}.tar.gz"`, then `updpkgsums` (the AUR often uses `SKIP` + commit hashes; don't copy that).
- CMake: `cmake -B build -S "${pkgname}-${pkgver}" -G Ninja -W no-dev -DCMAKE_BUILD_TYPE=None -DCMAKE_INSTALL_PREFIX=/usr`, `cmake --build build`, `DESTDIR="${pkgdir}" cmake --install build`, then install LICENSE to `/usr/share/licenses/${pkgname}/`. `None` keeps makepkg's CFLAGS; read CMakeLists for flags upstream forces per build type (e.g. -O3, tests only in Debug).
- makedepends: `cmake ninja` (+ `cargo rust` for Rust). Version floors from `pkg_check_modules(... foo>=X)` go into depends as `'foo>=X'`.

## Deriving depends / optdepends
- After a build: `objdump -p pkg/<pkg>/usr/bin/<bin> | grep NEEDED`, map each lib to its package with `pacman -Qqo /usr/lib/<lib>`. Only linked libs are depends; libs pkg-config pulls in just for headers (e.g. libdrm via hyprtoolkit) come transitively — drop them even if the AUR PKGBUILD lists them.
- Repo convention: write `gcc-libs` (not the split `libgcc`/`libstdc++`) and `glibc` explicitly.
- optdepends: grep the source for commands run by name and dlopen()ed libs: `grep -rnoE '"(wl-copy|notify-send|tesseract|...)[^"]*"' src` and `grep -rn 'dlopen\|execvp\|popen\|posix_spawn' src`. Add language/data packs a dlopen'd engine needs (e.g. `tesseract-data-eng`).

## Soname churn in Arch libraries
- `check-upstream.sh` `rebuild_on` only supports `kwin`. For binaries linking fast-moving repo libs (hyprutils/hyprtoolkit), don't depend on the soname provide (`libhyprutils.so=13-64`): it blocks `pacman -Syu` for the whole Hyprland stack on the next bump. Keep plain depends and state in the package doc which sonames it links and that a soname bump needs a `pkgrel` rebuild.

## Smoke test
- CLI: run `pkg/<pkg>/usr/bin/<bin> --help` (many C++ tools have no `--version`).
- Maintainer machine only: Wayland GUI against the user's live session. The agent shell has no session env, so `export WAYLAND_DISPLAY=wayland-1 XDG_RUNTIME_DIR=/run/user/$(id -u)` (check `ls /run/user/$(id -u)` for the socket name) and run a non-interactive mode, e.g. `hyprscreenshot --all --stdout > $TMPDIR/x.png; file $TMPDIR/x.png`. Delete any capture of the user's screen without viewing it. A cloud VM has no live session; use references/headless-gui-verification.md, or mark the PR `[not runtime-tested]`.
