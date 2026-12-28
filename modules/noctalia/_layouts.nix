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
   baseline = "${config.xdg.stateHome}/noctalia/nix-sync/layouts.json";

   # The internal-only profile supplies the initial scale before Screen Control
   # starts. Its full, per-output-set layouts remain the plugin's responsibility.
   layouts = builtins.fromJSON (builtins.readFile ./_settings/layouts.json);
   panelProfiles = lib.filterAttrs (
      description: profile:
      monitorName != ""
      && lib.hasInfix monitorName description
      && builtins.attrNames profile.screens == [ description ]
   ) layouts.profiles;
   panelDescriptions = builtins.attrNames panelProfiles;
   panelDescription =
      if builtins.length panelDescriptions == 1 then builtins.head panelDescriptions else null;
   panelScale =
      if panelDescription != null then
         panelProfiles.${panelDescription}.screens.${panelDescription}.scale or null
      else
         null;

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
         (lib.mkIf
            (
               config.wayland.windowManager.hyprland.enable
               && (builtins.isInt panelScale || builtins.isFloat panelScale)
               && panelScale > 0
            )
            {
               xdg.configFile."hypr/config-sections/monitors.lua".text = lib.mkAfter ''
                  -- Initial scale from Screen Control's internal-only profile.
                  hl.monitor({
                     output = ${builtins.toJSON "desc:${panelDescription}"},
                     mode = "preferred",
                     scale = ${builtins.toJSON panelScale},
                  })
               '';
            }
         )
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
