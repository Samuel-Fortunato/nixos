{ inputs, ... }:
{
   perSystem = { pkgs, ... }: {
      packages.fastfetch = import ./package.nix {
         inherit pkgs;
         inherit (inputs) nix-wrapper-modules;
      };
   };

   flake.modules.homeManager.fastfetch =
      {
         config,
         lib,
         flakePackages,
         ...
      }:
      {
         home.packages = [ flakePackages.fastfetch ];
      };
}
