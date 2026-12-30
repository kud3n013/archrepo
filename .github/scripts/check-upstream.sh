#!/usr/bin/env bash
set -euo pipefail

# check-upstream.sh: Checks upstream releases for a package and optionally applies updates.
# Usage: check-upstream.sh <pkg_dir> [--apply]

PKG_DIR="${1:-}"
APPLY="${2:-}"

if [ -z "$PKG_DIR" ] || [ ! -f "${PKG_DIR}/PKGBUILD" ]; then
  echo "Error: Directory '${PKG_DIR}' does not contain a PKGBUILD" >&2
  exit 1
fi

PKG=$(basename "$PKG_DIR")
CONFIG_FILE="${PKG_DIR}/upstream.json"

CHECK="none"
UPSTREAM=""

if [ -f "$CONFIG_FILE" ]; then
  CHECK=$(jq -r '.check // "none"' "$CONFIG_FILE")
  UPSTREAM=$(jq -r '.repo // ""' "$CONFIG_FILE")
fi

# Fallback: if no upstream.json, check if PKGBUILD URL is a GitHub repo.
# An explicit "check": "none" must stay disabled (e.g. packages whose url is this repo).
if [ ! -f "$CONFIG_FILE" ]; then
  URL=$(grep -oP '^url=["\x27]?\K[^"\x27]+' "${PKG_DIR}/PKGBUILD" || true)
  if [[ "$URL" =~ github\.com/([^/]+/[^/]+) ]]; then
    CHECK="github-release"
    UPSTREAM="${BASH_REMATCH[1]}"
  fi
fi

