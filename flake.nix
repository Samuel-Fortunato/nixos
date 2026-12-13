{
   description = "Samuel's NixOS configuration";

   inputs = {
      nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

      flake-parts = {
         url = "github:hercules-ci/flake-parts";
         inputs.nixpkgs-lib.follows = "nixpkgs";
      };

      nix-wrapper-modules = {
         url = "github:nix-community/nix-wrapper-modules";
         inputs.nixpkgs.follows = "nixpkgs";
      };

      home-manager = {
         url = "github:nix-community/home-manager";
         inputs.nixpkgs.follows = "nixpkgs";
      };

      umbriel.url = "github:noctalia-dev/umbriel/cachix";

      nixos-wsl = {
         url = "github:nix-community/NixOS-WSL/main";
         inputs.nixpkgs.follows = "nixpkgs";
      };

      minegrub-theme = {
         url = "github:Lxtharia/minegrub-theme/main";
         inputs.nixpkgs.follows = "nixpkgs";
      };
   };

   outputs =
      inputs:
      inputs.flake-parts.lib.mkFlake { inherit inputs; } {
         imports = [
            ./flake/hosts.nix
            inputs.flake-parts.flakeModules.modules
            ./modules/apps.nix
            ./modules/base.nix
            ./modules/bath-royale-backup.nix
            ./modules/chatgpt
            ./modules/chrome
            ./modules/codex.nix
            ./modules/common.nix
            ./modules/cursor.nix
            ./modules/desktop-commander.nix
            ./modules/desktop.nix
            ./modules/direnv.nix
            ./modules/fastfetch
            ./modules/fonts.nix
            ./modules/fzf
            ./modules/git.nix
            ./modules/grub-defaults.nix
            ./modules/gtk.nix
            ./modules/hyprland
            ./modules/kitty
            ./modules/latex.nix
            ./modules/lazygit.nix
            ./modules/litemdview.nix
            ./modules/ly.nix
            ./modules/matlab.nix
            ./modules/mega-sync.nix
            ./modules/music-wallpaper
            ./modules/neovim
            ./modules/networkmanager.nix
            ./modules/nixpkgs.nix
            ./modules/noctalia
            ./modules/onlyoffice.nix
            ./modules/pipewire.nix
            ./modules/proton-pass.nix
            ./modules/razer.nix
            ./modules/ripgrep.nix
            ./modules/starship.nix
            ./modules/tmux.nix
            ./modules/xdg.nix
            ./modules/yazi
            ./modules/zathura.nix
            ./modules/zsh.nix
         ];
      };
}
