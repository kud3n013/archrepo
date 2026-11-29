#!/bin/bash
# Launcher for AB Download Manager.
#
# Reads ~/.config/ab-download-manager-flags.conf, falling back to
# /etc/ab-download-manager-flags.conf. KEY=VALUE lines are exported unless the
# variable is already set in the environment, so a one-off
# `SKIKO_RENDER_API=OPENGL ab-download-manager` still wins. Other lines are
# passed to the app as arguments.

XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
USER_FLAGS_FILE="$XDG_CONFIG_HOME/ab-download-manager-flags.conf"
SYSTEM_FLAGS_FILE="/etc/ab-download-manager-flags.conf"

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
        line="${line#"${line%%[![:space:]]*}"}"
        line="${line%"${line##*[![:space:]]}"}"
        [[ -z "$line" || "$line" == \#* ]] && continue
        if [[ "$line" =~ ^([A-Za-z_][A-Za-z0-9_]*)=(.*)$ ]]; then
            [[ -v "${BASH_REMATCH[1]}" ]] || export "${BASH_REMATCH[1]}=${BASH_REMATCH[2]}"
        else
            FLAGS+=("$line")
        fi
    done < "$CONFIG_FILE"
fi

# Skia's OpenGL backend draws a black window on many Wayland/XWayland and
# NVIDIA setups; software rendering works everywhere. Kept as a fallback for
# a user flags file that does not set it.
export SKIKO_RENDER_API="${SKIKO_RENDER_API:-SOFTWARE}"

# HiDPI. The app runs on XWayland, where Java only scales by whole numbers:
# J2D_UISCALE or GDK_SCALE, else GNOME's scaling-factor, else Xft.dpi
# rounded. A 1.6x display so renders at 1x or 2x depending on the desktop.
# The app has its own UI scale setting that multiplies Java's scale, so pin
# Java to 1x (unless J2D_UISCALE or GDK_SCALE is set) and seed the setting
# from ABDM_UI_SCALE, or else Xft.dpi / 96, divided by Java's scale.
# Only an unset (null) setting is seeded; a value picked in Settings stays.
_seed_ui_scale() {
    local settings="$HOME/.abdm/config/appSettings.json" target java_scale scale
    if [[ -n "$ABDM_UI_SCALE" ]]; then
        target="$ABDM_UI_SCALE"
    elif command -v xrdb >/dev/null 2>&1; then
        target=$(xrdb -query 2>/dev/null | awk '$1 == "Xft.dpi:" { print $2 / 96; exit }')
    fi
    [[ "$target" =~ ^[0-9]+(\.[0-9]+)?$ ]] || return
    [[ -n "$J2D_UISCALE" || -n "$GDK_SCALE" ]] || export J2D_UISCALE=1
    java_scale="${J2D_UISCALE:-$GDK_SCALE}"
    java_scale="${java_scale%%.*}"
    [[ "$java_scale" =~ ^[1-9][0-9]*$ ]] || java_scale=1
    scale=$(awk -v t="$target" -v j="$java_scale" 'BEGIN {
        v = t / j; if (v < 0.5 || v > 4) exit
        s = sprintf("%.2f", v); sub(/0+$/, "", s); sub(/\.$/, "", s); print s }')
    [[ -n "$scale" && "$scale" != 1 ]] || return
    if [[ ! -e "$settings" ]]; then
        mkdir -p "${settings%/*}" && printf '{\n    "uiScale": %s\n}\n' "$scale" > "$settings"
    elif grep -q '"uiScale": *null' "$settings"; then
        sed -i "s/\"uiScale\": *null/\"uiScale\": $scale/" "$settings"
    fi
}
_seed_ui_scale

exec /opt/ab-download-manager/bin/ABDownloadManager "${FLAGS[@]}" "$@"
