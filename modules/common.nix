{ config, ... }:
{
   flake.modules.homeManager.common.imports = with config.flake.modules.homeManager; [
      neovim
      zsh
      starship
      ripgrep
      yazi
      fzf
      git
      lazygit
      gh
      direnv
      btop
      tmux
   ];
}
