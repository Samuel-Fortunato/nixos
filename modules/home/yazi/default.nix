{
   config,
   lib,
   pkgs,
   flakePackages,
   ...
}:
let
   enabled = config.my.modules;
in
{
   options.my.modules.yazi.enable = lib.mkEnableOption "Yazi file manager";

   config = lib.mkIf enabled.yazi.enable {
      programs.yazi = {
         enable = true;
         enableZshIntegration = enabled.zsh.enable;
         package = import ./package.nix {
            inherit pkgs;
            neovim = if enabled.neovim.enable then flakePackages.neovim else null;
            kitty = if enabled.kitty.enable then flakePackages.kitty else null;
            xdg = if enabled.xdg.enable then pkgs.xdg-utils else null;
            markdown = enabled.litemdview.enable;
            fzf = if enabled.fzf.enable then flakePackages.fzf-yazi.override {
               fzf = config.programs.fzf.package;
            } else null;
         };
      };
   };
}
