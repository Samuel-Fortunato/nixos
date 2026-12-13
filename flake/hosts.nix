{
   inputs,
   lib,
   config,
   withSystem,
   ...
}:
let
   modules = config.flake.modules;

   # Host inventory shared by NixOS and standalone Home Manager configurations.
   hosts = {
      nixos-laptop = {
         system = "x86_64-linux";
         directory = ../hosts/laptop;
         monitorName = "eDP-1";
         extraModules = [ inputs.umbriel.nixosModules.default ];
      };
      nixos-vm = {
         system = "x86_64-linux";
         directory = ../hosts/vm;
         monitorName = "Virtual-1";
         extraModules = [ ];
      };
      nixos-wsl = {
         system = "x86_64-linux";
         directory = ../hosts/wsl;
         monitorName = "WSL";
         extraModules = [ inputs.nixos-wsl.nixosModules.default ];
      };
   };

   mkNixosHost =
      host:
      inputs.nixpkgs.lib.nixosSystem {
         inherit (host) system;
         modules = [
            ../configuration.nix
            modules.nixos.nixpkgs
            host.directory
            inputs.minegrub-theme.nixosModules.default
         ]
         ++ host.extraModules;
      };

   mkHomeHost =
      host:
      withSystem host.system (
         { pkgs, config, ... }:
         inputs.home-manager.lib.homeManagerConfiguration {
            inherit pkgs;
            modules = [
               modules.homeManager.base
               ../profiles/home
               (host.directory + "/home.nix")
               { programs.home-manager.enable = true; }
            ];
            extraSpecialArgs = {
               inherit (host) monitorName;
               flakePackages = config.packages;
            };
         }
      );

   homeHosts = lib.mapAttrs' (name: host: {
      name = "samuel@${name}";
      value = mkHomeHost host;
   }) hosts;
in
{
   systems = lib.unique (lib.mapAttrsToList (_: host: host.system) hosts);

   flake = {
      nixosConfigurations = lib.mapAttrs (_: mkNixosHost) hosts;
      homeConfigurations = homeHosts;
   };

   perSystem = { pkgs, system, ... }: {
      # Evaluate each Home Manager activation derivation without building it.
      checks.home-evaluations =
         builtins.deepSeq
            (lib.mapAttrsToList (name: _: homeHosts."samuel@${name}".activationPackage.drvPath) (
               lib.filterAttrs (_: host: host.system == system) hosts
            ))
            (
               pkgs.runCommand "home-evaluations" { } ''
                  touch "$out"
               ''
            );
   };
}
