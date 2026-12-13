{ pkgs, nix-wrapper-modules }:
let
   # Resolve the optional, mutable theme at runtime, including on reload.
   noctaliaTheme = pkgs.writeShellScript "kitty-noctalia-theme" ''
      theme="''${XDG_CONFIG_HOME:-$HOME/.config}/kitty/themes/noctalia.conf"
      if [ -f "$theme" ]; then
         printf 'include %s\n' "$theme"
      fi
   '';
in
nix-wrapper-modules.wrappers.kitty.wrap (
   { config, ... }: {
      inherit pkgs;

      settings = {
         background_opacity = "0.85";
         cursor_trail = 3;
         cursor_trail_start_threshold = 0;
         disable_ligatures = "always";
         copy_on_select = "clipboard";
         shell_integration = "enabled";
      };

      mouseBindings = {
         "right press ungrabbed" = "paste_from_clipboard";
      };

      extraConfig = "geninclude ${noctaliaTheme}";

      # Kitty's auxiliary commands must receive their subcommand first.
      runShell = [
         ''
            case "''${1-}" in
               +open)
                  shift
                  exec ${config.package}/bin/kitty +open --config ${config.constructFiles.kittyConfig.path} "$@"
                  ;;
               +)
                  if [ "''${2-}" = open ]; then
                     shift 2
                     exec ${config.package}/bin/kitty +open --config ${config.constructFiles.kittyConfig.path} "$@"
                  fi
                  exec ${config.package}/bin/kitty "$@"
                  ;;
               +*|@|icat|list-fonts) exec ${config.package}/bin/kitty "$@" ;;
            esac
         ''
      ];
   }
)
