{
   flake.modules.homeManager.xdg =
      {
         config,
         lib,
         pkgs,
         options,
         ...
      }:
      {
         config = lib.mkMerge [
            {
               xdg = {
                  enable = true;
                  userDirs = {
                     enable = true;
                     createDirectories = true;
                     music = null;
                     projects = null;
                     publicShare = null;
                     templates = null;
                     videos = null;
                  };
                  mimeApps = {
                     enable = true;
                     defaultApplications =
                        (lib.optionalAttrs config.programs.yazi.enable {
                           "inode/mount-point" = "yazi.desktop";
                        })
                        // (lib.optionalAttrs config.programs.zathura.enable {
                           "application/pdf" = "org.pwmt.zathura.desktop";
                        });
                  };
               };
            }
            (lib.optionalAttrs (options ? my.yazi) {
               my.yazi.xdg = pkgs.xdg-utils;
            })
         ];
      };
}
