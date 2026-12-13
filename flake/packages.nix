{ inputs, ... }:
{
   perSystem = { config, pkgs, system, ... }: {
      _module.args.pkgs = import inputs.nixpkgs {
         inherit system;
         config.allowUnfree = true;
      };

      packages = {
         fastfetch = import ../modules/home/fastfetch/package.nix {
            inherit pkgs;
            inherit (inputs) nix-wrapper-modules;
         };
         kitty = import ../modules/home/kitty/package.nix {
            inherit pkgs;
            inherit (inputs) nix-wrapper-modules;
         };
         neovim = import ../modules/home/neovim/package.nix {
            inherit pkgs;
            inherit (inputs) nix-wrapper-modules;
         };
         fzf-yazi = pkgs.callPackage ../modules/home/fzf/package.nix { inherit pkgs; };
         yazi = import ../modules/home/yazi/package.nix {
            inherit pkgs;
            inherit (config.packages) neovim kitty;
            xdg = pkgs.xdg-utils;
            markdown = true;
            fzf = config.packages.fzf-yazi;
         };
         yazi-cli = import ../modules/home/yazi/package.nix {
            inherit pkgs;
            inherit (config.packages) neovim;
            fzf = config.packages.fzf-yazi;
         };
      };
   };
}
