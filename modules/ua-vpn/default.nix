{
   flake.modules.nixos.ua-vpn =
      { pkgs, ... }:
      let
         snx = import ./_package.nix { inherit pkgs; };
      in
      {
         environment.systemPackages = [ snx ];

         # Privileged backend only. The GUI/CLI initiates the tunnel as the user.
         systemd.services.snx-rs = {
            description = "SNX-RS VPN client";
            after = [ "network-online.target" ];
            wants = [ "network-online.target" ];
            wantedBy = [ "multi-user.target" ];
            serviceConfig = {
               ExecStart = "${snx}/bin/snx-rs -m command -l info";
               Type = "simple";
               Restart = "on-failure";
               RestartPreventExitStatus = [
                  1
                  2
                  255
               ];
            };
         };
      };

   flake.modules.homeManager.ua-vpn =
      { pkgs, ... }:
      let
         snx = import ./_package.nix { inherit pkgs; };
         launcherIcon = pkgs.runCommand "snx-rs-icon.png" { } ''
            cp ${snx.src}/package/wix/snx-rs.png "$out"
         '';
      in
      {
         imports = [ ./_profile.nix ];

         xdg.desktopEntries.ua-vpn = {
            name = "VPN Universidade de Aveiro";
            exec = "${snx}/bin/snx-rs-gui -m connect";
            icon = "${launcherIcon}";
            categories = [ "Network" ];
            terminal = false;
         };

         # Show native SNI tray icon in Noctalia without connecting at login.
         systemd.user.services.snx-rs-gui = {
            Unit = {
               Description = "Universidade de Aveiro VPN tray";
               PartOf = [ "graphical-session.target" ];
               After = [ "graphical-session.target" ];
            };
            Service = {
               ExecStart = "${snx}/bin/snx-rs-gui";
               Restart = "on-failure";
               RestartSec = 5;
            };
            Install.WantedBy = [ "graphical-session.target" ];
         };
      };
}