CURRENT=$(grep -oP '^pkgver=\K.*' "${PKG_DIR}/PKGBUILD" | tr -d '"'\' | head -1)
LATEST="$CURRENT"
UPDATE_NEEDED=false
EXTRA_INFO=""
NEW_BUILD=""
NEW_COMMIT=""

# GitHub Auth Header if GH_TOKEN or GITHUB_TOKEN is available
AUTH_HEADER=()
if [ -n "${GH_TOKEN:-}" ]; then
  AUTH_HEADER=(-H "Authorization: token ${GH_TOKEN}")
elif [ -n "${GITHUB_TOKEN:-}" ]; then
  AUTH_HEADER=(-H "Authorization: token ${GITHUB_TOKEN}")
fi

case "$CHECK" in
  github-release)
    if [ -n "$UPSTREAM" ]; then
      RELEASE_JSON=$(curl -s "${AUTH_HEADER[@]}" "https://api.github.com/repos/${UPSTREAM}/releases/latest" || true)
      TAG=$(echo "$RELEASE_JSON" | jq -r '.tag_name // empty' 2>/dev/null || true)
      TAG="${TAG#v}"
      [ -n "$TAG" ] && [ "$TAG" != "null" ] && LATEST="$TAG"

      # zalo-for-linux packages the x86_64 ZaDark AppImage
      # (Zalo-<ver>+ZaDark-<zadark>-<commit>-x86_64.AppImage). The release also has
      # -Original- builds and other architectures, sometimes with another ZaDark
      # version, so the asset is matched exactly and the newest ZaDark build wins.
      # Without such an asset the check fails instead of guessing.
      if [ "$PKG" = "zalo-for-linux" ] && [ -n "$TAG" ] && [ "$TAG" != "null" ]; then
        ASSET=$(echo "$RELEASE_JSON" | jq -r --arg prefix "Zalo-${TAG}+ZaDark-" \
          '.assets[].name | select(startswith($prefix) and endswith("-x86_64.AppImage"))' 2>/dev/null \
          | grep -E '^Zalo-[0-9.]+\+ZaDark-[0-9.]+-[0-9a-fA-F]+-x86_64\.AppImage$' | sort -V | tail -1 || true)
        if [ -z "$ASSET" ]; then
          echo "::error::zalo-for-linux: release ${TAG} has no x86_64 +ZaDark- AppImage" >&2
          exit 1
        fi
        NEW_COMMIT=$(echo "$ASSET" | grep -oP '\-\K[0-9a-fA-F]+(?=-x86_64\.AppImage$)')
        NEW_ZADARK=$(echo "$ASSET" | grep -oP '\+ZaDark-\K[0-9.]+(?=-)')
        CURRENT_COMMIT=$(grep -oP '^_commithash=\K.*' "${PKG_DIR}/PKGBUILD" || true)
        CURRENT_ZADARK=$(grep -oP '^_zadarkver=\K.*' "${PKG_DIR}/PKGBUILD" || true)
        if [ "$NEW_COMMIT" != "$CURRENT_COMMIT" ] || [ "$NEW_ZADARK" != "$CURRENT_ZADARK" ]; then
          UPDATE_NEEDED=true
          EXTRA_INFO="asset: ${ASSET}"
        fi
      fi
    fi
    ;;

  ghidra-release)
    # Tags are Ghidra_<ver>_build and the asset is ghidra_<ver>_PUBLIC_<YYYYMMDD>.zip.
    # The date, kept in _build, is only known from the asset name, and a
    # rebuilt release can keep the version with a new date. Without the zip
    # the check fails instead of guessing.
    if [ -n "$UPSTREAM" ]; then
      RELEASE_JSON=$(curl -s "${AUTH_HEADER[@]}" "https://api.github.com/repos/${UPSTREAM}/releases/latest" || true)
      TAG=$(echo "$RELEASE_JSON" | jq -r '.tag_name // empty' 2>/dev/null || true)
      if [[ "$TAG" =~ ^Ghidra_([0-9]+(\.[0-9]+)*)_build$ ]]; then
        VER="${BASH_REMATCH[1]}"
        ASSET=$(echo "$RELEASE_JSON" | jq -r '.assets[].name' 2>/dev/null \
          | grep -E "^ghidra_${VER//./\\.}_PUBLIC_[0-9]{8}\.zip$" | sort | tail -1 || true)
        if [ -z "$ASSET" ]; then
          echo "::error::ghidra: release ${TAG} has no ghidra_${VER}_PUBLIC_<date>.zip" >&2
          exit 1
        fi
        LATEST="$VER"
        NEW_BUILD=$(echo "$ASSET" | grep -oP '_PUBLIC_\K[0-9]{8}(?=\.zip$)')
        CURRENT_BUILD=$(grep -oP '^_build=\K.*' "${PKG_DIR}/PKGBUILD" || true)
        if [ "$NEW_BUILD" != "$CURRENT_BUILD" ]; then
          UPDATE_NEEDED=true
          EXTRA_INFO="build: ${CURRENT_BUILD} -> ${NEW_BUILD}"
        fi
      fi
    fi
    ;;

  beeper-redirect)
    HEADERS=$(curl -sI -A "curl/8" "https://api.beeper.com/desktop/download/linux/x64/stable/com.automattic.beeper.desktop" || true)
    VER=$(echo "$HEADERS" | grep -i '^location:' | grep -oP 'Beeper-\K[0-9.]+(?=-x86_64\.AppImage)' | head -1 || true)
    [ -n "$VER" ] && LATEST="$VER"
    ;;

  zotero-redirect)
    HEADERS=$(curl -sI "https://www.zotero.org/download/client/dl?channel=release&platform=linux-x86_64" || true)
    VER=$(echo "$HEADERS" | grep -i '^location:' | grep -oP 'client/release/\K[0-9.]+(?=/Zotero)' | head -1 || true)
    [ -n "$VER" ] && LATEST="$VER"
    ;;

  cursor-redirect)
    HEADERS=$(curl -sI "https://api2.cursor.sh/updates/download/golden/linux-x64-deb/cursor/latest" || true)
    # Fall back to the current major.minor channel (e.g. 3.24.12 -> 3.24), never a hard-coded older one
    [ -z "$(echo "$HEADERS" | grep -i '^location:')" ] && HEADERS=$(curl -sI "https://api2.cursor.sh/updates/download/golden/linux-x64-deb/cursor/${CURRENT%.*}" || true)
    VER=$(echo "$HEADERS" | grep -i '^location:' | grep -oP 'cursor_\K[0-9.]+(?=_amd64\.deb)' | head -1 || true)
    NEW_COMMIT=$(echo "$HEADERS" | grep -i '^location:' | grep -oP 'production/\K[0-9a-fA-F]+(?=/linux)' | head -1 || true)
    [ -n "$VER" ] && LATEST="$VER"
    CURRENT_COMMIT=$(grep -oP '^_commithash=\K.*' "${PKG_DIR}/PKGBUILD" || true)
    if [ -n "$NEW_COMMIT" ] && [ "$NEW_COMMIT" != "$CURRENT_COMMIT" ]; then
      UPDATE_NEEDED=true
      EXTRA_INFO="commit: ${CURRENT_COMMIT} -> ${NEW_COMMIT}"
    fi
    ;;

  cursor-cli)
    # cursor.com/install is the script the download page's CLI installer runs.
    # It embeds https://downloads.cursor.com/lab/<date>-<hash>/linux/x64/agent-cli-package.tar.gz
    INSTALL_SH=$(curl -fsSL "https://cursor.com/install" || true)
    VER=$(echo "$INSTALL_SH" | grep -oP 'downloads\.cursor\.com/lab/\K[0-9]{4}\.[0-9]{2}\.[0-9]{2}(?=-[0-9a-fA-F]+/)' | head -1 || true)
    NEW_COMMIT=$(echo "$INSTALL_SH" | grep -oP 'downloads\.cursor\.com/lab/[0-9]{4}\.[0-9]{2}\.[0-9]{2}-\K[0-9a-fA-F]+(?=/)' | head -1 || true)
    [ -n "$VER" ] && LATEST="$VER"
    CURRENT_COMMIT=$(grep -oP '^_commithash=\K.*' "${PKG_DIR}/PKGBUILD" || true)
    if [ -n "$NEW_COMMIT" ] && [ "$NEW_COMMIT" != "$CURRENT_COMMIT" ]; then
      UPDATE_NEEDED=true
      EXTRA_INFO="commit: ${CURRENT_COMMIT} -> ${NEW_COMMIT}"
    fi
    ;;

  codeberg-release)
    if [ -n "$UPSTREAM" ]; then
      TAG=$(curl -s "https://codeberg.org/api/v1/repos/${UPSTREAM}/releases/latest" | jq -r '.tag_name // empty' 2>/dev/null || true)
      TAG="${TAG#v}"
      [ -n "$TAG" ] && [ "$TAG" != "null" ] && LATEST="$TAG"
    fi
    ;;

  codeberg-branch)
    # Tracks a branch head rather than releases (kwin-scripts-krohnkite-fork builds
    # kud3n's fork). The version is what the PKGBUILD's pkgver() derives from
    # `git describe --long --tags` (0.9.10.0-45-gfef8405 -> 0.9.10.0.r45.gfef8405),
    # so a blobless clone is described here the same way.
    BRANCH=""
    [ -f "$CONFIG_FILE" ] && BRANCH=$(jq -r '.branch // ""' "$CONFIG_FILE")
    if [ -n "$UPSTREAM" ] && [ -n "$BRANCH" ]; then
      CLONE_DIR=$(mktemp -d)
      if git clone -q --filter=blob:none --no-checkout --single-branch -b "$BRANCH" \
          "https://codeberg.org/${UPSTREAM}.git" "$CLONE_DIR" 2>/dev/null; then
        DESC=$(git -C "$CLONE_DIR" describe --long --tags 2>/dev/null || true)
        SHA=$(git -C "$CLONE_DIR" rev-parse HEAD 2>/dev/null || true)
        if [ -n "$DESC" ] && [ -n "$SHA" ]; then
          LATEST=$(echo "$DESC" | sed 's/\([^-]*-g\)/r\1/;s/-/./g')
          CURRENT_COMMIT=$(grep -oP '^_commithash=\K.*' "${PKG_DIR}/PKGBUILD" || true)
          if [ "$SHA" != "$CURRENT_COMMIT" ]; then
            NEW_COMMIT="$SHA"
            EXTRA_INFO="commit: ${CURRENT_COMMIT:0:7} -> ${SHA:0:7}"
          fi
        fi
      fi
      rm -rf "$CLONE_DIR"
    fi
    ;;

  github-branch)
    # Tracks a branch head of a fork with no tags (sine-fork builds kud3n's fork
    # of Sine). The version is what the PKGBUILD's pkgver() derives: the engine
    # version in engine.json without cosine's "c" suffix, the commit count and
    # the short hash (2.3.4.1.r1331.g79e4674).
    BRANCH=""
    [ -f "$CONFIG_FILE" ] && BRANCH=$(jq -r '.branch // ""' "$CONFIG_FILE")
    if [ -n "$UPSTREAM" ] && [ -n "$BRANCH" ]; then
      CLONE_DIR=$(mktemp -d)
      if git clone -q --filter=blob:none --no-checkout --single-branch -b "$BRANCH" \
          "https://github.com/${UPSTREAM}.git" "$CLONE_DIR" 2>/dev/null; then
        ENGINE_VER=$(git -C "$CLONE_DIR" show HEAD:engine.json 2>/dev/null | jq -r '.updates[0].version // empty' 2>/dev/null || true)
        ENGINE_VER="${ENGINE_VER%c}"
        COUNT=$(git -C "$CLONE_DIR" rev-list --count HEAD 2>/dev/null || true)
        SHA=$(git -C "$CLONE_DIR" rev-parse HEAD 2>/dev/null || true)
        if [ -n "$ENGINE_VER" ] && [ -n "$COUNT" ] && [ -n "$SHA" ]; then
          LATEST="${ENGINE_VER}.r${COUNT}.g${SHA:0:7}"
          CURRENT_COMMIT=$(grep -oP '^_commithash=\K.*' "${PKG_DIR}/PKGBUILD" || true)
          if [ "$SHA" != "$CURRENT_COMMIT" ]; then
            NEW_COMMIT="$SHA"
            EXTRA_INFO="commit: ${CURRENT_COMMIT:0:7} -> ${SHA:0:7}"
          fi
        fi
      fi
      rm -rf "$CLONE_DIR"
    fi
    ;;

  github-snapshot)
    # Tracks a branch with no releases. pkgver is the pinned
    # commit's UTC date (YYYYMMDD); the pin moves to the branch head only once
    # the head is min_age_days newer, so a multi-hour source build runs at
    # most that often.
    BRANCH=""
    MIN_AGE=0
    if [ -f "$CONFIG_FILE" ]; then
      BRANCH=$(jq -r '.branch // ""' "$CONFIG_FILE")
      MIN_AGE=$(jq -r '.min_age_days // 0' "$CONFIG_FILE")
    fi
    if [ -n "$UPSTREAM" ] && [ -n "$BRANCH" ] && [[ "$MIN_AGE" =~ ^[0-9]+$ ]] && [[ "$CURRENT" =~ ^[0-9]{8}$ ]]; then
      HEAD_JSON=$(curl -s "${AUTH_HEADER[@]}" "https://api.github.com/repos/${UPSTREAM}/commits/${BRANCH}" || true)
      SHA=$(echo "$HEAD_JSON" | jq -r '.sha // empty' 2>/dev/null || true)
      HEAD_DATE=$(echo "$HEAD_JSON" | jq -r '.commit.committer.date // empty' 2>/dev/null || true)
      CURRENT_COMMIT=$(grep -oP '^_commithash=\K.*' "${PKG_DIR}/PKGBUILD" || true)
      if [[ "$SHA" =~ ^[0-9a-f]{40}$ ]] && [ -n "$HEAD_DATE" ] && [ "$SHA" != "$CURRENT_COMMIT" ]; then
        HEAD_SECS=$(date -u -d "$HEAD_DATE" +%s)
        PIN_SECS=$(date -u -d "$CURRENT" +%s)
        if [ $(( (HEAD_SECS - PIN_SECS) / 86400 )) -ge "$MIN_AGE" ]; then
          LATEST=$(date -u -d "@${HEAD_SECS}" +%Y%m%d)
          NEW_COMMIT="$SHA"
          UPDATE_NEEDED=true
          EXTRA_INFO="commit: ${CURRENT_COMMIT:0:7} -> ${SHA:0:7}"
        fi
      fi
    fi
    ;;

  antigravity-download)
    DOWNLOAD_HTML=$(curl -sL --compressed -A "Mozilla/5.0" "https://antigravity.google/download" || true)
    MATCH=$(echo "$DOWNLOAD_HTML" | grep -oP 'https://storage\.googleapis\.com/antigravity-public/antigravity-hub/\K[0-9.]+\-[0-9]+(?=/linux-x64/Antigravity\.tar\.gz)' | head -1 || true)
    if [ -n "$MATCH" ]; then
      VER="${MATCH%%-*}"
      NEW_BUILD="${MATCH##*-}"
      LATEST="$VER"
      CURRENT_BUILD=$(grep -oP '^_build=\K.*' "${PKG_DIR}/PKGBUILD" || true)
      if [ -n "$NEW_BUILD" ] && [ "$NEW_BUILD" != "$CURRENT_BUILD" ]; then
        UPDATE_NEEDED=true
        EXTRA_INFO="build: ${CURRENT_BUILD} -> ${NEW_BUILD}"
      fi
    fi
    ;;

  antigravity-cli-manifest)
    # The CLI's own auto-updater manifest: {"version", "url", "sha512"}. The url carries
    # <version>-<build>; a rebuilt release can keep the version and change only the build.
    MANIFEST=$(curl -s "https://antigravity-cli-auto-updater-974169037036.us-central1.run.app/manifests/linux_amd64.json" || true)
    MATCH=$(echo "$MANIFEST" | jq -r '.url // empty' 2>/dev/null | grep -oP 'antigravity-public/antigravity-cli/\K[0-9.]+-[0-9]+(?=/linux-x64/cli_linux_x64\.tar\.gz)' | head -1 || true)
    if [ -n "$MATCH" ]; then
      VER="${MATCH%%-*}"
      NEW_BUILD="${MATCH##*-}"
      LATEST="$VER"
      CURRENT_BUILD=$(grep -oP '^_build=\K.*' "${PKG_DIR}/PKGBUILD" || true)
      if [ -n "$NEW_BUILD" ] && [ "$NEW_BUILD" != "$CURRENT_BUILD" ]; then
        UPDATE_NEEDED=true
        EXTRA_INFO="build: ${CURRENT_BUILD} -> ${NEW_BUILD}"
      fi
    fi
    ;;

  gdlauncher-cdn)
    VER=$(curl -s -A "Mozilla/5.0" "https://cdn-raw.gdl.gg/launcher/latest-linux.yml" | grep -oP '^version:\s*\K[0-9.]+' | head -1 || true)
    [ -n "$VER" ] && LATEST="$VER"
    ;;

  searxng-commit|github-commit)
    # r<commit count>.<short sha> of a branch head (default branch unless
    # upstream.json sets "branch"), matching a `git rev-list --count` pkgver().
    if [ -n "$UPSTREAM" ]; then
      BRANCH=""
      [ -f "$CONFIG_FILE" ] && BRANCH=$(jq -r '.branch // ""' "$CONFIG_FILE")
      COMMITS_URL="https://api.github.com/repos/${UPSTREAM}/commits?per_page=1${BRANCH:+&sha=${BRANCH}}"
      COMMITS_RESP=$(curl -sI "${AUTH_HEADER[@]}" -H "User-Agent: curl/8" "$COMMITS_URL" || true)
      COUNT=$(echo "$COMMITS_RESP" | grep -i '^link:' | grep -oP '[?&]page=\K[0-9]+(?=>;\s*rel="last")' | head -1 || true)
      SHA_JSON=$(curl -s "${AUTH_HEADER[@]}" -H "User-Agent: curl/8" "$COMMITS_URL" || true)
      SHORT_SHA=$(echo "$SHA_JSON" | jq -r '.[0].sha[0:7] // empty' 2>/dev/null || true)
      if [ -n "$COUNT" ] && [ -n "$SHORT_SHA" ] && [ "$SHORT_SHA" != "null" ]; then
        LATEST="r${COUNT}.${SHORT_SHA}"
      fi
    fi
    ;;

  proton-mail-json)
    VER=$(curl -s "https://proton.me/download/mail/linux/version.json" | jq -r '[.Releases[] | select(.CategoryName == "Stable")][0].Version // empty' 2>/dev/null || true)
    [ -n "$VER" ] && [ "$VER" != "null" ] && LATEST="$VER"
    ;;

  proton-pass-json)
    VER=$(curl -s "https://proton.me/download/pass/linux/version.json" | jq -r '[.Releases[] | select(.CategoryName == "Stable")][0].Version // empty' 2>/dev/null || true)
    [ -n "$VER" ] && [ "$VER" != "null" ] && LATEST="$VER"
    ;;

  lumo-json)
    # Tauri updater manifest of the desktop app: {"version", "platforms": {...}}.
    VER=$(curl -s "https://lumo.protondownload.com/desktop/linux/latest.json" | jq -r '.version // empty' 2>/dev/null || true)
    [ -n "$VER" ] && [ "$VER" != "null" ] && LATEST="$VER"
    ;;

  proton-pass-cli-json)
    VER=$(curl -s "https://proton.me/download/pass-cli/versions.json" | jq -r '.passCliVersions.version // empty' 2>/dev/null || true)
    [ -n "$VER" ] && [ "$VER" != "null" ] && LATEST="$VER"
    ;;

  proton-drive-cli-html)
    # Proton publishes no JSON feed for the Drive CLI; the download index page carries "Proton Drive CLI <ver>".
    VER=$(curl -s "https://proton.me/download/drive/cli/index.html" | grep -oP '<h1>Proton Drive CLI \K[0-9.]+' | head -1 || true)
    [ -n "$VER" ] && LATEST="$VER"
    ;;

  millennium-github-prerelease)
    # Millennium uses pre-release tags (e.g. v3.5.0-beta.3) which /releases/latest skips.
    # Fetch the most recent release with linux archive and drop hyphens (3.6.0-beta.1 -> 3.6.0beta.1)
    # so vercmp orders the prerelease before the final 3.6.0.
    if [ -n "$UPSTREAM" ]; then
      TAG=$(curl -s "${AUTH_HEADER[@]}" "https://api.github.com/repos/${UPSTREAM}/releases" | \
        jq -r '[.[] | select(.draft == false and (.assets[].name | test("linux-x86_64.*tar\\.gz")) )][0].tag_name // empty' 2>/dev/null || true)
      TAG="${TAG#v}"
      TAG="${TAG//-/}"
      [ -n "$TAG" ] && [ "$TAG" != "null" ] && LATEST="$TAG"
    fi
    ;;

  linux-enable-ir-emitter-release)
    # Prereleases count (the package tracks the v7 beta), so /releases/latest is
    # not used. The newest release with the x86-64 binary wins; its version comes
    # from the asset name, because the tag can lag it (tag 7.0.0-beta ships
    # 7.0.0-beta2). Hyphens are dropped (7.0.0-beta2 -> 7.0.0beta2) so vercmp
    # orders the prerelease before the final 7.0.0.
    if [ -n "$UPSTREAM" ]; then
      RELEASE_JSON=$(curl -s "${AUTH_HEADER[@]}" "https://api.github.com/repos/${UPSTREAM}/releases?per_page=20" | \
        jq -c '[.[] | select(.draft == false and any(.assets[].name; test("^linux-enable-ir-emitter-.+-release-x86-64\\.tar\\.gz$")))][0] // empty' 2>/dev/null || true)
      if [ -n "$RELEASE_JSON" ]; then
        NEW_RELTAG=$(echo "$RELEASE_JSON" | jq -r '.tag_name // empty')
        VER=$(echo "$RELEASE_JSON" | jq -r '.assets[].name' | grep -oP '^linux-enable-ir-emitter-\K.+(?=-release-x86-64\.tar\.gz$)' | head -1 || true)
        VER="${VER//-/}"
        [ -n "$VER" ] && LATEST="$VER"
        CURRENT_RELTAG=$(grep -oP '^_reltag=\K.*' "${PKG_DIR}/PKGBUILD" || true)
        if [ -n "$NEW_RELTAG" ] && [ "$NEW_RELTAG" != "$CURRENT_RELTAG" ]; then
          UPDATE_NEEDED=true
          EXTRA_INFO="tag: ${CURRENT_RELTAG} -> ${NEW_RELTAG}"
        fi
      fi
    fi
    ;;

  katlendar-prerelease)
    # Katlendar is in beta and every release is a prerelease, so /releases/latest
    # is empty. The newest release carrying the x86_64 Linux tarball wins; the tag
    # (v0.1.0-beta.2) loses its "v" and hyphens (0.1.0beta.2) so vercmp orders
    # the prerelease before the final 0.1.0. Without the tarball the check fails.
    if [ -n "$UPSTREAM" ]; then
      RELEASE_JSON=$(curl -s "${AUTH_HEADER[@]}" "https://api.github.com/repos/${UPSTREAM}/releases?per_page=20" | \
        jq -c '[.[] | select(.draft == false)][0] // empty' 2>/dev/null || true)
      if [ -n "$RELEASE_JSON" ]; then
        TAG=$(echo "$RELEASE_JSON" | jq -r '.tag_name // empty')
        VER="${TAG#v}"
        if ! echo "$RELEASE_JSON" | jq -e --arg a "katlendar-${VER}-linux-x86_64.tar.gz" 'any(.assets[].name; . == $a)' >/dev/null; then
          echo "::error::katlendar: release ${TAG} has no katlendar-${VER}-linux-x86_64.tar.gz" >&2
          exit 1
        fi
        LATEST="${VER//-/}"
      fi
    fi
    ;;

  serein-nightly)
    # Serein only publishes nightly prereleases, so /releases/latest is empty.
    # The newest release carrying upstream's own x86_64 Arch package wins. Its
    # asset name holds the version in upstream's Arch form (1.0.0pre.nightly.<date>.<n>)
    # and upstream's pkgrel, kept in _build; the tag is kept in _reltag.
    if [ -n "$UPSTREAM" ]; then
      RELEASE_JSON=$(curl -s "${AUTH_HEADER[@]}" "https://api.github.com/repos/${UPSTREAM}/releases?per_page=20" | \
        jq -c '[.[] | select(.draft == false and any(.assets[].name; test("-Linux-arch-serein-.+-x86_64\\.pkg\\.tar\\.zst$")))][0] // empty' 2>/dev/null || true)
      if [ -n "$RELEASE_JSON" ]; then
        NEW_RELTAG=$(echo "$RELEASE_JSON" | jq -r '.tag_name // empty')
        ASSET=$(echo "$RELEASE_JSON" | jq -r '.assets[].name' | grep -E -- '-Linux-arch-serein-.+-x86_64\.pkg\.tar\.zst$' | head -1 || true)
        if [[ "$ASSET" =~ -Linux-arch-serein-([0-9A-Za-z._+]+)-([0-9]+)-x86_64\.pkg\.tar\.zst$ ]]; then
          LATEST="${BASH_REMATCH[1]}"
          NEW_BUILD="${BASH_REMATCH[2]}"
          CURRENT_RELTAG=$(grep -oP '^_reltag=\K.*' "${PKG_DIR}/PKGBUILD" || true)
          CURRENT_BUILD=$(grep -oP '^_build=\K.*' "${PKG_DIR}/PKGBUILD" || true)
          if [ "$NEW_RELTAG" != "$CURRENT_RELTAG" ] || [ "$NEW_BUILD" != "$CURRENT_BUILD" ]; then
            UPDATE_NEEDED=true
            EXTRA_INFO="tag: ${CURRENT_RELTAG} -> ${NEW_RELTAG}; build: ${CURRENT_BUILD} -> ${NEW_BUILD}"
          fi
        else
          echo "::error::serein: release ${NEW_RELTAG} has no parsable Arch package asset" >&2
          exit 1
        fi
      fi
    fi
    ;;

  obsidian-desktop)
    # Obsidian releases include both mobile (e.g. Android apk only) and desktop builds.
    # Filter releases for the latest release containing the desktop debian package.
    if [ -n "$UPSTREAM" ]; then
      RELEASES_JSON=$(curl -s "${AUTH_HEADER[@]}" "https://api.github.com/repos/${UPSTREAM}/releases?per_page=20" || true)
      TAG=$(echo "$RELEASES_JSON" | jq -r '[.[] | select(.assets[].name | test("^obsidian_.*_amd64\\.deb$"))][0].tag_name // empty' 2>/dev/null || true)
      TAG="${TAG#v}"
      [ -n "$TAG" ] && [ "$TAG" != "null" ] && LATEST="$TAG"
    fi
    ;;

  triggers-client-release)
    # Staging builds (v4.6.1-staging) are published as ordinary releases, so
    # /releases/latest can return one. Take the newest plain vX.Y.Z tag that
    # carries the x86_64 .deb the PKGBUILD downloads.
    if [ -n "$UPSTREAM" ]; then
      RELEASES_JSON=$(curl -s "${AUTH_HEADER[@]}" "https://api.github.com/repos/${UPSTREAM}/releases?per_page=20" || true)
      TAG=$(echo "$RELEASES_JSON" | jq -r '[.[] | .tag_name as $tag | select(.draft == false and .prerelease == false
        and ($tag | test("^v[0-9]+(\\.[0-9]+)+$"))
        and any(.assets[].name; . == "Triggers.Client_\($tag | ltrimstr("v"))_amd64.deb"))][0].tag_name // empty' 2>/dev/null || true)
      TAG="${TAG#v}"
      [ -n "$TAG" ] && [ "$TAG" != "null" ] && LATEST="$TAG"
    fi
    ;;

  horizon-launcher-tag)
    # Launcher releases are tagged launcher@X.Y.Z and never marked latest (the game's
    # Nightlies fill /releases), so the tags are listed with git instead. The older
    # launcher-vX.Y.Z series (up to launcher-v0.9.0) is left out: it sorts above 0.2.x.
    # The tag can precede the release by over an hour (0.2.117), so a version is taken
    # only once the tarball the PKGBUILD downloads is published.
    if [ -n "$UPSTREAM" ]; then
      TAG=$(git ls-remote --tags --refs "https://github.com/${UPSTREAM}.git" 'launcher@*' 2>/dev/null | \
        grep -oP 'refs/tags/launcher@\K[0-9]+(\.[0-9]+)+$' | sort -V | tail -n 1 || true)
      if [ -n "$TAG" ] && curl -sfIL -m 30 -o /dev/null \
        "https://github.com/${UPSTREAM}/releases/download/launcher%40${TAG}/horizon-launcher-linux-x86_64.tar.gz"; then
        LATEST="$TAG"
      fi
    fi
    ;;

  jellyfin-desktop-tag)
    # Upstream marks every 2.x (Qt 6) release as a prerelease, so /releases/latest
    # stays on 1.12.0, the retired Qt 5 app. The PKGBUILD builds from the tag tarball,
    # so the newest vX.Y.Z or vX.Y.Z-preN tag is taken from git. sort -V puts "~"
    # before the end of the string, which keeps 2.1.0-pre2 below the final 2.1.0.
    # The hyphen is dropped from pkgver (2.1.0pre2); the tag is kept in _reltag.
    if [ -n "$UPSTREAM" ]; then
      TAG=$(git ls-remote --tags --refs "https://github.com/${UPSTREAM}.git" 'v*' 2>/dev/null | \
        grep -oP 'refs/tags/v\K[0-9]+(\.[0-9]+)+(-pre[0-9]+)?$' | tr '-' '~' | sort -V | tail -n 1 | tr '~' '-' || true)
      if [ -n "$TAG" ]; then
        LATEST="${TAG//-/}"
        NEW_RELTAG="$TAG"
      fi
    fi
    ;;

  chatgpt-desktop-apt)
    VER=$(curl -fsSL --max-time 30 "https://persistent.oaistatic.com/codex-app-prod/linux/deb/dists/stable/main/binary-amd64/Packages" | \
      awk '/^Package: /{p=($2=="chatgpt")} p && /^Version: / && $2 ~ /^[0-9]+[.][0-9]+[.][0-9]+$/{print $2}' | sort -V | tail -n 1 || true)
    [ -n "$VER" ] && LATEST="$VER"
    ;;

  claude-desktop-apt)
    # The apt index lists every published version; take the newest claude-desktop stanza.
    VER=$(curl -s "https://downloads.claude.ai/claude-desktop/apt/stable/dists/stable/main/binary-amd64/Packages" | \
      awk '/^Package: /{p=($2=="claude-desktop")} p && /^Version: /{print $2}' | sort -V | tail -n 1 || true)
    [ -n "$VER" ] && LATEST="$VER"
    ;;

  z-library-feed)
    # The app's own electron-updater feed (named by the library's /eapi/info/service).
    # It lists only the .deb and .rpm, so a version is taken only once the tarball
    # the PKGBUILD downloads is up next to it.
    FEED_BASE="https://s3proxy-alp.cdn-zlib.sk/swfs_second_public_files/soft/desktop"
    VER=$(curl -s -m 30 "${FEED_BASE}/latest-linux.yml" | grep -oP '^version:\s*\K[0-9.]+' | head -1 || true)
    if [ -n "$VER" ] && curl -sfI -m 30 -o /dev/null "${FEED_BASE}/Z-Library-${VER}.tar.gz"; then
      LATEST="$VER"
    fi
    ;;

  pypi)
    # "repo" is the PyPI project name. info.version is the newest final release
    # (pre-releases are left out unless nothing else exists), and it is taken
    # only once a pure-Python wheel for it is on PyPI.
    if [ -n "$UPSTREAM" ]; then
      PYPI_JSON=$(curl -s -m 30 "https://pypi.org/pypi/${UPSTREAM}/json" || true)
      VER=$(echo "$PYPI_JSON" | jq -r '.info.version // empty' 2>/dev/null || true)
      if [ -n "$VER" ] && echo "$PYPI_JSON" | jq -e --arg v "$VER" \
          '.releases[$v][]? | select(.packagetype == "bdist_wheel" and (.filename | endswith("-py3-none-any.whl")))' >/dev/null 2>&1; then
        LATEST="$VER"
      fi
    fi
    ;;

  none)
    ;;
