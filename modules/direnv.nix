{
   flake.modules.homeManager.direnv = {
      programs.direnv = {
         enable = true;
         enableZshIntegration = true;
         nix-direnv.enable = true;
      };

      home.sessionVariables.DIRENV_LOG_FORMAT = "";
   };
}
