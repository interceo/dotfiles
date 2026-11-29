{ config, inputs, lib, pkgs, ... }:
let
  packages = inputs.self.packages.${pkgs.stdenv.hostPlatform.system};
in {
  home.packages = [ packages.yamusic ];
  home.sessionPath = [ "${config.home.homeDirectory}/.local/bin" ];
  home.file.".local/bin/yamusic".source = "${packages.yamusic}/bin/yamusic";
  home.file.".local/bin/yamusic-terminal".source = "${packages.yamusic-terminal}/bin/yamusic-terminal";
  xdg.configFile."hypr/yamusic.lua".source = ../../portable/desktop/hypr/yamusic.lua;
  xdg.configFile."hypr/hyprlock.conf".source = lib.mkForce
    (config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/project/hyprlock-layout15/hyprlock.conf");
}
