{
   inputs,
   config,
   withSystem,
}:
let
   modules = config.flake.modules;
in
{
   name,
   system,
   monitorName,
   systemModule,
   extraModules ? [ ],
   homeModule,
}:
{
   systems = [ system ];

   flake = {
      modules.homeManager.${name} = homeModule;

      nixosConfigurations.${name} = inputs.nixpkgs.lib.nixosSystem {
         inherit system;
         modules = [
            modules.nixos.base
            modules.nixos.nixpkgs
            systemModule
            inputs.minegrub-theme.nixosModules.default
         ]
         ++ extraModules;
      };

      homeConfigurations."samuel@${name}" = withSystem system (
         { pkgs, config, ... }:
         inputs.home-manager.lib.homeManagerConfiguration {
            inherit pkgs;
            modules = [
               modules.homeManager.base
               modules.homeManager.${name}
               { programs.home-manager.enable = true; }
            ];
            extraSpecialArgs = {
               inherit monitorName;
               flakePackages = config.packages;
            };
         }
      );
   };
}
