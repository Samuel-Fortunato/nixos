{ inputs, ... }:
{
   perSystem = { pkgs, ... }: {
      packages.kitty = import ./package.nix {
         inherit pkgs;
         inherit (inputs) nix-wrapper-modules;
      };
   };

   flake.modules.homeManager.kitty =
      {
         config,
         lib,
         flakePackages,
         ...
      }:
      {
         options.my.modules.kitty.enable = lib.mkEnableOption "Kitty terminal";

         config = lib.mkIf config.my.modules.kitty.enable {
            home.packages = [ flakePackages.kitty ];
         };
      };
}
