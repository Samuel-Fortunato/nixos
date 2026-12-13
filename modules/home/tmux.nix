{ config, lib, ... }: {
   programs.tmux = {
      enable = true;
      mouse = true;
   };
}
