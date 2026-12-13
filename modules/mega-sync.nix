{
   flake.modules.homeManager.mega-sync =
      {
         config,
         lib,
         pkgs,
         ...
      }:
      {
         home.packages = [
            pkgs.megacmd
         ];

         systemd.user.services.megacmd = {
            Unit = {
               Description = "MEGA CMD synchronization daemon";
            };

            Service = {
               ExecStart = "${pkgs.megacmd}/bin/mega-cmd-server";
               Restart = "on-failure";
               RestartSec = 10;
            };

            Install.WantedBy = [ "default.target" ];
         };
      };
}
