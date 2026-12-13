{ config, ... }: {
   flake.modules.homeManager.profile-cli-extras.imports = with config.flake.modules.homeManager; [
      fastfetch
      btop
      tmux
   ];
}