esac

if [ "$LATEST" != "$CURRENT" ]; then
  if ! [[ "$LATEST" =~ ^[0-9A-Za-z._+]+$ ]]; then
    echo "Warning: Rejected upstream version with invalid characters: '${LATEST}'" >&2
    UPDATE_NEEDED=false
  elif ! command -v vercmp &>/dev/null; then
    echo "Error: vercmp (pacman) is required to compare versions" >&2
    exit 1
  elif [ "$(vercmp "$LATEST" "$CURRENT")" -lt 0 ]; then
    # A stale CDN redirect or a mis-sorted release list must never downgrade the
    # package; build/commit ids reported alongside belong to that older release.
    echo "Warning: Rejected upstream version older than current: '${LATEST}' < '${CURRENT}'" >&2
    UPDATE_NEEDED=false
    NEW_BUILD=""
    NEW_COMMIT=""
    NEW_ZADARK=""
    NEW_RELTAG=""
  else
    UPDATE_NEEDED=true
  fi
fi

# rebuild_on: a package built against another package's private ABI (e.g. a
# KWin effect) must be rebuilt whenever that package changes in the sync
# database, even if upstream has no new release. Only "kwin" is supported.
NEW_KWIN=""
REBUILD_ON=""
if [ -f "$CONFIG_FILE" ]; then
  REBUILD_ON=$(jq -r '.rebuild_on // ""' "$CONFIG_FILE")
