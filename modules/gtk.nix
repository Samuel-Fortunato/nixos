{
   flake.modules.homeManager.gtk =
      {
         config,
         lib,
         pkgs,
         ...
      }:
      {
         gtk = {
            enable = true;

            # Noctalia owns the GTK theme dynamically when enabled.
            theme =
               if config.programs.noctalia.enable then
                  null
               else
                  {
                     name = "adw-gtk3";
                     package = pkgs.adw-gtk3;
                  };

            iconTheme = {
               name = "Adwaita";
               package = pkgs.adwaita-icon-theme;
            };

            gtk3.extraConfig.gtk-application-prefer-dark-theme = true;
         };

         home.sessionVariables.GSK_RENDERER = "gl";
      };
}
