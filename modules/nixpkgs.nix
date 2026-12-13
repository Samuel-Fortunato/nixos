{ inputs, ... }:
{
   perSystem = { system, ... }: {
      _module.args.pkgs = import inputs.nixpkgs {
         inherit system;
         config.allowUnfree = true;
      };
   };

   flake.modules.nixos.nixpkgs = {
      nixpkgs.config.allowUnfree = true;
   };
}
