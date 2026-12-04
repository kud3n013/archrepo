#!/bin/sh
# Launcher for Proton Pass CLI (pass-cli), kud3n013/archrepo
#
# Settings, highest priority first: the environment,
# ${XDG_CONFIG_HOME:-~/.config}/proton-pass-cli.conf, /etc/proton-pass-cli.conf.

_env_keyring=${PROTON_PASS_LINUX_KEYRING-}

# Every variable a config file sets is exported to pass-cli.
set -a
for _conf in /etc/proton-pass-cli.conf "${XDG_CONFIG_HOME:-$HOME/.config}/proton-pass-cli.conf"; do
    [ -r "$_conf" ] && . "$_conf"
done
set +a

[ -n "$_env_keyring" ] && PROTON_PASS_LINUX_KEYRING=$_env_keyring

# pass-cli keeps its session key in the kernel keyring by default, which is
# cleared on reboot and logs you out. When a Secret Service (GNOME Keyring,
# KWallet, KeePassXC...) is running or can be started on the session bus, use
# it instead so the session survives reboots.
if [ -z "${PROTON_PASS_LINUX_KEYRING-}" ] && [ -n "${DBUS_SESSION_BUS_ADDRESS-}" ]; then
    if busctl --user status org.freedesktop.secrets >/dev/null 2>&1 ||
       busctl --user call org.freedesktop.DBus /org/freedesktop/DBus org.freedesktop.DBus ListActivatableNames 2>/dev/null |
           grep -q '"org.freedesktop.secrets"'; then
        export PROTON_PASS_LINUX_KEYRING=dbus
    fi
fi

# pacman updates the package; `pass-cli update` cannot replace a file in /usr.
: "${PROTON_PASS_NO_UPDATE_CHECK=1}"
export PROTON_PASS_NO_UPDATE_CHECK

unset _env_keyring _conf
exec "${PASS_CLI_BIN:-/usr/lib/proton-pass-cli/pass-cli}" "$@"
