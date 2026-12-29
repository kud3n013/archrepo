#!/bin/bash
# Keep the existing chatgpt-flags.conf format, one argument per line.
config="${XDG_CONFIG_HOME:-$HOME/.config}/chatgpt-flags.conf"
[[ -r $config ]] || config=/etc/chatgpt-flags.conf
flags=()
if [[ -r $config ]]; then
    while IFS= read -r flag || [[ -n $flag ]]; do
        flag="${flag#"${flag%%[![:space:]]*}"}"
        flag="${flag%"${flag##*[![:space:]]}"}"
        [[ -z $flag || $flag == '#'* ]] || flags+=("$flag")
    done < "$config"
fi
if [[ -n $WAYLAND_DISPLAY && " ${flags[*]} $* " != *" --ozone-platform="* ]]; then
    flags+=(--ozone-platform=wayland)
fi
export CHROME_DESKTOP=chatgpt.desktop
exec /usr/lib/chatgpt/ChatGPT "${flags[@]}" "$@"
