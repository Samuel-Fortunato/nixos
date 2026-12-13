{
   config,
   lib,
   ...
}:
{
   programs.starship = {
      enable = true;
      enableZshIntegration = config.programs.zsh.enable;
   };
}
