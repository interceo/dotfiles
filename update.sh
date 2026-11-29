#!/usr/bin/env bash
set -euo pipefail

repo_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
config_dir=${XDG_CONFIG_HOME:-"$HOME/.config"}
nixos_dir=${NIXOS_CONFIG_DIR:-"$HOME/nixos"}
cd "$repo_dir"

copy_file() {
    local source=$1 destination=$2
    mkdir -p -- "${destination%/*}"
    cp -fL -- "$source" "$destination"
}

# Only export known files from the active flake.
mapfile -t nix_files <<'FILES'
flake.nix
flake.lock
hosts/nixos/default.nix
hosts/nixos/hardware-configuration.nix
hosts/nixos/home.nix
hosts/nixos/hyprland.lua
hosts/nixos/kitty.conf
hosts/nixos/selected-projects.nix
portable/desktop/hypr/default.nix
portable/desktop/hypr/hyprland-initial-csd.patch
portable/desktop/hypr/hyprland-noscreenshare.patch
portable/desktop/hypr/hyprland-scratch.patch
portable/desktop/hypr/hyprlock-background-shader.patch
portable/desktop/hypr/hyprlock-video.patch
portable/desktop/hypr/hyprlock.conf
portable/desktop/hypr/lockscreen-twilight.frag
portable/desktop/hypr/portable.lua
portable/desktop/hypr/yamusic.lua
portable/desktop/kitty-herdr.conf
portable/desktop/shitty.toml
portable/desktop/swaync/compact-notifications.patch
portable/desktop/swaync/config.json
portable/desktop/swaync/focus-notification.py
portable/desktop/swaync/package.nix
portable/home.nix
portable/modules/desktop-priorities.nix
portable/packages/screen-record-toggle/default.nix
portable/packages/shitty/background-opacity.patch
portable/packages/shitty/kitty-graphics.patch
portable/packages/yamusic/default.nix
FILES

desktop_files=(
    alacritty/alacritty.toml
    btop/btop.conf
    fastfetch/config.jsonc
    fastfetch/nix-packages.zsh
    herdr/scripts/go-or-create.py
    htop/htoprc
    hypr/daily.lua
    hypr/hypridle.conf
    kitty/current-theme.conf
    kitty/kitty.conf
    rofi/bin/powermenu
    rofi/config/confirm.rasi
    swaync/LICENSE.dracula
    swaync/style.css
    waybar/notification.css
    zsh/personal.zsh
)
for file in "${desktop_files[@]}" herdr/config.toml waybar/notification.json; do
    nix_files+=("portable/dotfiles/$file")
done
for file in "${nix_files[@]}"; do
    if [[ ! -f "$nixos_dir/$file" ]]; then
        printf 'Missing NixOS source file %s\n' "$nixos_dir/$file" >&2
        exit 1
    fi
done
for file in "${nix_files[@]}"; do
    copy_file "$nixos_dir/$file" "nix/$file"
done

for file in "${desktop_files[@]}"; do
    source="$config_dir/$file"
    if [[ ! -f "$source" ]]; then
        source="nix/portable/dotfiles/$file"
    elif ! cmp -s "$source" "nix/portable/dotfiles/$file"; then
        copy_file "$source" "nix/portable/dotfiles/$file"
    fi
    copy_file "$source" ".config/$file"
done

# Keep settings and shared commands. Bindings for local plugins live in
# the marked block in the working config.
herdr_source="$config_dir/herdr/config.toml"
if [[ -f "$herdr_source" ]]; then
    sed '/^# BEGIN Triumph reaction links$/,/^# END Triumph reaction links$/d' "$herdr_source" \
        | sed -z 's/\n\n*$/\n/' \
        > nix/portable/dotfiles/herdr/config.toml
fi
copy_file nix/portable/dotfiles/herdr/config.toml .config/herdr/config.toml

for file in hypr/hyprpaper.conf hypr/scripts/monitor-mode.sh hypr/scripts/screenshot-all.sh \
    kitty/colors.conf kitty/scroll_mark.py kitty/search.py kitty/statusbar.py \
    mimeapps.list wallpapers/fastfetch.png waybar/config.jsonc waybar/style.css; do
    if [[ -f "$config_dir/$file" ]]; then
        copy_file "$config_dir/$file" ".config/$file"
    fi
done

# Keep the host copies in sync with the user-editable entry points.
if [[ -f "$config_dir/hypr/hyprland.lua" ]]; then
    sed 's/[[:blank:]]\+$//' "$config_dir/hypr/hyprland.lua" > .config/hypr/hyprland.lua
    copy_file .config/hypr/hyprland.lua nix/hosts/nixos/hyprland.lua
fi
copy_file .config/kitty/kitty.conf nix/hosts/nixos/kitty.conf
copy_file nix/portable/desktop/shitty.toml .config/shitty/shitty.toml
copy_file nix/portable/desktop/kitty-herdr.conf .config/kitty/portable-herdr.conf
copy_file nix/portable/desktop/hypr/portable.lua .config/hypr/portable.lua
copy_file nix/portable/desktop/hypr/yamusic.lua .config/hypr/yamusic.lua
