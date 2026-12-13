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
         options,
         ...
      }:
      {
         config = lib.mkMerge [
            {
               home.packages = [ flakePackages.kitty ];
            }
            (lib.optionalAttrs (options ? my.yazi) {
               my.yazi.kitty = flakePackages.kitty;
            })
         ];
      };
}
