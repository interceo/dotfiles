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
      theme = "eastwood";
      plugins = [
        "git"
        "docker"
        "sudo"        # двойной ESC добавляет sudo
        "history"
      ];
    };

    shellAliases = {
      ll = "ls -la";
      # пересобрать систему из флейка
      update = "sudo nixos-rebuild switch --flake path:/home/interceo/nixos#nixos";
      # подтянуть свежий nixos-unstable и пересобрать
      upgrade = "sudo nix flake update nixpkgs nixpkgs-codex home-manager --flake path:/home/interceo/nixos && sudo nixos-rebuild switch --flake path:/home/interceo/nixos#nixos";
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
