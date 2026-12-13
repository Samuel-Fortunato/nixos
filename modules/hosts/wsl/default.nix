{
   config,
   inputs,
   withSystem,
   ...
}:
let
   modules = config.flake.modules;
   mkHost = import ../_mk-host.nix { inherit inputs config withSystem; };
in
{
   config = mkHost {
      name = "nixos-wsl";
      system = "x86_64-linux";
      monitorName = "WSL";
      systemModule = ./_system.nix;
      extraModules = [
         inputs.nixos-wsl.nixosModules.default
      ];

      homeModule = {
         imports = with modules.homeManager; [
            common
            latex-minimal
            zathura
         ];
      };
   };
}
