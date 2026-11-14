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

     home-manager = {
       url = "github:nix-community/home-manager";
       inputs.nixpkgs.follows = "nixpkgs";
     };
   };

   outputs = { self, nixpkgs, nixpkgs-throne, nixpkgs-davinci, home-manager, nixpkgs-codex, ... }: {
     nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
       system = "x86_64-linux";

       # Пинованный nixpkgs для davinci — оверлей живёт в configuration.nix
       specialArgs = { inherit nixpkgs-davinci; };

       modules = [
         ./configuration.nix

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
           home-manager.users.interceo = import ./home.nix;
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
