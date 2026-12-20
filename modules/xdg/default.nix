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
                     defaultApplications = import ./_default-apps.nix {
                        inherit config lib pkgs;
                     };
                  };
               };
            }
            (lib.optionalAttrs (options ? my.yazi) {
               my.yazi.xdg = pkgs.xdg-utils;
            })
         ];
      };
}
