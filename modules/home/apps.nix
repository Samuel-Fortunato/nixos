{ lib, ... }:
let
   apps = {
      gh = "gh";
      btop = "btop";
      thunar = "thunar";
      trash = "trash-cli";
      udiskie = "udiskie";
      chrome = "google-chrome";
      spotify = "spotify";
      showtime = "showtime";
      calculator = "gnome-calculator";
      seahorse = "seahorse";
      kicad = "kicad";
   };
in
{
   flake.modules.homeManager =
      lib.mapAttrs (_: name: { pkgs, ... }: {
         home.packages = [ pkgs.${name} ];
      }) apps
      // {
         loupe =
            {
               config,
               lib,
               pkgs,
               ...
            }:
            {
               home.packages = [ pkgs.loupe ];
               xdg.mimeApps.defaultApplications = lib.mkIf config.xdg.mimeApps.enable (
                  lib.genAttrs [
                     "image/png"
                     "image/jpeg"
                     "image/webp"
                     "image/gif"
                     "image/svg+xml"
                     "image/tiff"
                     "image/avif"
                     "image/heic"
                     "image/bmp"
                  ] (_: "org.gnome.Loupe.desktop")
               );
            };
      };
}
