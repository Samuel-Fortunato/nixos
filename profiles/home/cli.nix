{ config, ... }: {
   flake.modules.homeManager.profile-cli.imports = with config.flake.modules.homeManager; [
      neovim
      zsh
      starship
      ripgrep
      yazi
      fzf
   ];
}
