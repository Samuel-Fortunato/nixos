{
   flake.modules.homeManager.noctalia =
      {
         config,
         lib,
         pkgs,
         monitorName,
         ...
      }:
      let
         # Helpers used by Noctalia for idle inhibition, live GTK theming and session commands
         noctaliaCaffeineLock = pkgs.writeShellApplication {
            name = "noctalia-caffeine-lock";
            runtimeInputs = with pkgs; [
               coreutils
               gnugrep
               systemd
            ];
            text = builtins.readFile ./caffeine-lock.sh;
         };
         gtkLive = pkgs.writeShellApplication {
            name = "noctalia-gtk-live";
            runtimeInputs = [ pkgs.dconf ];
            text = ''
               exec ${pkgs.python3}/bin/python3 ${./gtk-live.py} ${pkgs.adw-gtk3} "$@"
            '';
         };

         zathuraLive = pkgs.writeShellApplication {
            name = "noctalia-zathura-live";
            runtimeInputs = [
               pkgs.systemd
               pkgs.gawk
            ];
            text = ''
               themeDir="''${XDG_CONFIG_HOME:-$HOME/.config}/zathura/theme"
               [ -f "$themeDir/zathurarc" ] || exit 0
               while IFS= read -r id; do
                 busctl --user call "$id" /org/pwmt/zathura org.pwmt.zathura \
                   SourceConfigFromDirectory s "$themeDir" || true
               done < <(busctl --user --no-legend list | awk '$1 ~ /^org\.pwmt\.zathura\.PID-[0-9]+$/ {print $1}')
            '';
         };

         uuctl-noctalia = pkgs.writeShellScriptBin "uuctl" ''
            exec ${pkgs.uwsm}/bin/uuctl "$@" noctalia dmenu -p
         '';

         # Change both monitor-name values and attribute keys (e.g. widget IDs).
         remapMonitor =
            value:
            if builtins.isAttrs value then
               lib.mapAttrs' (
                  name: child:
                  lib.nameValuePair (builtins.replaceStrings [ "@MONITOR@" ] [ monitorName ] name) (
                     remapMonitor child
                  )
               ) value
            else if builtins.isList value then
               builtins.map remapMonitor value
            else if builtins.isString value then
               builtins.replaceStrings [ "@MONITOR@" ] [ monitorName ] value
            else
               value;

         # Apply the shared settings with this host's primary monitor name.
         sharedSettings = (import ./_settings/config.nix { inherit pkgs; }).settings;
         noctaliaSettings = remapMonitor (
            if config.my.noctalia.laptopHardware then sharedSettings
            else import ./_portable-settings.nix { inherit lib sharedSettings; }
         );
      in
      {
         imports = [
            ./_watcher.nix
            ./_layouts.nix
         ];

         options.my.noctalia.laptopHardware = lib.mkEnableOption "laptop-specific Noctalia hardware settings";

         config = {
            # Core shell settings and GUI-to-Nix synchronization
            programs.noctalia = {
               enable = true;
               systemd.enable = true;
               settings = noctaliaSettings;
            };

            systemd.user.services.noctalia = {
               Service = {
                  Restart = "on-failure";
                  RestartSec = "5s";
               };
               Unit.StartLimitIntervalSec = 0;
            };

            # Reuse the shipped palette templates, but apply GTK3 as a reloadable named theme.
            xdg.configFile."noctalia/templates/gtk3-live.css".source =
               "${config.programs.noctalia.package}/share/noctalia/assets/templates/gtk/gtk3.css";
            xdg.configFile."noctalia/templates/gtk4-live.css".source =
               "${config.programs.noctalia.package}/share/noctalia/assets/templates/gtk/gtk4.css";
            xdg.configFile."noctalia/templates/hyprland-live.lua".source =
               "${config.programs.noctalia.package}/share/noctalia/assets/templates/hyprland/hyprland.lua";

            # Neovim consumes palette data without executing generated Lua.
            xdg.configFile."noctalia/templates/neovim-base16.json".source = ./neovim-base16.json.template;

            # Load only palette settings into running Zathura instances.
            xdg.configFile."noctalia/templates/zathura-live".source = ./zathura-live.template;

            # Runtime helpers and dependencies of installed community plugins
            home.packages = with pkgs; [
               gtkLive
               zathuraLive

               # uuctl via noctalia menu
               uuctl-noctalia

               # Hypr Screen Mirror
               socat

               # Crashes
               jq
               libnotify

               # Wallpaper Widget
               imagemagick

            ] ++ lib.optional config.my.noctalia.laptopHardware pkgs.evtest;

            # Provide the idle-inhibition helper at the path used by Noctalia.
            home.file.".local/bin/noctalia-caffeine-lock".source =
               "${noctaliaCaffeineLock}/bin/noctalia-caffeine-lock";

            # Home Manager resets formerly managed dconf keys during migration.
            # Reapply the cached palette even when Noctalia has no new colors to render.
            home.activation.noctaliaGtkRestore = lib.hm.dag.entryAfter [ "dconfSettings" ] ''
               configDir="''${XDG_CONFIG_HOME:-$HOME/.config}"
               if [ -n "''${DBUS_SESSION_BUS_ADDRESS:-}" ] && \
                  [ -f "$configDir/gtk-3.0/noctalia-live.css" ] && \
                  [ -f "$configDir/gtk-4.0/noctalia-live.css" ]; then
                 mode=${lib.escapeShellArg noctaliaSettings.theme.mode}
                 case "$(${pkgs.dconf}/bin/dconf read /org/gnome/desktop/interface/color-scheme)" in
                   "'prefer-dark'") mode=dark ;;
                   "'prefer-light'") mode=light ;;
                 esac
                 case "$mode" in
                   dark|light) run ${gtkLive}/bin/noctalia-gtk-live "$mode" ;;
                 esac
               fi
            '';

            # Clear stale mutable settings after linking the new generation, before services reload.
            home.activation.noctaliaSettingsRestore =
               lib.hm.dag.entryBetween [ "reloadSystemd" ] [ "linkGeneration" ]
                  ''
                     stateDir="''${NOCTALIA_STATE_HOME:-''${XDG_STATE_HOME:-$HOME/.local/state}}/noctalia"

                     ${pkgs.python3}/bin/python3 ${./restore-settings.py} \
                       "$stateDir/settings.toml" ${
                          lib.optionalString
                             (config.my.noctalia.screenControl.autoToggle && config.wayland.windowManager.hyprland.enable)
                             (
                                lib.escapeShellArgs [
                                   "${config.xdg.configHome}/noctalia/config.toml"
                                   monitorName
                                   "${pkgs.hyprland}/bin/hyprctl"
                                ]
                             )
                       }

                     touch "$stateDir/.setup-complete"
                  '';
         };
      };

   flake.modules.nixos.noctalia-greeter =
      {
         config,
         lib,
         ...
      }:
      {
         config = lib.mkIf config.services.displayManager.noctalia-greeter.enable {
            services.displayManager.noctalia-greeter = {
               settings = {
                  user.default = "samuel";
                  session.default = "Hyprland (uwsm-managed)";

                  keyboard.layout = "pt";
                  idle.timeout = 300;
                  output.use_synced_settings = true;

                  appearance.hide_logo = true;
               };

               passwordlessSyncUsers = [ "samuel" ];
            };

            # Unlock GNOME Keyring using the login password
            security.pam.services.greetd.enableGnomeKeyring = true;
         };
      };
}
