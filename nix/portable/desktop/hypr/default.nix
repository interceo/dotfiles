{ inputs, pkgs, ... }:
let
  # Keep the package recipe and its ABI dependencies pinned as well as the source.
  hyprPkgs = import inputs.nixpkgs-hyprland {
    system = pkgs.stdenv.hostPlatform.system;
    config.allowUnfree = true;
  };
in {
  programs.hyprland = {
    enable = true;
    package = hyprPkgs.hyprland.overrideAttrs (old: {
      src = hyprPkgs.fetchFromGitHub {
        owner = "hyprwm";
        repo = "Hyprland";
        rev = "11cbc6c577b84ffb1edf4df3fc5b6128c3ae6947";
        hash = "sha256-kzhNQmKtX7lH69fQTNYZckZgV35ZK3rs25/2W7FGlbQ=";
      };
      patches = (old.patches or [ ]) ++ [
        ./hyprland-noscreenshare.patch
        ./hyprland-scratch.patch
        ./hyprland-initial-csd.patch
        ./hyprland-remote-scene.patch
      ];
    });
    portalPackage = hyprPkgs.xdg-desktop-portal-hyprland;
  };
  programs.hyprlock = {
    enable = true;
    package = hyprPkgs.hyprlock.overrideAttrs (old: {
      # Official v0.9.7 source; update this revision and the local patch together.
      src = hyprPkgs.fetchFromGitHub {
        owner = "hyprwm";
        repo = "hyprlock";
        rev = "74efcdc96ee6d08480815064dab5112e0101eb1a";
        hash = "sha256-P8pBEk0fKsYlWfYe/Qrt1ovGa5fPSFlqRPn2D3nMV6w=";
      };
      patches = (old.patches or [ ]) ++ [ ./hyprlock-video.patch ./hyprlock-background-shader.patch ];
      buildInputs = (old.buildInputs or [ ]) ++ [ hyprPkgs.mpv-unwrapped ];
      cmakeFlags = (old.cmakeFlags or [ ]) ++ [ "-DHYPRLOCK_WITH_MPV=ON" ];
    });
  };
}
