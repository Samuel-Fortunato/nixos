{
  config,
  lib,
  pkgs,
  monitorName,
  ...
}: let
  noctaliaCaffeineLock = pkgs.writeShellApplication {
    name = "noctalia-caffeine-lock";
    runtimeInputs = with pkgs; [
      coreutils
      gnugrep
      systemd
    ];
    text = builtins.readFile ./caffeine-lock.sh;
  };
  noctaliaAccept = pkgs.writeShellApplication {
    name = "noctalia-accept";
    runtimeInputs = [
      pkgs.coreutils
      pkgs.nix
    ];
    text = ''
      export NOCTALIA_REPO=${lib.escapeShellArg config.my.modules.noctalia.exporter.repoPath}
    '' + lib.removePrefix "#!/usr/bin/env bash\n" (builtins.readFile ./accept-settings.sh);
  };

  gtkLive = pkgs.writeShellApplication {
    name = "noctalia-gtk-live";
    runtimeInputs = [pkgs.dconf];
    text = ''
      exec ${pkgs.python3}/bin/python3 ${./gtk-live.py} ${pkgs.adw-gtk3} "$@"
    '';
  };

  uuctl-noctalia = pkgs.writeShellScriptBin "uuctl" ''
    exec ${pkgs.uwsm}/bin/uuctl "$@" noctalia dmenu -p
  '';

  # Change both monitor-name values and attribute keys (e.g. widget IDs).
  remapMonitor = value:
    if builtins.isAttrs value
    then
      lib.mapAttrs' (
        name: child:
          lib.nameValuePair
          (builtins.replaceStrings ["@MONITOR@"] [monitorName] name)
          (remapMonitor child)
      )
      value
    else if builtins.isList value
    then builtins.map remapMonitor value
    else if builtins.isString value
    then builtins.replaceStrings ["@MONITOR@"] [monitorName] value
    else value;

  noctaliaSettings = remapMonitor (import ./config.nix {inherit pkgs;}).settings;
in {
  imports = [./watcher.nix];

  options.my.modules.noctalia.enable = lib.mkEnableOption "Noctalia desktop shell";

  config = lib.mkIf config.my.modules.noctalia.enable {
    my.modules.noctalia.exporter.enable = lib.mkDefault true;
    programs.noctalia = {
      enable = true;
      systemd.enable = true;
      settings = noctaliaSettings;
    };

    # Reuse the shipped palette templates, but apply GTK3 as a reloadable named theme.
    xdg.configFile."noctalia/templates/gtk3-live.css".source =
      "${config.programs.noctalia.package}/share/noctalia/assets/templates/gtk/gtk3.css";
    xdg.configFile."noctalia/templates/gtk4-live.css".source =
      "${config.programs.noctalia.package}/share/noctalia/assets/templates/gtk/gtk4.css";
    xdg.configFile."noctalia/templates/hyprland-live.lua".source =
      "${config.programs.noctalia.package}/share/noctalia/assets/templates/hyprland/hyprland.lua";

    home.packages = with pkgs; [
      # apply noctalia GUI settings
      noctaliaAccept
      gtkLive

      # uuctl via noctalia menu
      uuctl-noctalia

      # Hypr Screen Mirror
      socat

      # Crashes
      jq
      libnotify

      # Wallpaper Widget
      imagemagick

		# Bongo Cat
		evtest
    ];

    home.file.".local/bin/noctalia-caffeine-lock".source = "${noctaliaCaffeineLock}/bin/noctalia-caffeine-lock";

    # Home Manager resets formerly managed dconf keys during migration.
    # Reapply the cached palette even when Noctalia has no new colors to render.
    home.activation.noctaliaGtkRestore = lib.hm.dag.entryAfter ["dconfSettings"] ''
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

    home.activation.noctaliaSettingsRestore = lib.hm.dag.entryAfter ["linkGeneration"] ''
      stateDir="''${NOCTALIA_STATE_HOME:-''${XDG_STATE_HOME:-$HOME/.local/state}}/noctalia"

      ${pkgs.python3}/bin/python3 ${./restore-settings.py} \
        "$stateDir/settings.toml"

      touch "$stateDir/.setup-complete"
    '';
  };
}
