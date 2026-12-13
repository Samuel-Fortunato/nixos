{ config, ... }: {
   flake.modules.homeManager.profile-development.imports = with config.flake.modules.homeManager; [
      git
      lazygit
      gh
      direnv
   ];
}
