{ config, ... }: {
   flake.modules.homeManager.nixos-wsl = {
      imports = with config.flake.modules.homeManager; [
         common
         onlyoffice
         latex
      ];
   };
}
