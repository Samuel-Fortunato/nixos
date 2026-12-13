{ config, ... }: {
   flake.modules.homeManager.nixos-wsl = {
      imports = with config.flake.modules.homeManager; [
         profile-cli
         profile-development
         profile-academic
      ];
   };
}
