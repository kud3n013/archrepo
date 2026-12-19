#!/bin/bash
# Launcher for Google Antigravity, installed as /usr/bin/antigravity.
# The real binary is /opt/antigravity/antigravity-app (renamed upstream in 2.42).

# Stop Electron from writing per-user desktop files. The package ships its own.
export DESKTOPINTEGRATION=0

# Electron uses this to match the window to its desktop entry on Wayland, and to
# register the antigravity:// handler against the packaged entry.
export CHROME_DESKTOP="${CHROME_DESKTOP:-antigravity.desktop}"

# Flags: the user file wins over the system file, the same as the other wrappers.
XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
USER_FLAGS_FILE="$XDG_CONFIG_HOME/antigravity-flags.conf"
SYSTEM_FLAGS_FILE="/etc/antigravity-flags.conf"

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

HAS_OZONE=false
for arg in "${FLAGS[@]}" "$@"; do
    if [[ "$arg" == --ozone-platform* ]]; then
        HAS_OZONE=true
        break
    fi
done

# Native Wayland on every Wayland desktop, unless an --ozone-platform flag is set.
PLATFORM_FLAGS=()
USE_X11=false
if [[ "$HAS_OZONE" == true ]]; then
    for arg in "${FLAGS[@]}" "$@"; do
        [[ "$arg" == --ozone-platform=x11 ]] && USE_X11=true
    done
elif [[ -n "$WAYLAND_DISPLAY" || "$XDG_SESSION_TYPE" == wayland ]]; then
    PLATFORM_FLAGS+=("--ozone-platform-hint=auto" "--enable-wayland-ime")
elif [[ -n "$DISPLAY" ]]; then
    USE_X11=true
fi

if [[ "$USE_X11" == true ]]; then
    # Under X11, GTK loads the modules set in XSETTINGS (colorreload-gtk-module,
    # ...). Electron unloads GTK with dlclose(), which unmaps those modules while
    # their GIO monitors and D-Bus callbacks stay registered, and the next GIO
    # callback crashes (SIGSEGV, SEGV_ACCERR). Pin the GTK3 modules into memory so
    # dlclose() cannot unmap them.
    for _mod in /usr/lib/gtk-3.0/modules/*.so; do
        if [[ -f "$_mod" ]]; then
            export LD_PRELOAD="${LD_PRELOAD:+${LD_PRELOAD}:}$_mod"
        fi
    done
fi

exec /opt/antigravity/antigravity-app "${PLATFORM_FLAGS[@]}" "${FLAGS[@]}" "$@"
