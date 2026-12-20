{
   lib,
   neovim,
   kitty,
   xdg,
   markdown,
}:
let
   # Opening a single directory starts an editor session rooted in that directory.
   # For files or a mixed selection, preserve Yazi's current working directory.
   prepareEdit = ''
      set -- %s
      if [ "$#" -eq 1 ] && [ -d "$1" ]; then
         cd -- "$1" || exit 1
         set -- .
      fi
   '';
in
{
   open.prepend_rules = lib.optionals (xdg != null) [
      # Website shortcuts
      {
         url = "*.desktop";
         use = [
            "desktop-link"
            "edit"
         ];
      }
      # HTML documents
      {
         url = "*.{html,htm,xhtml}";
         use = [
            "open"
            "edit"
         ];
      }
   ]
   ++ lib.optional markdown {
      url = "*.{md,markdown}";
      use = [
         "open"
         "edit"
      ];
   };

   # Offer only openers whose corresponding modules are enabled.
   opener =
      lib.optionalAttrs (neovim != null) {
         edit = lib.optional (kitty != null) {
            run = ''
               ${prepareEdit}
               exec env -u YAZI_EXPLORER_WORKSPACE ${lib.escapeShellArg (lib.getExe' kitty "kitty")} --directory "$PWD" ${lib.escapeShellArg (lib.getExe' neovim "nvim")} "$@"
            '';
            orphan = true;
            desc = "Neovim (New Window)";
            for = "unix";
         } ++ [
            {
               run = ''
                  ${prepareEdit}
                  exec ${lib.escapeShellArg (lib.getExe' neovim "nvim")} "$@"
               '';
               block = true;
               desc = "Neovim (Current Window)";
               for = "unix";
            }
         ];
      }
      // lib.optionalAttrs (xdg != null) {
         desktop-link = [
            {
               run = ''
                  url=$(sed -n 's/^URL=//p' %s1 | head -n 1 | tr -d '\r')
                  case "$url" in
                    http://*|https://*) ${lib.escapeShellArg (lib.getExe' xdg "xdg-open")} "$url" ;;
                    *) echo "Invalid website shortcut" >&2; exit 1 ;;
                  esac
               '';
               desc = "Open website";
               for = "unix";
            }
         ];
      };
}
