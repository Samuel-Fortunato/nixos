{ inputs, moduleWithSystem, ... }:
{
   perSystem = { pkgs, ... }: {
      packages.kitty = import ./_package.nix {
         inherit pkgs;
         inherit (inputs) nix-wrapper-modules;
      };
   };

   flake.modules.homeManager.kitty = moduleWithSystem (
      { self', ... }:
      {
         lib,
         options,
         ...
      }:
      {
         config = lib.mkMerge [
            {
               home.packages = [ self'.packages.kitty ];
            }
            (lib.optionalAttrs (options ? my.yazi) {
               my.yazi.kitty = self'.packages.kitty;
            })
         ];
      }
   );
}
