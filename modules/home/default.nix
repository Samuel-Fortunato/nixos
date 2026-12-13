{ config, lib, ... }:
let
   homeModules = config.flake.modules.homeManager;
   entries = builtins.readDir ./.;

   # Register legacy modules at the same deferred-module boundary as migrated features.
   legacyModules = lib.listToAttrs (
      lib.concatMap (
         name:
         let
            path = ./. + "/${name}";
            type = entries.${name};
         in
         if
            builtins.elem name [
               "default.nix"
               "apps.nix"
               "chrome"
               "razer.nix"
            ]
         then
            [ ]
         else if type == "regular" && lib.hasSuffix ".nix" name then
            [
               {
                  name = lib.removeSuffix ".nix" name;
                  value = import path;
               }
            ]
         else if type == "directory" && builtins.pathExists (path + "/default.nix") then
            [
               {
                  inherit name;
                  value = import path;
               }
            ]
         else
            [ ]
      ) (builtins.attrNames entries)
   );

in
{
   imports = [ ./apps.nix ];
   flake.modules.homeManager = legacyModules // {
      chrome-web-theme = import ./chrome;
      base = { config, lib, ... }: {
         imports = [ homeModules.packages ];

         options.my.repositoryPath = lib.mkOption {
            type = lib.types.str;
            default = "/etc/nixos";
            description = "Path to the writable configuration checkout.";
         };

         config = {
            # Point Home Manager at the writable checkout, not a read-only Nix store copy.
            xdg.configFile."home-manager".source = config.lib.file.mkOutOfStoreSymlink config.my.repositoryPath;

            home = {
               username = "samuel";
               homeDirectory = "/home/samuel";
               backupFileExtension = "bak";
               stateVersion = "26.05";
            };
         };
      };
   };
}
