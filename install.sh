#!/usr/bin/env sh
# Installs the scripts to ~/.local/bin and the DMS widget plugin to ~/.config/dms/plugins.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
bin="${XDG_BIN_HOME:-$HOME/.local/bin}"
plugins="${XDG_CONFIG_HOME:-$HOME/.config}/dms/plugins"
mkdir -p "$bin" "$plugins"
install -m 755 "$here/bin/chatgpt-dictate" "$here/bin/chatgpt-dictate-eq" "$bin/"
cp -r "$here/dms-plugin/chatgptDictation" "$plugins/"
echo "Installed to $bin and $plugins/chatgptDictation."
echo "Add the keybinding from niri/binds.kdl to your niri config."
