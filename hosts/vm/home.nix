{ config, ... }: {
   flake.modules.homeManager.nixos-vm = {
      imports = with config.flake.modules.homeManager; [
         profile-cli
         profile-cli-extras
         profile-desktop
         profile-media
         profile-development
      ];
      home.sessionVariables.HYPRLAND_VIRTIO_WORKAROUND = "1";
   };
}
