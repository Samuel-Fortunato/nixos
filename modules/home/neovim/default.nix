{
   config,
   lib,
   flakePackages,
   ...
}:
{
   options.my.modules.neovim.enable = lib.mkEnableOption "Neovim editor";

   config = lib.mkIf config.my.modules.neovim.enable {
      home.packages = [ flakePackages.neovim ];
      home.sessionVariables = {
         EDITOR = "nvim";
         VISUAL = "nvim";
      };
   };
}
