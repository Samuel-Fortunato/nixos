{
   flake.modules.homeManager.litemdview =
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
               home.packages = [ pkgs.litemdview ];

               # XDG default Markdown viewer
               xdg = lib.mkIf config.xdg.mimeApps.enable {
                  desktopEntries.litemdview-viewer = {
                     name = "LiteMDview";
                     exec = "${lib.getExe pkgs.litemdview} %f";
                     mimeType = [
                        "text/markdown"
                        "text/x-markdown"
                     ];
                     categories = [ "Utility" ];
                     noDisplay = true;
                  };

                  mimeApps.defaultApplications = {
                     "text/markdown" = "litemdview-viewer.desktop";
                     "text/x-markdown" = "litemdview-viewer.desktop";
                  };
               };
            }
            (lib.optionalAttrs (options ? my.yazi) {
               my.yazi.markdown = true;
            })
         ];
      };
}
