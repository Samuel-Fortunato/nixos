{ config, lib, ... }: {
   options.my.modules.tmux.enable = lib.mkEnableOption "Tmux terminal multiplexer";

   config = lib.mkIf config.my.modules.tmux.enable {
      programs.tmux = {
         enable = true;
         mouse = true;
      };
   };
}
