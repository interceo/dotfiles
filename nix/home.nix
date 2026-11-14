{ config, pkgs, lib, ... }:

{
  home = {
    username = "interceo";
    homeDirectory = "/home/interceo";
    stateVersion = "26.05";
  };

  programs.zsh = {
    enable = true;

    oh-my-zsh = {
      enable = true;
      theme = "agnoster";  # или robbyrussell, powerlevel10k и т.д.
      plugins = [
        "git"
        "docker"
        "sudo"        # двойной ESC добавляет sudo
        "history"
        "direnv"
        "z"           # быстрая навигация по директориям
      ];
    };

    shellAliases = {
      ll = "ls -la";
      # пересобрать систему из флейка
      update = "sudo nixos-rebuild switch --flake /etc/nixos#nixos";
      # подтянуть свежий nixos-unstable и пересобрать
      upgrade = "sudo nix flake update --flake /etc/nixos && sudo nixos-rebuild switch --flake /etc/nixos#nixos";
    };

    # бывш. initExtra; mkOrder 1000 = прежняя позиция, после compinit
    initContent = lib.mkOrder 1000 ''
#      fastfetch
    '';
  };

  home.packages = [
    pkgs.gnupg
    pkgs.ddcutil
    pkgs.vesktop
    pkgs.zoom-us
    pkgs.codex
    pkgs.libreoffice
    pkgs.vlc
    pkgs.kitty
    pkgs.ffmpegthumbnailer
    pkgs.nemo
    pkgs.feh
    pkgs.hyprpaper
    pkgs.hyprshot
    pkgs.waybar
    pkgs.rofi
#    pkgs.throne
    pkgs.protonup-qt
    pkgs.monero-cli
    pkgs.monero-gui
    pkgs.telegram-desktop
    pkgs.discord
    pkgs.vscode
    pkgs.qbittorrent
    pkgs.tor-browser
    pkgs.obs-studio
    pkgs.ghidra
    pkgs.claude-code
    pkgs.vbindiff
    pkgs.deadlock-mod-manager
    pkgs.gamescope
#    pkgs.steam
  ];
}
