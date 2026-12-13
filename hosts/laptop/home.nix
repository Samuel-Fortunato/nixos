{ config, ... }: {
   flake.modules.homeManager.nixos-laptop = {
      imports = with config.flake.modules.homeManager; [
         profile-cli
         profile-cli-extras
         profile-development
         profile-desktop
         profile-media
         profile-academic
         chrome-web-theme
         matlab
         codex
         mega-sync
         bath-royale-backup
         razer
         kicad
         desktop-commander
      ];
      my.modules.desktop-commander.autoStart = true;
   };
}
