#!/usr/bin/env bash
set -euo pipefail

repo_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
config_dir=${XDG_CONFIG_HOME:-"$HOME/.config"}
nixos_dir=${NIXOS_CONFIG_DIR:-/etc/nixos}
cd "$repo_dir"

# Missing applications retain their archived configuration.
for app in alacritty btop cwm fastfetch hypr i3 i3status kitty picom polybar rofi sway wallpapers waybar; do
    if [[ -d "$config_dir/$app" ]]; then
        mkdir -p ".config/$app"
        rsync -rLt --perms --delete --delete-excluded \
            --exclude='*.bak' --exclude='*.pre-*' --exclude='*.save' \
            --exclude='__pycache__/' --exclude='*.pyc' \
            "$config_dir/$app/" ".config/$app/"
    fi
done

if [[ -f "$config_dir/htop/htoprc" ]]; then
    mkdir -p .config/htop
    cp -L "$config_dir/htop/htoprc" .config/htop/htoprc
fi
if [[ -f "$config_dir/mimeapps.list" ]]; then
    cp -L "$config_dir/mimeapps.list" .config/mimeapps.list
fi

if [[ -f "$nixos_dir/flake.nix" ]]; then
    mkdir -p nix
    for file in flake.nix flake.lock home.nix hardware-configuration.nix hyprland-noscreenshare.patch hyprland-scratch.patch; do
        cp -L "$nixos_dir/$file" "nix/$file"
    done
    # Redact before writing: the original contains inline SMB credentials.
    python3 - "$nixos_dir/configuration.nix" nix/configuration.nix <<'PYTHON'
import pathlib
import re
import sys

source = pathlib.Path(sys.argv[1]).read_text()
source = re.sub(
    r"  environment\.etc\.\"smb-credentials\"\.text = ''\s.*?'';\n",
    '  # Create /etc/smb-credentials separately (root:root, mode 0600).\n'
    '  # Credentials must stay outside this repository and the Nix store.\n',
    source,
    flags=re.S,
)
if re.search(r'(?im)^\s*(?:password|passwd|token|secret)\s*=', source):
    raise SystemExit('Refusing to export configuration.nix: review inline secrets first')
pathlib.Path(sys.argv[2]).write_text(source)
PYTHON
fi
