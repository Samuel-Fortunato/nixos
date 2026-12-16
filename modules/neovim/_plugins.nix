{ pkgs, vimtex }:
with pkgs.vimPlugins;
{
   "Comment.nvim" = comment-nvim;
   LuaSnip = luasnip;
   "base16-nvim" = base16-nvim;
   "blink.cmp" = blink-cmp;
   "blink.lib" = blink-lib;
   "bufferline.nvim" = bufferline-nvim;
   catppuccin = catppuccin-nvim;
   "conform.nvim" = conform-nvim;
   "flash.nvim" = flash-nvim;
   "friendly-snippets" = friendly-snippets;
   "gitsigns.nvim" = gitsigns-nvim;
   "lazy.nvim" = lazy-nvim;
   "lazydev.nvim" = lazydev-nvim;
   "lualine.nvim" = lualine-nvim;
   "matlab.nvim" = pkgs.vimUtils.buildVimPlugin {
      pname = "matlab.nvim";
      version = "0-unstable-2026-09-12";
      src = pkgs.fetchFromGitHub {
         owner = "idossha";
         repo = "matlab.nvim";
         rev = "aa069a3cb348583191551253dbc4f03abe13bcf6";
         hash = "sha256-IeW2sTwcENM+uijiRTziSJ8Xp/Z3aVKbIgc8m5y+PE8=";
      };
   };
   "mini.nvim" = mini-nvim;
   neogen = neogen;
   "noice.nvim" = noice-nvim;
   "nui.nvim" = nui-nvim;
   "nvim-autopairs" = nvim-autopairs;
   "nvim-lspconfig" = nvim-lspconfig;
   "nvim-notify" = nvim-notify;
   "nvim-treesitter" = nvim-treesitter.withPlugins (
      p: with p; [
         bash
         cmake
         c
         cpp
         csv
         desktop
         diff
         dtd
         foam
         gitignore
         git_rebase
         html
         hyprlang
         ini
         json
         kitty
         latex
         markdown
         markdown_inline
         matlab
         nix
         perl
         python
         regex
         toml
         tsv
         xml
         yaml
         zsh
      ]
   );
   "nvim-web-devicons" = nvim-web-devicons;
   "overseer.nvim" = overseer-nvim;
   "persistence.nvim" = persistence-nvim;
   "render-markdown.nvim" = render-markdown-nvim;
   "snacks.nvim" = snacks-nvim;
   "trouble.nvim" = trouble-nvim;
   vimtex = pkgs.vimPlugins.vimtex.overrideAttrs (_: {
      version = "unstable-${builtins.substring 0 8 vimtex.lastModifiedDate}";
      src = vimtex;
   });
   "which-key" = which-key-nvim;
}
