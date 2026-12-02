#!/bin/bash
export DESKTOPINTEGRATION=0

# Clean rogue user desktop files
rm -f "$HOME/.local/share/applications/cursor.desktop" \
      "$HOME/.local/share/applications/cursor-url-handler.desktop" 2>/dev/null || true

# Load flags configuration
XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
FLAGS=()
for conf in "/etc/cursor-flags.conf" "$XDG_CONFIG_HOME/cursor-flags.conf"; do
    if [[ -f "$conf" ]]; then
        while IFS= read -r line || [[ -n "$line" ]]; do
            [[ "$line" =~ ^[[:space:]]*# ]] && continue
            [[ -z "${line// }" ]] && continue
            FLAGS+=("$line")
        done < "$conf"
    fi
done

# Detect desktop environment
IS_KDE=false
if [[ "$XDG_CURRENT_DESKTOP" =~ [Kk][Dd][Ee]|plasma|Plasma ]] || [[ "$KDE_FULL_SESSION" == "true" ]]; then
    IS_KDE=true
fi

# Wayland routing
HAS_OZONE=false
for arg in "$@" "${FLAGS[@]}"; do
    [[ "$arg" == --ozone-platform* ]] && HAS_OZONE=true && break
done

DEFAULT_PLATFORM_FLAGS=()
if [[ "$HAS_OZONE" == false && -n "$WAYLAND_DISPLAY" ]]; then
    # Native Wayland on every Wayland compositor
    DEFAULT_PLATFORM_FLAGS+=("--ozone-platform-hint=auto" "--enable-wayland-ime")
fi

# Under X11/XWayland on KDE Plasma, pin GTK3 modules to prevent dlclose() unmapping crashes (SIGSEGV SEGV_ACCERR)
if [[ "$IS_KDE" == true ]]; then
    for _mod in /usr/lib/gtk-3.0/modules/*.so; do
        [[ -f "$_mod" ]] && export LD_PRELOAD="${LD_PRELOAD:+${LD_PRELOAD}:}$_mod"
    done
fi

# `cursor agent` is the terminal agent from the cursor-cli package.
if [[ "${1:-}" == "agent" ]]; then
    if [[ -x /usr/bin/cursor-agent ]]; then
        exec /usr/bin/cursor-agent "$@"
    fi
    echo "cursor-agent is not installed. Install it with: sudo pacman -S cursor-cli" >&2
    exit 1
fi

# Detect CLI-only flags that should avoid injecting Ozone platform flags
IS_CLI_ONLY=false
for arg in "$@"; do
    case "$arg" in
        -h|--help|-v|--version|--status|--list-extensions|--install-extension*|--uninstall-extension*)
            IS_CLI_ONLY=true
            break
            ;;
    esac
done

if [[ "$IS_CLI_ONLY" == true ]]; then
    exec /opt/cursor/bin/cursor "$@"
else
    exec /opt/cursor/bin/cursor "${DEFAULT_PLATFORM_FLAGS[@]}" "${FLAGS[@]}" "$@"
fi
