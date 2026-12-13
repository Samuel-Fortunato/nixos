{ inputs, ... }:
{
   perSystem = { pkgs, ... }: {
      packages.fastfetch = import ./_package.nix {
         inherit pkgs;
         inherit (inputs) nix-wrapper-modules;
      };
   };

   flake.modules.homeManager.fastfetch = { flakePackages, ... }: {
      home.packages = [ flakePackages.fastfetch ];
   };
}
