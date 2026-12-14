{
   flake.modules.homeManager.stayfree = { pkgs, ... }:
      let
         stayfree = pkgs.callPackage ./_package.nix { };
      in
      {
         home.packages = [ stayfree ];
         systemd.user.services.stayfree = {
            Unit = {
               Description = "StayFree application usage monitor";
               PartOf = [ "graphical-session.target" ];
               After = [ "graphical-session.target" ];
            };
            Service = {
               ExecStart = "${stayfree}/bin/stayfree --no-gui";
               Restart = "on-failure";
               RestartSec = 3;
            };
            Install.WantedBy = [ "graphical-session.target" ];
         };
      };
}
