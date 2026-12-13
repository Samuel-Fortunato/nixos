{
   flake.modules.homeManager.proton-pass = { pkgs, ... }: {
      home.packages = [ pkgs.proton-pass ];
   };
}
