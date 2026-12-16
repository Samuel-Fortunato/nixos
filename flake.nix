{
   description = "Samuel's NixOS configuration";

   inputs = {
      nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

      vimtex = {
         url = "github:lervag/vimtex/master";
         flake = false;
      };

      flake-parts = {
         url = "github:hercules-ci/flake-parts";
         inputs.nixpkgs-lib.follows = "nixpkgs";
      };

      import-tree.url = "github:vic/import-tree";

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
            inputs.flake-parts.flakeModules.modules
            (inputs.import-tree ./modules)
         ];
      };
}
