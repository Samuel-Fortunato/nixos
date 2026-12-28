{
   config,
   lib,
   pkgs,
   ...
}:
let
   cfg = config.my.noctalia;
   repoDir = "${cfg.exporter.repoPath}/modules/noctalia/_settings";
   layoutPath = "${config.xdg.stateHome}/noctalia/plugins/data/omerfuyar/screen-control/layouts.json";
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
in
{
   # Restore declared layouts and export GUI changes.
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