fi
if [ "$REBUILD_ON" = "kwin" ]; then
  # The container ran pacman -Sy(u), so the sync database is current
  FETCHED_KWIN=""
  if command -v pacman &>/dev/null; then
    FETCHED_KWIN=$(pacman -Si kwin 2>/dev/null | awk -F' *: ' '/^Version/{print $2; exit}' || true)
  fi
  RECORDED_KWIN=$(grep -oP '^_kwinver=\K.*' "${PKG_DIR}/PKGBUILD" | tr -d '"'\' | head -1 || true)
  if [ -z "$FETCHED_KWIN" ]; then
    echo "Warning: Could not read the kwin version from the sync database; skipping kwin rebuild check" >&2
  elif ! [[ "$FETCHED_KWIN" =~ ^[0-9A-Za-z._+:-]+$ ]]; then
    echo "Warning: Rejected kwin version with invalid characters: '${FETCHED_KWIN}'" >&2
  elif [ -z "$RECORDED_KWIN" ]; then
    echo "Warning: PKGBUILD has no _kwinver= line; skipping kwin rebuild check" >&2
  elif [ "$FETCHED_KWIN" != "$RECORDED_KWIN" ]; then
    # A rejected (older or malformed) upstream version leaves LATEST unchanged;
    # reset it so --apply only bumps pkgrel instead of downgrading pkgver.
    [ "$UPDATE_NEEDED" = "true" ] || LATEST="$CURRENT"
    UPDATE_NEEDED=true
    NEW_KWIN="$FETCHED_KWIN"
    EXTRA_INFO="${EXTRA_INFO:+${EXTRA_INFO}; }kwin: ${RECORDED_KWIN} -> ${FETCHED_KWIN}"
  fi
elif [ -n "$REBUILD_ON" ]; then
  echo "Warning: Ignoring unsupported rebuild_on value '${REBUILD_ON}' (only 'kwin' is supported)" >&2
fi

if [ "$APPLY" = "--apply" ] && [ "$UPDATE_NEEDED" = "true" ]; then
  if [ "$LATEST" != "$CURRENT" ]; then
    sed -i "s/^pkgver=.*/pkgver=${LATEST}/" "${PKG_DIR}/PKGBUILD"
    sed -i "s/^pkgrel=.*/pkgrel=1/" "${PKG_DIR}/PKGBUILD"
  else
    # Same pkgver but a new upstream build/commit: bump pkgrel so the package
    # filename changes, otherwise CI sees it as already published and skips it.
    CURRENT_REL=$(grep -oP '^pkgrel=\K[0-9]+' "${PKG_DIR}/PKGBUILD" | head -1)
    sed -i "s/^pkgrel=.*/pkgrel=$((CURRENT_REL + 1))/" "${PKG_DIR}/PKGBUILD"
  fi
  if [ -n "$NEW_BUILD" ] && [[ "$NEW_BUILD" =~ ^[0-9A-Za-z._+]+$ ]]; then
    sed -i "s/^_build=.*/_build=${NEW_BUILD}/" "${PKG_DIR}/PKGBUILD"
  fi
  if [ -n "$NEW_COMMIT" ] && [[ "$NEW_COMMIT" =~ ^[0-9a-fA-F]+$ ]]; then
    sed -i "s/^_commithash=.*/_commithash=${NEW_COMMIT}/" "${PKG_DIR}/PKGBUILD"
  fi
  if [ -n "${NEW_ZADARK:-}" ] && [[ "$NEW_ZADARK" =~ ^[0-9.]+$ ]]; then
    sed -i "s/^_zadarkver=.*/_zadarkver=${NEW_ZADARK}/" "${PKG_DIR}/PKGBUILD"
  fi
  if [ -n "${NEW_RELTAG:-}" ] && [[ "$NEW_RELTAG" =~ ^[0-9A-Za-z._+-]+$ ]]; then
    sed -i "s/^_reltag=.*/_reltag=${NEW_RELTAG}/" "${PKG_DIR}/PKGBUILD"
  fi
  if [ -n "$NEW_KWIN" ] && [[ "$NEW_KWIN" =~ ^[0-9A-Za-z._+:-]+$ ]]; then
    sed -i "s/^_kwinver=.*/_kwinver=${NEW_KWIN}/" "${PKG_DIR}/PKGBUILD"
  fi
fi

# Output results in key=value format
echo "PKG=${PKG}"
echo "CURRENT=${CURRENT}"
echo "LATEST=${LATEST}"
echo "UPDATE_NEEDED=${UPDATE_NEEDED}"
echo "EXTRA_INFO=${EXTRA_INFO}"
