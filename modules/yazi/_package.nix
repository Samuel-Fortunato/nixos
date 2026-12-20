{
   pkgs,
   neovim ? null,
   kitty ? null,
   xdg ? null,
   markdown ? false,
   fzf ? null,
}:
let
   inherit (pkgs) lib;
in
pkgs.yazi.override (
   {
      extraPackages = [ pkgs.exiftool ] ++ lib.optional (xdg != null) xdg;
      initLua = ./config/init.lua;
      plugins = {
         folder-rules = ./config/plugins/folder-rules.yazi;
      } // lib.optionalAttrs (kitty != null) {
         explorer-quit = ./config/plugins/explorer-quit.yazi;
      };

      settings.keymap = import ./_keymap.nix { inherit lib kitty; };

      settings.yazi = import ./_settings.nix {
         inherit
            lib
            neovim
            kitty
            xdg
            markdown
            ;
      };
   }
   // lib.optionalAttrs (fzf != null) {
      inherit fzf;
   }
)
