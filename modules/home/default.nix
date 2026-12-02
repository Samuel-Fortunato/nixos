{config, lib, ...}: let
  entries = builtins.readDir ./.;

  # Discover top-level Nix files and directory modules with a default.nix.
  # Skip this entry point to avoid importing it recursively.
  modules = lib.concatMap (
    name:
    let
      path = ./. + "/${name}";
      type = entries.${name};
    in
    if name == "default.nix" then
      [ ]
    else if type == "regular" && lib.hasSuffix ".nix" name then
      [ path ]
    else if type == "directory" && builtins.pathExists (path + "/default.nix") then
      [ path ]
    else
      [ ]
  ) (builtins.attrNames entries);
in {
  imports = modules;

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
}
