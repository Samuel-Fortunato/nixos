{ config, ... }: {
   flake.modules.homeManager.profile-academic.imports = with config.flake.modules.homeManager; [
      onlyoffice
      latex
   ];
}
