{ config, inputs, ... }:
let
   modules = config.flake.modules;
in
{
   systems = [ "x86_64-linux" ];

   flake.nixosConfigurations.nixos-live = inputs.nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
         modules.nixos.base
         modules.nixos.nixpkgs
         modules.nixos.desktop
         inputs.minegrub-theme.nixosModules.default
         inputs.home-manager.nixosModules.home-manager
         ./_system.nix
         {
            home-manager = {
               useGlobalPkgs = true;
               extraSpecialArgs.monitorName = "";
               users.samuel.imports = [
                  modules.homeManager.base
                  modules.homeManager.common
                  modules.homeManager.desktop
                  modules.homeManager.calculator
                  modules.homeManager.loupe
                  modules.homeManager.megacmd
                  ./_home.nix
               ];
            };
         }
      ];
   };
}
