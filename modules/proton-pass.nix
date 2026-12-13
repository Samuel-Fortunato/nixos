{
   flake.modules.homeManager.proton-pass =
      {
         config,
         lib,
         pkgs,
         ...
      }:
      {
         home.packages = [ pkgs.proton-pass ];
      };
}
