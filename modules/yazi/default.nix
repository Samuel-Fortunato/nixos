{ moduleWithSystem, ... }:
{
   perSystem = { config, pkgs, ... }: {
      packages.yazi = import ./_package.nix {
         inherit pkgs;
         inherit (config.packages) neovim kitty;
         xdg = pkgs.xdg-utils;
         markdown = true;
         fzf = config.packages.fzf-yazi;
      };
      packages.yazi-cli = import ./_package.nix {
         inherit pkgs;
         inherit (config.packages) neovim;
         fzf = config.packages.fzf-yazi;
      };
   };

   flake.modules.homeManager.yazi = moduleWithSystem (
      { self', ... }:
      {
         config,
         lib,
         pkgs,
         ...
      }:
      {
         options.my.yazi =
            let
               packageOption =
                  description:
                  lib.mkOption {
                     type = lib.types.nullOr lib.types.package;
                     default = null;
                     inherit description;
                  };
            in
            {
               neovim = packageOption "Editor package for Yazi.";
               kitty = packageOption "Terminal package for opening an editor window.";
               xdg = packageOption "XDG utilities for desktop openers.";
               markdown = lib.mkOption {
                  type = lib.types.bool;
                  default = false;
                  description = "Add Markdown to Yazi's desktop opener rules.";
               };
            };

         config.programs.yazi = {
            enable = true;
            enableZshIntegration = config.programs.zsh.enable;
            package = import ./_package.nix {
               inherit pkgs;
               inherit (config.my.yazi)
                  neovim
                  kitty
                  xdg
                  markdown
                  ;
               fzf =
                  if config.programs.fzf.enable then
                     self'.packages.fzf-yazi.override {
                        fzf = config.programs.fzf.package;
                     }
                  else
                     null;
            };
         };
      }
   );
}
