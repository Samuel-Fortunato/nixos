{
   pkgs,
   neovim ? null,
   kitty ? null,
   xdg ? null,
   markdown ? false,
   fzf ? pkgs.fzf,
}:
let
   inherit (pkgs) lib;
   search = import ../fzf/file-search.nix { inherit pkgs fzf; };
in
pkgs.yazi.override (
   {
      extraPackages = [ pkgs.exiftool ] ++ lib.optional (xdg != null) xdg;
      initLua = ./config/init.lua;
      plugins.folder-rules = ./config/plugins/folder-rules.yazi;

      settings.yazi = import ./settings.nix {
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
      fzf = search.yaziFzf;
   }
)
