#!/bin/bash
# Disable AppImage runtime desktop integration if any
export DESKTOPINTEGRATION=0

# Enforce desktop file identity mapping
export CHROME_DESKTOP="${CHROME_DESKTOP:-md.obsidian.Obsidian.desktop}"

# If invoked with an Obsidian CLI command (`read`, `base:query`, `vault=<name> ...`),
# pass directly to the bundled obsidian-cli. Flags, obsidian:// URIs and existing
# paths still open the app.
if [[ "$1" =~ ^[a-z][a-z0-9-]*(:[a-z0-9-]+)*(=.*)?$ && ! -e "$1" ]]; then
    exec /opt/Obsidian/obsidian-cli "$@"
fi

XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
USER_FLAGS_FILE="$XDG_CONFIG_HOME/obsidian-flags.conf"
SYSTEM_FLAGS_FILE="/etc/obsidian-flags.conf"

FLAGS=()

# Prefer user configuration in ~/.config/obsidian-flags.conf, fallback to system config /etc/obsidian-flags.conf
if [[ -f "$USER_FLAGS_FILE" ]]; then
    CONFIG_FILE="$USER_FLAGS_FILE"
elif [[ -f "$SYSTEM_FLAGS_FILE" ]]; then
    CONFIG_FILE="$SYSTEM_FLAGS_FILE"
else
    CONFIG_FILE=""
fi

if [[ -n "$CONFIG_FILE" ]]; then
    while IFS= read -r line || [[ -n "$line" ]]; do
        line="$(echo "$line" | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//')"
        [[ -z "$line" || "$line" =~ ^# ]] && continue
        FLAGS+=("$line")
    done < "$CONFIG_FILE"
fi

ALL_ARGS=("${FLAGS[@]}" "$@")

# Check if user specified ozone platform explicitly
HAS_OZONE=false
for arg in "${ALL_ARGS[@]}"; do
    if [[ "$arg" =~ ^--ozone-platform ]]; then
        HAS_OZONE=true
        break
    fi
done

# Native Wayland on every Wayland compositor (Electron's own auto-detection)
DEFAULT_PLATFORM_FLAGS=()
if [[ "$HAS_OZONE" == false && -n "$WAYLAND_DISPLAY" ]]; then
    DEFAULT_PLATFORM_FLAGS+=("--ozone-platform-hint=auto" "--enable-wayland-ime")
fi

# Under X11 (or XWayland), GTK loads modules specified in XSETTINGS (e.g.
# colorreload-gtk-module, window-decorations-gtk-module) on KDE Plasma.
# When Electron unloads GTK via dlclose(), these modules are unmapped from memory while their
# background GIO file monitors and D-Bus callbacks remain registered.
# This causes an immediate SIGSEGV (SEGV_ACCERR) when GIO iterations run on KDE theme switch.
# Pin all installed GTK3 modules into memory via LD_PRELOAD to prevent dlclose() from unmapping them.
for _mod in /usr/lib/gtk-3.0/modules/*.so; do
    if [[ -f "$_mod" ]]; then
        export LD_PRELOAD="${LD_PRELOAD:+${LD_PRELOAD}:}$_mod"
    fi
done

exec /opt/Obsidian/obsidian "${DEFAULT_PLATFORM_FLAGS[@]}" "${ALL_ARGS[@]}"
