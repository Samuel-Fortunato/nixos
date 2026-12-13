{ inputs, ... }:
{
   perSystem = { pkgs, ... }: {
      packages.neovim = import ./_package.nix {
         inherit pkgs;
         inherit (inputs) nix-wrapper-modules;
      };
   };

   flake.modules.homeManager.neovim =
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
               home.packages = [ flakePackages.neovim ];
               home.sessionVariables = {
                  EDITOR = "nvim";
                  VISUAL = "nvim";
               };
            }
            (lib.optionalAttrs (options ? my.yazi) {
               my.yazi.neovim = flakePackages.neovim;
            })
         ];
      };
}
