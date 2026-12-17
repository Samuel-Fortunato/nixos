{ pkgs, nix-wrapper-modules, vimtex }:
nix-wrapper-modules.wrappers.neovim.wrap {
   inherit pkgs;

   settings = {
      config_directory = ./config;
      aliases = [
         "vi"
         "vim"
      ];
   };

   # Match the existing Home Manager provider settings.
   hosts = {
      python3.nvim-host.enable = false;
      node.nvim-host.enable = false;
      ruby.nvim-host.enable = false;
   };

   # Let lazy.nvim load these immutable plugins without installing them.
   specs = builtins.mapAttrs (pname: data: {
      inherit pname data;
      lazy = true;
   }) (import ./_plugins.nix { inherit pkgs vimtex; });

   runtimePkgs = with pkgs; [
      # Language servers
      lua-language-server
      clang-tools
      basedpyright
      texlab
      nixd
      vscode-langservers-extracted

      # Formatters and linters
      ruff
      nixfmt
      astyle
      shfmt

      # Utilities
      git # Git integration
      ripgrep
      ghostscript
      fd
      lazygit
      trash-cli
      poppler-utils
   ];
}
