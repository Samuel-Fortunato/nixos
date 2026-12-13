{ inputs, moduleWithSystem, ... }:
{
   perSystem = { pkgs, ... }: {
      packages.fastfetch = import ./_package.nix {
         inherit pkgs;
         inherit (inputs) nix-wrapper-modules;
      };
   };

   flake.modules.homeManager.fastfetch = moduleWithSystem (
      { self', ... }: {
         home.packages = [ self'.packages.fastfetch ];
      }
   );
}
