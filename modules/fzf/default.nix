{ ... }:
{
   perSystem = { pkgs, ... }: {
      packages.fzf-yazi = pkgs.callPackage ./_package.nix { inherit pkgs; };
   };

   flake.modules.homeManager.fzf =
      {
         config,
         lib,
         pkgs,
         ...
      }:
      let
         inherit
            (import ./_file-search.nix {
               inherit pkgs;
               fzf = config.programs.fzf.package;
            })
            searchCommand
            fileArgs
            ;
      in
      {
         programs.fzf = {
            enable = true;
            enableZshIntegration = config.programs.zsh.enable;
            defaultCommand = searchCommand;

            fileWidget.zsh = {
               command = searchCommand;
               options = map lib.escapeShellArg fileArgs;
            };
         };

      };
}
