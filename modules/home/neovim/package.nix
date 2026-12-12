{ pkgs, nix-wrapper-modules }:
nix-wrapper-modules.wrappers.neovim.wrap {
   inherit pkgs;

   settings = {
       config_directory = ./config;
       aliases = [ "vi" "vim" ];
   };

   # Match the existing Home Manager provider settings.
   hosts = {
       python3.nvim-host.enable = false;
       node.nvim-host.enable = false;
       ruby.nvim-host.enable = false;
   };

   runtimePkgs = with pkgs; [
      # Language servers
      lua-language-server
      clang-tools
      basedpyright
      texlab
      nixd

      # Formatters and linters
      ruff
      nixfmt
      astyle
      shfmt

      # Development and build tools
      gcc
      cargo
      rustc
      tree-sitter
      pkg-config

      # Utilities
      git # lazy.nvim bootstrap
      ripgrep
      ghostscript
      fd
      lazygit
      trash-cli
   ];
}
