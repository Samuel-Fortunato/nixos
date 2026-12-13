{
   flake.modules.homeManager.ripgrep =
      {
         config,
         lib,
         ...
      }:
      {
         programs.ripgrep.enable = true;
      };
}
