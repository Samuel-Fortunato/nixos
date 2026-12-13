{
   flake.modules.homeManager.desktop-commander =
      {
         config,
         lib,
         pkgs,
         ...
      }:
      let
         cfg = config.my.desktop-commander;

         desktopCommander = pkgs.writeShellApplication {
            name = "desktop-commander-remote";

            runtimeInputs = [
               pkgs.nodejs_24
            ];

            text = ''
               exec npx --yes @wonderwhy-er/desktop-commander@latest remote --disable-no-sleep "$@"
            '';
         };
      in
      {
         options.my.desktop-commander = {
            autoStart = lib.mkEnableOption "automatic Desktop Commander Remote startup";
         };

         config = {
            home.packages = [
               desktopCommander
            ];

            systemd.user.services = lib.mkIf cfg.autoStart {
               desktop-commander = {
                  Unit = {
                     Description = "Desktop Commander Remote";
                     After = [ "network-online.target" ];
                  };

                  Service = {
                     Type = "simple";
                     ExecStart = "${desktopCommander}/bin/desktop-commander-remote";
                     Restart = "on-failure";
                     RestartSec = 10;
                  };

                  Install.WantedBy = [ "default.target" ];
               };
            };
         };
      };
}
