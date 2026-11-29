 {
   description = "interceo NixOS (rolling)";

   inputs = {
     nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

     nixpkgs-codex.url = "github:NixOS/nixpkgs/nixos-unstable";

     # Throne закреплён на 1.0.13 (та же ревизия, что была в поколении 55).
     # В 1.2.2 сломан Xray-VLESS: TCP до сервера поднимается, но REALITY
     # не проходит и трафик не идёт. См. апстрим 1.2.4 "Fix Xray config
     # issues on Linux in Tun mode" — тогда можно будет снять пин.
     nixpkgs-throne.url = "github:NixOS/nixpkgs/c3eea5b2156db11c7eeeada3dc737711255b253e";

     # DaVinci Resolve Studio закреплён на 21.1 (тот же rev, что и nixpkgs на момент пина).
     # Обновление тянет несколько ГБ через API Blackmagic и меняет версию scripting API,
     # под которую пишется утилита и MCP. Снимать пин вручную и осознанно.
     nixpkgs-davinci.url = "github:NixOS/nixpkgs/e158d9ed9b51c98974c5e66e1ba1c9e0255fecaa";

     # Update this ABI and the compositor / lock patches together.
     nixpkgs-hyprland.url = "github:NixOS/nixpkgs/d4f25a3e562008648d45bcf2d70bcc7422cad84e";
     shitty = {
       url = "git+file:///home/interceo/project/shitty?ref=HEAD";
       inputs.nixpkgs.follows = "nixpkgs";
     };

     yamusic-src = {
       url = "git+file:///home/interceo/project/yamusic?ref=HEAD";
       flake = false;
     };

     home-manager = {
       url = "github:nix-community/home-manager";
       inputs.nixpkgs.follows = "nixpkgs";
     };
   };

   outputs = inputs@{ self, nixpkgs, nixpkgs-throne, nixpkgs-davinci, home-manager, nixpkgs-codex, ... }:
   let
     system = "x86_64-linux";
     pkgs = import nixpkgs { inherit system; };
     shitty = inputs.shitty.packages.${system}.default.overrideAttrs (old: {
       patches = (old.patches or [ ]) ++ [
         ./portable/packages/shitty/background-opacity.patch
         ./portable/packages/shitty/kitty-graphics.patch
       ];
       buildInputs = (old.buildInputs or [ ]) ++ [ pkgs.libpng pkgs.zlib ];
     });
     yamusic = pkgs.callPackage ./portable/packages/yamusic { source = inputs.yamusic-src; };
     yamusicTerminal = pkgs.writeShellScriptBin "yamusic-terminal" ''
       exec ${shitty}/bin/st \
         -title yamusic -titleFallback none -e ${yamusic}/bin/yamusic "$@"
     '';
   in {
     packages.${system} = { inherit shitty yamusic; yamusic-terminal = yamusicTerminal; };

     nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
       system = "x86_64-linux";

       # Пинованный nixpkgs для davinci — оверлей живёт в configuration.nix
       specialArgs = { inherit inputs nixpkgs-davinci; };

       modules = [
         ./hosts/nixos
         ./portable/desktop/hypr
         ./portable/modules/desktop-priorities.nix
         { fonts.packages = [ pkgs.nerd-fonts.iosevka-term ]; }

         { nixpkgs.overlays = [
    		(final: prev: {
      			codex = nixpkgs-codex.legacyPackages.${prev.stdenv.hostPlatform.system}.codex;
    	  	})
  	 ]; }

         # Откат Throne на 1.0.13. Нужен и пакет, и модуль: в 1.0.13 ядро
         # называется Core, а модуль из 26.11 ищет share/throne/ThroneCore.
         {
           disabledModules = [ "programs/throne.nix" ];
           imports = [ "${nixpkgs-throne}/nixos/modules/programs/throne.nix" ];
           programs.throne.package = nixpkgs-throne.legacyPackages."x86_64-linux".throne;
         }

         home-manager.nixosModules.home-manager
         {
           home-manager.useGlobalPkgs = true;
           home-manager.useUserPackages = true;
           home-manager.backupFileExtension = "hm-bak";
           home-manager.extraSpecialArgs = { inherit inputs shitty; };
           home-manager.users.interceo.imports = [
             ./hosts/nixos/home.nix
             ./hosts/nixos/selected-projects.nix
             ./portable/home.nix
           ];
         }

         # Чтобы `nix shell nixpkgs#foo`, `nix-shell -p` и <nixpkgs>
         # использовали тот же пин, что и система — каналы больше не нужны
         {
           nix.registry.nixpkgs.flake = nixpkgs;
           nix.nixPath = [ "nixpkgs=${nixpkgs}" ];
         }
       ];
     };
   };
 }
