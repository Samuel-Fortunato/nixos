{
   config,
   lib,
   flakePackages,
   ...
}:
{
   options.my.modules.fastfetch.enable = lib.mkEnableOption "Fastfetch system information";

   config = lib.mkIf config.my.modules.fastfetch.enable {
      home.packages = [ flakePackages.fastfetch ];
   };
}
