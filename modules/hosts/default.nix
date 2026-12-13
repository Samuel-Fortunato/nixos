{
   config,
   lib,
   ...
}:
{
   # Unlike nixosConfigurations, this output has no built-in flake-parts option.
   options.flake.homeConfigurations = lib.mkOption {
      type = lib.types.attrsOf lib.types.raw;
      default = { };
      description = "Standalone Home Manager configurations.";
   };

   config.perSystem = { pkgs, system, ... }: {
      # Evaluate each Home Manager activation derivation without building it.
      checks.home-evaluations =
         builtins.deepSeq
            (lib.mapAttrsToList (_: home: home.activationPackage.drvPath) (
               lib.filterAttrs (
                  _: home: home.pkgs.stdenv.hostPlatform.system == system
               ) config.flake.homeConfigurations
            ))
            (
               pkgs.runCommand "home-evaluations" { } ''
                  touch "$out"
               ''
            );
   };
}
