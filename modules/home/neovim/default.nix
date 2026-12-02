{
  config,
  lib,
  pkgs,
  ...
}: {
  options.my.modules.neovim.enable = lib.mkEnableOption "Neovim editor";

  config = lib.mkIf config.my.modules.neovim.enable {
    programs.neovim = {
      enable = true;
      defaultEditor = true;
      viAlias = true;
      vimAlias = true;

      extraPackages = with pkgs; [
        # Language servers
        lua-language-server
        clang-tools
        basedpyright
        texlab
        nixd

        # Formatters and linters
        ruff
        alejandra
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
      ];
    };

    xdg.configFile."nvim" = {
      source = ./config;
      recursive = true;
      # Nix store files have fixed mtimes. Equal-length edits can otherwise
      # reuse stale Lua bytecode (vim.loader checks only size and mtime).
      onChange = ''
        cache="${config.xdg.cacheHome}/nvim/luac"
        if [ -d "$cache" ]; then
          run ${pkgs.findutils}/bin/find "$cache" -maxdepth 1 -type f -name '*%2fnvim%2flua%2f*.luac' -delete
        fi
      '';
    };

    # Personal documentation preference for all clangd projects.
    xdg.configFile."clangd/config.yaml".text = ''
      Documentation:
        CommentFormat: Doxygen
    '';

    xdg.configFile."alejandra/alejandra.toml".text = ''
      indentation = "Tabs"
    '';
  };
}
