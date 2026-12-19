{
   flake.modules.homeManager.tmux = {
      programs.tmux = {
         enable = true;
         mouse = true;
         terminal = "tmux-256color";
      };
   };
}
