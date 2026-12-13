{
   config,
   lib,
   pkgs,
   ...
}:
let
   # Packages that only need a feature toggle, not a dedicated configuration module.
   apps = {
      # Command-line tools
      gh = pkgs.gh;
      btop = pkgs.btop;

      # File management
      thunar = pkgs.thunar;
      trash = pkgs.trash-cli;
      udiskie = pkgs.udiskie;

      # Web and media
      chrome = pkgs.google-chrome;
      spotify = pkgs.spotify;
      loupe = pkgs.loupe;
      showtime = pkgs.showtime;

      # Desktop and engineering utilities
      calculator = pkgs.gnome-calculator;
      seahorse = pkgs.seahorse;
      kicad = pkgs.kicad;
   };
in
{
   options.my.modules = lib.mapAttrs (name: _: {
      enable = lib.mkEnableOption name;
   }) apps;

   config.home.packages = lib.concatLists (
      lib.mapAttrsToList (name: pkg: lib.optional config.my.modules.${name}.enable pkg) apps
   );
}
