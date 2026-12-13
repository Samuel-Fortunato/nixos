{ inputs, ... }:
{
   perSystem = { pkgs, ... }: {
      packages.fastfetch = import ./package.nix {
         inherit pkgs;
         inherit (inputs) nix-wrapper-modules;
      };
   };

   flake.modules.homeManager.fastfetch =
      {
         config,
         lib,
         flakePackages,
         ...
      }:
      {
         options.my.modules.fastfetch.enable = lib.mkEnableOption "Fastfetch system information";

         config = lib.mkIf config.my.modules.fastfetch.enable {
            home.packages = [ flakePackages.fastfetch ];
         };
      };
}
