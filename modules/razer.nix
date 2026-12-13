{
   flake.modules.nixos.razer = {
      hardware.openrazer = {
         enable = true;
         users = [ "samuel" ];
      };
   };
   flake.modules.homeManager.razer = { pkgs, ... }: {
      home.packages = [ pkgs.polychromatic ];
   };
}
