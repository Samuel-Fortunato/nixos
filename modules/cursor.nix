{
   flake.modules.homeManager.cursor =
      {
         config,
         lib,
         pkgs,
         ...
      }:
      {
         home.pointerCursor = {
            enable = true;
            name = "Bibata-Modern-Ice";
            package = pkgs.bibata-cursors;
            size = 20;

            gtk.enable = config.gtk.enable;
            x11.enable = true;
            hyprcursor.enable = config.wayland.windowManager.hyprland.enable;
         };
      };
}
