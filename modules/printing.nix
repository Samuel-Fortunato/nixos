{
   flake.modules.nixos.printing = { pkgs, ... }: {
      services.printing = {
         enable = true;
         # First use native CUPS discovery; no automatic persistent queues.
         browsed.enable = false;
      };

      # Discover network printers/scanners even when DHCP changes their IP.
      services.avahi = {
         enable = true;
         nssmdns4 = true;
         openFirewall = true;
      };

      hardware.sane = {
         enable = true;
         extraBackends = with pkgs; [
            sane-airscan # eSCL / WSD for driverless network scanners
            hplip # HPAIO for older HP scanners (no proprietary plugin)
         ];
      };
   };

   flake.modules.homeManager.printing = { pkgs, ... }: {
      home.packages = [ pkgs.simple-scan ];
   };
}
