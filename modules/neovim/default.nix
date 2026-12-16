{ inputs, moduleWithSystem, ... }:
{
   perSystem = { pkgs, ... }: {
      packages.neovim = import ./_package.nix {
         inherit pkgs;
         inherit (inputs) nix-wrapper-modules vimtex;
      };
   };

   flake.modules.homeManager.neovim = moduleWithSystem (
      { self', ... }:
      {
         lib,
         options,
         ...
      }:
      {
         config = lib.mkMerge [
            {
               home.packages = [ self'.packages.neovim ];
               home.sessionVariables = {
                  EDITOR = "nvim";
                  VISUAL = "nvim";
               };
            }
            (lib.optionalAttrs (options ? my.yazi) {
               my.yazi.neovim = self'.packages.neovim;
            })
         ];
      }
   );
}
