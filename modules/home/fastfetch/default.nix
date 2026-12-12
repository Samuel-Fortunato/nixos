{
  pkgs,
  config,
  lib,
  ...
}:
{
  options.my.modules.fastfetch.enable = lib.mkEnableOption "Fastfetch system information";

  config = lib.mkIf config.my.modules.fastfetch.enable {
    programs.fastfetch = {
      enable = true;
      settings = import ./settings.nix {inherit pkgs;};
    };
  };
}
