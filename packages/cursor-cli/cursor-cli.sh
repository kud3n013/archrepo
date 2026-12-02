#!/bin/bash
# pacman owns this install. The CLI's own updater would write under
# ~/.local/share/cursor-agent, which this package does not use.
exec /opt/cursor-cli/cursor-agent --disable-auto-update "$@"
