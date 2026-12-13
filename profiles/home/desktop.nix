{ config, ... }: {
   flake.modules.homeManager.profile-desktop.imports = with config.flake.modules.homeManager; [
      hyprland
      noctalia
      gtk
      cursor
      fonts
      xdg
      kitty
      thunar
      trash
      udiskie
      chrome
      chatgpt
      zathura
      loupe
      litemdview
      seahorse
      proton-pass
      calculator
   ];
}
