{
  config,
  pkgs,
  lib,
  ...
}: {
  options.my.modules.hyprland.enable = lib.mkEnableOption "Hyprland user configuration";

  config = lib.mkIf config.my.modules.hyprland.enable {
    home.packages = [
      pkgs.hyprshutdown
      pkgs.brightnessctl
    ];

    wayland.windowManager.hyprland = {
      enable = true;
      package = null;
      portalPackage = null;
      systemd.enable = false;
    };

    xdg.configFile = {
      "hypr" = {
        source = ./config;
        recursive = true;
      };

      "uwsm/env".source = "${config.home.sessionVariablesPackage}/etc/profile.d/hm-session-vars.sh";

      "xdg-desktop-portal-termfilechooser/config".text = ''
        [filechooser]
        default_dir=$HOME
        open_mode=default
        save_mode=last
      '';
    };
  };
}
