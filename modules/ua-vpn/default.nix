{
   flake.modules.nixos.ua-vpn = { pkgs, ... }: {
      imports = [ ./_service.nix ];
      services.snx-rs = {
         enable = true;
         # Temporary backport of the proposed nixpkgs package. Remove once landed.
         package = pkgs.callPackage ./_package.nix { };
      };
   };

   flake.modules.homeManager.ua-vpn =
      { pkgs, ... }:
      let
         snx = pkgs.callPackage ./_package.nix { };
      in
      {
         imports = [ ./_profile.nix ];

         xdg.desktopEntries.ua-vpn = {
            name = "VPN Universidade de Aveiro";
            exec = "${snx}/bin/snx-rs-gui -m connect";
            icon = "${snx}/share/icons/hicolor/256x256/apps/snx-rs.png";
            categories = [ "Network" ];
            terminal = false;
         };

         # The UA launcher replaces the generic upstream launcher for this user.
         xdg.dataFile."applications/snx-rs-gui.desktop".text = ''
            [Desktop Entry]
            Type=Application
            Name=SNX-RS VPN client
            Exec=${snx}/bin/snx-rs-gui
            NoDisplay=true
            Hidden=true
         '';
      };
}
