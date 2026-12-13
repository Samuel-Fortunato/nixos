{ config, ... }: {
   flake.modules.homeManager.nixos-vm = {
      imports = with config.flake.modules.homeManager; [
         common
         desktop
         fastfetch
         btop
         tmux
         kitty
         chrome
         chatgpt
         spotify
         showtime
         music-wallpaper
         zathura
         loupe
         litemdview
         thunar
         trash
         udiskie
         calculator
         seahorse
         proton-pass
      ];
      home.sessionVariables.HYPRLAND_VIRTIO_WORKAROUND = "1";
   };
}
