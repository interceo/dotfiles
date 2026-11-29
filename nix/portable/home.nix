{ config, lib, pkgs, shitty, ... }:
let
  notificationCenter = pkgs.callPackage ./desktop/swaync/package.nix { };
  focusNotification = pkgs.writeScript "focus-notification" (builtins.replaceStrings
    [ "@python@" ]
    [ "${pkgs.python3}/bin/python3" ]
    (builtins.readFile ./desktop/swaync/focus-notification.py));
in {
  home.packages = with pkgs; [
    notificationCenter libnotify
    (callPackage ./packages/screen-record-toggle { })
    shitty
    maple-mono.truetype herdr
    ripgrep fd fzf bat eza zoxide jq yq-go tealdeer delta lazygit
  ];

  gtk = {
    enable = true;
    theme.name = "Adwaita-dark";
    theme.package = pkgs.gnome-themes-extra;
    colorScheme = "dark";
    gtk3.extraConfig.gtk-application-prefer-dark-theme = true;
    gtk4.extraConfig.gtk-application-prefer-dark-theme = true;
  };

  dconf.settings."org/gnome/desktop/interface" = {
    color-scheme = "prefer-dark";
    gtk-theme = "Adwaita-dark";
  };
  dconf.settings."org/nemo/preferences" = {
    swap-trash-delete = false;
    confirm-trash = true;
  };
  home.file.".gnome2/accels/nemo".text = ''
    (gtk_accel_path "<Actions>/DirViewActions/Trash" "Delete")
    (gtk_accel_path "<Actions>/DirViewActions/Delete" "<Shift>Delete")
  '';

  programs.zsh.initContent = lib.mkAfter ''
    source "${config.xdg.configHome}/zsh/personal.zsh"
  '';

  xdg.configFile = {
    "shitty/shitty.toml".source = ./desktop/shitty.toml;
    "hypr/portable.lua".source = ./desktop/hypr/portable.lua;
    "hypr/hyprlock.conf".source = ./desktop/hypr/hyprlock.conf;
    "hypr/shaders/lockscreen-twilight.frag".source = ./desktop/hypr/lockscreen-twilight.frag;
    "kitty/portable-herdr.conf".source = ./desktop/kitty-herdr.conf;
    "zsh/personal.zsh".source = ./dotfiles/zsh/personal.zsh;
    "systemd/user/swaync.service".source = "${notificationCenter}/share/systemd/user/swaync.service";
    "swaync/config.json".source = pkgs.replaceVars ./desktop/swaync/config.json {
      inherit focusNotification;
    };
  };

  xdg.dataFile."nemo/actions/open-vscode.nemo_action".text = ''
    [Nemo Action]
    Name=Open in VS Code
    Name[ru]=Открыть в VS Code
    Exec=${pkgs.vscode}/bin/code -- %F
    Icon-Name=visual-studio-code
    Selection=notnone
    Extensions=any;
    Quote=double
  '';
  xdg.dataFile."nemo/actions/open-folder-vscode.nemo_action".text = ''
    [Nemo Action]
    Name=Open this folder in VS Code
    Name[ru]=Открыть эту папку в VS Code
    Exec=${pkgs.vscode}/bin/code -- %P
    Icon-Name=visual-studio-code
    Selection=none
    Extensions=any;
    Quote=double
  '';
  xdg.dataFile."nemo/actions/open-vlc.nemo_action".text = ''
    [Nemo Action]
    Name=Play in VLC
    Name[ru]=Воспроизвести в VLC
    Exec=${pkgs.vlc}/bin/vlc -- %F
    Icon-Name=vlc
    Selection=notnone
    Extensions=mp4;mkv;webm;mov;m4v;avi;mpeg;mpg;ts;mp3;flac;ogg;opus;wav;m4a;aac;
    Quote=double
  '';
}
