#!/bin/sh
# pacman owns this install. Upstream's upgrade re-runs install.sh and
# overwrites the directory the executable lives in, which would replace
# the pacman-managed binary. "update" and "--upgrade" are the same command.
case "${1:-}" in
    upgrade|update|--upgrade)
        echo "$(basename "$0") is installed with pacman. Update it with: sudo pacman -Syu antigravity-swap" >&2
        exit 0
        ;;
esac

exec /usr/lib/antigravity-swap/aswap "$@"
