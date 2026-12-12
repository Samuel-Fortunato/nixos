{
   config,
   lib,
   flakePackages,
   ...
}:
{
   options.my.modules.kitty.enable = lib.mkEnableOption "Kitty terminal";

   config = lib.mkIf config.my.modules.kitty.enable {
      home.packages = [ flakePackages.kitty ];
   };
}
