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
               kitty = packageOption "Terminal package for opening editor and shell windows.";
               xdg = packageOption "XDG utilities for desktop openers.";
               markdown = lib.mkOption {
                  type = lib.types.bool;
                  default = false;
                  description = "Add Markdown to Yazi's desktop opener rules.";
               };
            };

         config = {
            programs.yazi = {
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

            # Desktop launches must use Kitty, not an arbitrary terminal selected by GIO.
            # Keep the upstream desktop ID so XDG has a single file-manager association.
            xdg.desktopEntries.yazi = lib.mkIf (config.my.yazi.kitty != null && config.my.yazi.xdg != null) {
               name = "Yazi File Manager";
               genericName = "File Manager";
               icon = "yazi";
               exec = "${lib.getExe' config.my.yazi.kitty "kitty"} -e ${lib.getExe' config.programs.yazi.package "yazi"} %f";
               terminal = false;
               mimeType = [ "inode/directory" "inode/mount-point" ];
               categories = [ "System" "FileManager" "FileTools" ];
            };
         };
      }
   );
}
