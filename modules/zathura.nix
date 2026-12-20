{
   flake.modules.homeManager.zathura = { config, lib, ... }:
   let
      blurEnabled = config.wayland.windowManager.hyprland.enable;
      # GTK 4.24 requests no background blur by default via ext-background-effect-v1.
      # Zathura names its main GTK window "zathura": request blur through GTK
      # CSS instead of disabling the Wayland protocol for every GTK application.
      # Hyprland still controls how the blur is rendered; this does not change
      # Zathura's dynamically themed colors or background opacity.
      blurCss = ''
         window#zathura {
            backdrop-filter: blur(20px);
         }
      '';
   in
   {
      programs.zathura = {
         enable = true;

         extraConfig = lib.optionalString config.programs.noctalia.enable "include noctaliarc";

         options = {
            selection-clipboard = "clipboard";
            recolor = true;
            recolor-keephue = true;
            recolor-reverse-video = true;
         };
      };

      # Noctalia owns the mutable gtk.css; the live theme helper imports this
      # separate declarative stylesheet instead of replacing that file.
      xdg.configFile."gtk-4.0/zathura-blur.css" = lib.mkIf
         (blurEnabled && config.programs.noctalia.enable) {
            text = blurCss;
         };

      # Without Noctalia, Home Manager can manage GTK4 CSS directly.
      gtk.gtk4.extraCss = lib.mkIf (blurEnabled && !config.programs.noctalia.enable) blurCss;
   };
}
