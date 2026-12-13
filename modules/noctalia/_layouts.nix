{
   config,
   lib,
   pkgs,
   monitorName,
   ...
}:
let
   cfg = config.my.noctalia;
   repoDir = "${cfg.exporter.repoPath}/modules/noctalia/_settings";
   layoutPath = "${config.xdg.stateHome}/noctalia/plugins/data/omerfuyar/screen-control/layouts.json";
   auto = cfg.screenControl.autoToggle && config.wayland.windowManager.hyprland.enable;
   noctaliaPackage = config.programs.noctalia.package;
   baseline = "${config.xdg.stateHome}/noctalia/nix-sync/layouts.json";

   # Synchronize Screen Control layout edits back to the repository.
   layoutExporter = pkgs.writeShellApplication {
      name = "noctalia-layouts-export";
      runtimeInputs = [ pkgs.git ];
      text = ''
         exec ${pkgs.python3}/bin/python3 ${./layout-state.py} export \
           ${lib.escapeShellArg layoutPath} \
           ${lib.escapeShellArg "${repoDir}/layouts.json"} \
           ${lib.escapeShellArg baseline} \
           ${./sync-state.py}
      '';
   };
   # Enable Screen Control only when the laptop has an external display.
   autoToggle = pkgs.writeShellApplication {
      name = "noctalia-screen-control-auto";
      runtimeInputs = [
         pkgs.hyprland
         noctaliaPackage
      ];
      text = ''
         exec ${pkgs.python3}/bin/python3 ${./screen-control-auto.py} \
           ${lib.escapeShellArg "${config.xdg.configHome}/noctalia/config.toml"} \
           ${lib.escapeShellArg "${config.xdg.stateHome}/noctalia/settings.toml"} \
           ${lib.escapeShellArg monitorName}
      '';
   };
in
{
   options.my.noctalia.screenControl.autoToggle = lib.mkOption {
      type = lib.types.bool;
      default = config.my.noctalia.laptopHardware;
      description = "Enable Screen Control only while an external monitor is connected.";
   };
   # Restore declared layouts, optionally manage the plugin, and export GUI changes.
   config = lib.mkIf (config.programs.noctalia.enable && config.my.noctalia.laptopHardware) (
      lib.mkMerge [
         {
            # Restore layout state before Noctalia reloads the new configuration.
            home.activation.noctaliaLayoutsRestore =
               lib.hm.dag.entryBetween [ "reloadSystemd" ] [ "noctaliaSettingsRestore" ]
                  ''
                     run ${pkgs.python3}/bin/python3 ${./layout-state.py} restore \
                       ${./_settings/layouts.json} ${lib.escapeShellArg layoutPath} \
                       ${pkgs.systemd}/bin/systemctl
                  '';
         }
         (lib.mkIf auto {
            systemd.user.services.noctalia-screen-control-auto = {
               Unit = {
                  Description = "Enable Screen Control when an external monitor is connected";
                  After = [ "noctalia.service" ];
                  PartOf = [
                     "noctalia.service"
                     "graphical-session.target"
                  ];
               };
               Service = {
                  ExecStart = "${autoToggle}/bin/noctalia-screen-control-auto";
                  Restart = "on-failure";
                  RestartSec = 2;
               };
               Install.WantedBy = [ "noctalia.service" ];
            };

            # Pause monitor automation while Home Manager replaces settings.
            home.activation.noctaliaScreenControlPause =
               lib.hm.dag.entryBetween [ "linkGeneration" ] [ "writeBoundary" ]
                  ''
                     if ${pkgs.systemd}/bin/systemctl --user show-environment >/dev/null 2>&1; then
                       run ${pkgs.systemd}/bin/systemctl --user stop noctalia-screen-control-auto.service 2>/dev/null || true
                     fi
                  '';
            # Restart automation only once the settings and layouts have been restored.
            home.activation.noctaliaScreenControlResume =
               lib.hm.dag.entryAfter [ "reloadSystemd" "noctaliaSettingsRestore" "noctaliaLayoutsRestore" ]
                  ''
                     if ${pkgs.systemd}/bin/systemctl --user is-active --quiet noctalia.service; then
                       run ${pkgs.systemd}/bin/systemctl --user start noctalia-screen-control-auto.service
                     fi
                  '';
         })
         # Track persistent layout edits independently of the general settings exporter.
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
               Install.WantedBy = [ "default.target" ];
            };
         })
      ]
   );
}
