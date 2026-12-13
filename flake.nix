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
            ./modules/nixpkgs.nix
            ./modules/razer.nix
            ./modules/home
            ./modules/home/fastfetch/feature.nix
            ./modules/home/kitty/feature.nix
            ./modules/home/neovim/feature.nix
            ./modules/home/fzf/feature.nix
            ./modules/home/yazi/feature.nix
         ];
      };
}
