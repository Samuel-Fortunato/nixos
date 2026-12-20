{ lib, ... }:
let
   apps = {
      gh = "gh";
      btop = "btop";
      thunar = "thunar";
      trash = "trash-cli";
      udiskie = "udiskie";
      spotify = "spotify";
      showtime = "showtime";
      calculator = "gnome-calculator";
      seahorse = "seahorse";
      kicad = "kicad";
      loupe = "loupe";
   };
in
{
   flake.modules.homeManager =
      lib.mapAttrs (_: name: { pkgs, ... }: {
         home.packages = [ pkgs.${name} ];
      }) apps;
}
