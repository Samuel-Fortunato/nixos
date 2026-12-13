{
   flake.modules.homeManager.zathura = { config, lib, ... }: {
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
   };
}
