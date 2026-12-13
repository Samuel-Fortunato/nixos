{ ... }:
{
   perSystem = { pkgs, ... }: {
      packages.fzf-yazi = pkgs.callPackage ./package.nix { inherit pkgs; };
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
            (import ./file-search.nix {
               inherit pkgs;
               fzf = config.programs.fzf.package;
            })
            searchCommand
            fileArgs
            ;
      in
      {
         options.my.modules.fzf.enable = lib.mkEnableOption "Fuzzy file finder" // {
            default = config.my.modules.zsh.enable || config.my.modules.yazi.enable;
         };

         config = lib.mkIf config.my.modules.fzf.enable {
            programs.fzf = {
               enable = true;
               enableZshIntegration = config.my.modules.zsh.enable;
               defaultCommand = searchCommand;

               fileWidget.zsh = {
                  command = searchCommand;
                  options = map lib.escapeShellArg fileArgs;
               };
            };

         };
      };
}
