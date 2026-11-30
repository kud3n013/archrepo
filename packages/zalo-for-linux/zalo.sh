#!/bin/bash
# Launcher for Zalo, installed as /usr/bin/zalo.
# The real binary is /opt/zalo-for-linux/zalo, run against the system libraries.

# Stop the launcher from writing per-user desktop files (see zalo-for-linux.install).
export DESKTOPINTEGRATION=0

# Electron uses this to match the window to its desktop entry.
export CHROME_DESKTOP="${CHROME_DESKTOP:-zalo.desktop}"

# Flags: the user file wins over the system file, the same as the other wrappers.
XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
USER_FLAGS_FILE="$XDG_CONFIG_HOME/zalo-flags.conf"
SYSTEM_FLAGS_FILE="/etc/zalo-flags.conf"

if [[ -f "$USER_FLAGS_FILE" ]]; then
    CONFIG_FILE="$USER_FLAGS_FILE"
elif [[ -f "$SYSTEM_FLAGS_FILE" ]]; then
    CONFIG_FILE="$SYSTEM_FLAGS_FILE"
else
    CONFIG_FILE=""
fi

FLAGS=()
if [[ -n "$CONFIG_FILE" ]]; then
    while IFS= read -r line || [[ -n "$line" ]]; do
        # Trim surrounding whitespace: Chromium ignores a switch with a leading space.
        line="${line#"${line%%[![:space:]]*}"}"
        line="${line%"${line##*[![:space:]]}"}"
        [[ -z "$line" || "$line" == \#* ]] && continue
        FLAGS+=("$line")
    done < "$CONFIG_FILE"
fi

# An explicit --ozone-platform* flag, from the flags file or the command line, wins.
OZONE=""
for arg in "${FLAGS[@]}" "$@"; do
    if [[ "$arg" == --ozone-platform* ]]; then
        OZONE="$arg"
        break
    fi
done

# Zalo bundles Electron 43 and draws its own title bar (Window Controls Overlay),
# so every Wayland session runs it on native Wayland.
PLATFORM_FLAGS=()
if [[ -z "$OZONE" && ( -n "$WAYLAND_DISPLAY" || "$XDG_SESSION_TYPE" == wayland ) ]]; then
    PLATFORM_FLAGS+=("--ozone-platform-hint=auto" "--enable-wayland-ime")
fi

# No GTK module pin, unlike the claude-desktop and obsidian launchers. Their Electron
# loads GTK with dlopen() and unloads it with dlclose(), which unmaps the XSETTINGS
# GTK modules under live callbacks. Zalo's Electron links libgtk-3 directly and never
# unloads it (the PKGBUILD checks this).

exec /opt/zalo-for-linux/zalo "${PLATFORM_FLAGS[@]}" "${FLAGS[@]}" "$@"
