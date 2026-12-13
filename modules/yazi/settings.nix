{
   lib,
   neovim,
   kitty,
   xdg,
   markdown,
}:
{
   open.prepend_rules = [
      # Folders
      {
         url = "*/";
         use = [
            "open"
            "reveal"
            "edit"
         ];
      }
   ]
   ++ lib.optionals (xdg != null) [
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
         edit = [
            {
               run = "${lib.escapeShellArg (lib.getExe' neovim "nvim")} %s";
               block = true;
               desc = "Neovim";
               for = "unix";
            }
         ]
         ++ lib.optional (kitty != null) {
            run = "${lib.escapeShellArg (lib.getExe' kitty "kitty")} --directory \"$PWD\" ${lib.escapeShellArg (lib.getExe' neovim "nvim")} %s";
            orphan = true;
            desc = "Neovim (New Window)";
            for = "unix";
         };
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
