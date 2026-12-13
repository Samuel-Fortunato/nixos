{
   flake.modules.homeManager.tmux = { config, lib, ... }: {
      programs.tmux = {
         enable = true;
         mouse = true;
      };
   };
}
