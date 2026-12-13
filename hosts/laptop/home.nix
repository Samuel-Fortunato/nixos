{ config, ... }: {
   flake.modules.homeManager.nixos-laptop = {
      imports = with config.flake.modules.homeManager; [
         common
         desktop
         fastfetch
         btop
         tmux
         kitty
         chrome
         chrome-web-theme
         chatgpt
         spotify
         showtime
         music-wallpaper
         onlyoffice
         latex
         matlab
         kicad
         zathura
         loupe
         litemdview
         thunar
         trash
         udiskie
         calculator
         seahorse
         proton-pass
         codex
         mega-sync
         bath-royale-backup
         razer
         desktop-commander
      ];
      my.modules.desktop-commander.autoStart = true;
   };
}
