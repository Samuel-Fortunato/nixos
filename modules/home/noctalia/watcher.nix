{
  config,
  lib,
  pkgs,
  monitorName,
  ...
}:
let
  enabled = config.my.modules.noctalia.enable && config.my.modules.noctalia.exporter.enable;
  repoPath = config.my.modules.noctalia.exporter.repoPath;
  stateDir = "${config.xdg.stateHome}/noctalia";
  syncDir = "${stateDir}/nix-sync";

  diff = pkgs.writeShellApplication {
    name = "noctalia-diff";
    runtimeInputs = [pkgs.git pkgs.delta];
    text = ''
      git -C ${lib.escapeShellArg repoPath} --no-pager diff HEAD -- \
        modules/home/noctalia/config.nix modules/home/noctalia/layouts.json | delta
    '';
  };

  noctaliaPackage =
    if config.programs.noctalia.package != null
    then config.programs.noctalia.package
    else pkgs.noctalia;

  formatterConfig = pkgs.writeText "noctalia-alejandra.toml" ''
    indentation = "TwoSpaces"
  '';

  exporter = pkgs.writeShellApplication {
    name = "noctalia-settings-export";
    runtimeInputs = [ pkgs.python3 pkgs.nix pkgs.alejandra pkgs.git noctaliaPackage ];
    text = ''
      exec python3 ${./export-settings.py} \
        ${lib.escapeShellArg "${stateDir}/settings.toml"} \
        ${lib.escapeShellArg "${repoPath}/modules/home/noctalia/config.nix"} \
        ${lib.escapeShellArg monitorName} \
        ${formatterConfig} \
        ${lib.escapeShellArg "${syncDir}/config.nix"} \
        ${./sync-state.py} \
        ${lib.escapeShellArg (if config.my.modules.noctalia.screenControl.autoToggle && config.my.modules.hyprland.enable then "${config.xdg.configHome}/noctalia/config.toml" else "")}
    '';
  };
in
{
  options.my.modules.noctalia.exporter = {
    enable = lib.mkEnableOption "Noctalia settings exporter";
    repoPath = lib.mkOption {
      type = lib.types.str;
      default = config.my.repositoryPath;
      description = "Writable configuration checkout used by the Noctalia exporter.";
    };
  };

  config = lib.mkIf enabled {
    home.packages = [diff];

    # Do not let the watchers export intermediate state during activation.
    home.activation.noctaliaSyncPause = lib.hm.dag.entryBetween ["linkGeneration"] ["writeBoundary"] ''
      if ${pkgs.systemd}/bin/systemctl --user show-environment >/dev/null 2>&1; then
        run ${pkgs.systemd}/bin/systemctl --user stop noctalia-settings-export.path noctalia-layouts-export.path || true
        run ${pkgs.systemd}/bin/systemctl --user stop noctalia-settings-export.service noctalia-layouts-export.service || true
      fi
      run mkdir -p ${lib.escapeShellArg syncDir}
      run install -m 600 ${./config.nix} ${lib.escapeShellArg "${syncDir}/config.nix"}
      run install -m 600 ${./layouts.json} ${lib.escapeShellArg "${syncDir}/layouts.json"}
    '';

    home.activation.noctaliaSyncResume = lib.hm.dag.entryAfter ["reloadSystemd" "noctaliaSettingsRestore" "noctaliaLayoutsRestore"] ''
      if ${pkgs.systemd}/bin/systemctl --user show-environment >/dev/null 2>&1; then
        run ${pkgs.systemd}/bin/systemctl --user start noctalia-settings-export.path noctalia-layouts-export.path
      fi
    '';

    systemd.user.services.noctalia-settings-export = {
      Unit.Description = "Synchronize Noctalia GUI settings to config.nix";
      Service = {
        Type = "oneshot";
        ExecStart = "${exporter}/bin/noctalia-settings-export";
      };
    };

    systemd.user.paths.noctalia-settings-export = {
      Unit.Description = "Watch Noctalia GUI settings for changes";
      Path.PathChanged = "${stateDir}/settings.toml";
      Install.WantedBy = [ "default.target" ];
    };
  };
}
