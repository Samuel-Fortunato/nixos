{config, lib, pkgs, monitorName, ...}: let
  cfg = config.my.modules.noctalia;
  repoDir = "${cfg.exporter.repoPath}/modules/home/noctalia";
  layoutPath = "${config.xdg.stateHome}/noctalia/plugins/data/omerfuyar/screen-control/layouts.json";
  auto = cfg.screenControl.autoToggle && config.my.modules.hyprland.enable;
  noctaliaPackage = config.programs.noctalia.package;
  baseline = "${config.xdg.stateHome}/noctalia/nix-sync/layouts.json";

  layoutExporter = pkgs.writeShellApplication {
    name = "noctalia-layouts-export";
    runtimeInputs = [pkgs.git];
    text = ''
      exec ${pkgs.python3}/bin/python3 ${./layout-state.py} export \
        ${lib.escapeShellArg layoutPath} \
        ${lib.escapeShellArg "${repoDir}/layouts.json"} \
        ${lib.escapeShellArg baseline} \
        ${./sync-state.py}
    '';
  };
  autoToggle = pkgs.writeShellApplication {
    name = "noctalia-screen-control-auto";
    runtimeInputs = [pkgs.hyprland noctaliaPackage];
    text = ''
      exec ${pkgs.python3}/bin/python3 ${./screen-control-auto.py} \
        ${lib.escapeShellArg "${config.xdg.configHome}/noctalia/config.toml"} \
        ${lib.escapeShellArg "${config.xdg.stateHome}/noctalia/settings.toml"} \
        ${lib.escapeShellArg monitorName}
    '';
  };
in {
  options.my.modules.noctalia.screenControl.autoToggle = lib.mkOption {
    type = lib.types.bool;
    default = lib.hasPrefix "eDP-" monitorName;
    description = "Enable Screen Control only while an external monitor is connected.";
  };
  config = lib.mkIf cfg.enable (lib.mkMerge [
    {
      home.activation.noctaliaLayoutsRestore = lib.hm.dag.entryBetween ["reloadSystemd"] ["linkGeneration"] ''
        run ${pkgs.python3}/bin/python3 ${./layout-state.py} restore \
          ${./layouts.json} ${lib.escapeShellArg layoutPath} \
          ${pkgs.systemd}/bin/systemctl
      '';
    }
    (lib.mkIf auto {
      systemd.user.services.noctalia-screen-control-auto = {
        Unit = {
          Description = "Enable Screen Control when an external monitor is connected";
          After = ["noctalia.service"];
          PartOf = ["noctalia.service" "graphical-session.target"];
        };
        Service = {
          ExecStart = "${autoToggle}/bin/noctalia-screen-control-auto";
          Restart = "on-failure";
          RestartSec = 2;
        };
        Install.WantedBy = ["noctalia.service"];
      };

      home.activation.noctaliaScreenControlPause = lib.hm.dag.entryBetween ["linkGeneration"] ["writeBoundary"] ''
        if ${pkgs.systemd}/bin/systemctl --user show-environment >/dev/null 2>&1; then
          run ${pkgs.systemd}/bin/systemctl --user stop noctalia-screen-control-auto.service 2>/dev/null || true
        fi
      '';
      home.activation.noctaliaScreenControlResume = lib.hm.dag.entryAfter ["reloadSystemd" "noctaliaSettingsRestore" "noctaliaLayoutsRestore"] ''
        if ${pkgs.systemd}/bin/systemctl --user is-active --quiet noctalia.service; then
          run ${pkgs.systemd}/bin/systemctl --user start noctalia-screen-control-auto.service
        fi
      '';
    })
    (lib.mkIf cfg.exporter.enable {
      systemd.user.services.noctalia-layouts-export = {
        Unit.Description = "Synchronize Screen Control monitor layouts";
        Service = {
          Type = "oneshot";
          ExecStart = "${layoutExporter}/bin/noctalia-layouts-export";
        };
      };

      systemd.user.paths.noctalia-layouts-export = {
        Unit.Description = "Watch Screen Control monitor layouts for changes";
        Path.PathChanged = layoutPath;
        Install.WantedBy = ["default.target"];
      };
    })
  ]);
}
