{
   config,
   lib,
   pkgs,
   monitorName,
   ...
}:
let
   enabled = config.programs.noctalia.enable && config.my.noctalia.exporter.enable;
   repoPath = config.my.noctalia.exporter.repoPath;
   stateDir = "${config.xdg.stateHome}/noctalia";
   syncDir = "${stateDir}/nix-sync";

   # Review tracked settings and layout changes against the last commit.
   diff = pkgs.writeShellApplication {
      name = "noctalia-diff";
      runtimeInputs = [
         pkgs.git
         pkgs.delta
      ];
      text = ''
         git -C ${lib.escapeShellArg repoPath} --no-pager diff HEAD -- \
           modules/noctalia/_settings/config.nix modules/noctalia/_settings/layouts.json | delta
      '';
   };

   deferred = pkgs.writeShellApplication {
      name = "noctalia-deferred";
      runtimeInputs = [ pkgs.git ];
      text = ''
         if [[ $# != 1 || ( $1 != diff && $1 != apply ) ]]; then
            echo "Usage: noctalia-deferred diff|apply" >&2
            exit 2
         fi
         status=0
         ${lib.concatMapStringsSep "\n" (file: ''
            ${pkgs.python3}/bin/python3 ${./sync-state.py} "$1" \
               ${lib.escapeShellArg "${repoPath}/modules/noctalia/_settings/${file}"} \
               ${lib.escapeShellArg "${syncDir}/${file}"} \
               ${pkgs.nix}/bin/nix-instantiate || status=1
         '') [ "config.nix" "layouts.json" ]}
         exit "$status"
      '';
   };

   noctaliaPackage =
      if config.programs.noctalia.package != null then
         config.programs.noctalia.package
      else
         pkgs.noctalia;

   # Export GUI edits while reconciling against the last applied settings.
   exporter = pkgs.writeShellApplication {
      name = "noctalia-settings-export";
      runtimeInputs = [
         pkgs.python3
         pkgs.nix
         pkgs.nixfmt
         pkgs.git
         noctaliaPackage
      ];
      text = ''
         exec python3 ${./export-settings.py} \
           ${lib.escapeShellArg "${stateDir}/settings.toml"} \
           ${lib.escapeShellArg "${repoPath}/modules/noctalia/_settings/config.nix"} \
           ${lib.escapeShellArg monitorName} \
           ${lib.escapeShellArg "${syncDir}/config.nix"} \
           ${./sync-state.py} \
           ${lib.escapeShellArg (
              if config.my.noctalia.screenControl.autoToggle && config.wayland.windowManager.hyprland.enable then
                 "${config.xdg.configHome}/noctalia/config.toml"
              else
                 ""
           )}
      '';
   };
in
{
   options.my.noctalia.exporter = {
      enable = lib.mkEnableOption "Noctalia settings exporter";
      repoPath = lib.mkOption {
         type = lib.types.str;
         default = config.my.repositoryPath;
         description = "Writable configuration checkout used by the Noctalia exporter.";
      };
   };

   config = lib.mkIf enabled {
      home.packages = [ diff deferred ];

      # Stop watchers before linking the new generation and snapshot the applied state.
      # This prevents intermediate activation changes from being exported to Git.
      home.activation.noctaliaSyncPause =
         lib.hm.dag.entryBetween [ "linkGeneration" ] [ "writeBoundary" ]
            ''
               if ${pkgs.systemd}/bin/systemctl --user show-environment >/dev/null 2>&1; then
                 run ${pkgs.systemd}/bin/systemctl --user stop noctalia-settings-export.path noctalia-layouts-export.path || true
                 run ${pkgs.systemd}/bin/systemctl --user stop noctalia-settings-export.service noctalia-layouts-export.service || true
               fi
               run mkdir -p ${lib.escapeShellArg syncDir}
               run install -m 600 ${./_settings/config.nix} ${lib.escapeShellArg "${syncDir}/config.nix"}
               run install -m 600 ${./_settings/layouts.json} ${lib.escapeShellArg "${syncDir}/layouts.json"}
            '';

      # Resume watching only after settings, layouts and systemd units are restored.
      home.activation.noctaliaSyncResume =
         lib.hm.dag.entryAfter [ "reloadSystemd" "noctaliaSettingsRestore" "noctaliaLayoutsRestore" ]
            ''
               if ${pkgs.systemd}/bin/systemctl --user show-environment >/dev/null 2>&1; then
                 run ${pkgs.systemd}/bin/systemctl --user start noctalia-settings-export.path noctalia-layouts-export.path
               fi
            '';

      # A path unit triggers the one-shot exporter only when settings change.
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
