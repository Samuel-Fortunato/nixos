{config, lib, pkgs, ...}: let
  cfg = config.my.modules.noctalia;
  repoDir = "${cfg.exporter.repoPath}/modules/home/noctalia";
  layoutPath = "${config.xdg.stateHome}/noctalia/plugins/data/omerfuyar/screen-control/layouts.json";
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
in {
  config = lib.mkIf cfg.enable (lib.mkMerge [
    {
      home.activation.noctaliaLayoutsRestore = lib.hm.dag.entryBetween ["reloadSystemd"] ["linkGeneration"] ''
        run ${pkgs.python3}/bin/python3 ${./layout-state.py} restore \
          ${./layouts.json} ${lib.escapeShellArg layoutPath} \
          ${pkgs.systemd}/bin/systemctl
      '';
    }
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
