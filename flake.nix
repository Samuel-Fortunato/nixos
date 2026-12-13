{
   description = "Samuel's NixOS configuration";

   inputs = {
      nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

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
      {
         self,
         nixpkgs,
         home-manager,
         nix-wrapper-modules,
         umbriel,
         nixos-wsl,
         minegrub-theme,
         ...
      }:
      let
         # Host inventory shared by NixOS and standalone Home Manager configurations.
         hosts = {
            nixos-laptop = {
               system = "x86_64-linux";
               directory = ./hosts/laptop;
               monitorName = "eDP-1";
               extraModules = [ umbriel.nixosModules.default ];
            };
            nixos-vm = {
               system = "x86_64-linux";
               directory = ./hosts/vm;
               monitorName = "Virtual-1";
               extraModules = [ ];
            };
            nixos-wsl = {
               system = "x86_64-linux";
               directory = ./hosts/wsl;
               monitorName = "WSL";
               extraModules = [ nixos-wsl.nixosModules.default ];
            };
         };

         # Home Manager uses the same pinned Nixpkgs with unfree packages enabled.
         homePackages =
            system:
            import nixpkgs {
               inherit system;
               config.allowUnfree = true;
            };

         # Combine shared NixOS configuration with host-specific and external modules.
         mkNixosHost =
            host:
            nixpkgs.lib.nixosSystem {
               inherit (host) system;
               modules = [
                  ./configuration.nix
                  host.directory
                  minegrub-theme.nixosModules.default
               ]
               ++ host.extraModules;
            };

         # Build Home Manager independently of NixOS for each host.
         mkHomeHost =
            host:
            home-manager.lib.homeManagerConfiguration {
               pkgs = homePackages host.system;

               modules = [
                  ./modules/home
                  ./profiles/home
                  (host.directory + "/home.nix")
                  { programs.home-manager.enable = true; }
               ];

               extraSpecialArgs = {
                  inherit (host) monitorName;
                  flakePackages = self.packages.${host.system};
               };
            };
         # Expose standalone Home Manager configurations as user@host.
         homeHosts = nixpkgs.lib.mapAttrs' (name: host: {
            name = "samuel@${name}";
            value = mkHomeHost host;
         }) hosts;
      in
      {
         # Force evaluation of every Home Manager activation derivation without building it.
         checks.x86_64-linux.home-evaluations =
            builtins.deepSeq (nixpkgs.lib.mapAttrsToList (_: host: host.activationPackage.drvPath) homeHosts)
               (
                  (homePackages "x86_64-linux").runCommand "home-evaluations" { } ''
                     touch "$out"
                  ''
               );

         packages.x86_64-linux.fastfetch = import ./modules/home/fastfetch/package.nix {
            pkgs = homePackages "x86_64-linux";
            inherit nix-wrapper-modules;
         };

         packages.x86_64-linux.kitty = import ./modules/home/kitty/package.nix {
            pkgs = homePackages "x86_64-linux";
            inherit nix-wrapper-modules;
         };

         packages.x86_64-linux.neovim = import ./modules/home/neovim/package.nix {
            pkgs = homePackages "x86_64-linux";
            inherit nix-wrapper-modules;
         };

         packages.x86_64-linux.yazi = import ./modules/home/yazi/package.nix {
            pkgs = homePackages "x86_64-linux";
            inherit (self.packages.x86_64-linux) neovim kitty;
            xdg = (homePackages "x86_64-linux").xdg-utils;
            markdown = true;
         };

         packages.x86_64-linux.yazi-cli = import ./modules/home/yazi/package.nix {
            pkgs = homePackages "x86_64-linux";
            inherit (self.packages.x86_64-linux) neovim;
         };

         nixosConfigurations = nixpkgs.lib.mapAttrs (_: mkNixosHost) hosts;
         homeConfigurations = homeHosts;
      };
}
