#!/bin/sh
# pacman owns this install. `agy-swap update` downloads a release binary and
# replaces the copy on PATH. The daily version check only notifies; leave it
# off unless it was already set.
export AGY_SWAP_NO_UPDATE_CHECK="${AGY_SWAP_NO_UPDATE_CHECK:-true}"

case "${1:-}" in
    update)
        echo "agy-swap is installed with pacman. Update it with: sudo pacman -Syu agy-swap" >&2
        exit 0
        ;;
esac

exec /usr/lib/agy-swap/agy-swap "$@"
