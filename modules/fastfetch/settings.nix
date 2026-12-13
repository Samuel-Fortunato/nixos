{ pkgs }:
let
   dim = "{#90}";
   blue = "{#34}";
   mag = "{#35}";

   key = col: label: "${dim}│ ${col}${label}";
   top = col: title: "${dim}╭─ ${col}${title} ${dim}─────────────────────";
   divide = col: title: "${dim}├─ ${col}${title} ${dim}─────────────────────";
   bottom = "${dim}╰──────────────────────────────";

in
{
   logo = {
      type = "kitty-direct";
      source = "${./NixOS.png}";
      width = 20;
      height = 10;
      preserveAspectRatio = true;
      padding = {
         top = 1;
         left = 1;
         right = 3;
      };
   };
   display.separator = "  ";
   modules = [
      {
         type = "custom";
         format = top blue "system";
      }
      {
         type = "os";
         key = key blue "os     ";
      }
      {
         type = "kernel";
         key = key blue "kernel ";
      }
      {
         type = "custom";
         key = key blue "wm     ";
         format = "Hyprland ${pkgs.hyprland.version} (Wayland)";
      }
      {
         type = "shell";
         key = key blue "shell  ";
      }
      {
         type = "terminal";
         key = key blue "term   ";
      }
      {
         type = "custom";
         format = divide mag "hardware";
      }
      {
         type = "cpu";
         key = key mag "cpu    ";
         format = "{name:-50}";
      }
      {
         type = "gpu";
         key = key mag "gpu    ";
         hideType = "integrated";
         format = "{name:-50}";
      }
      {
         type = "memory";
         key = key mag "mem    ";
      }
      {
         type = "disk";
         key = key mag "disk   ";
         folders = "/";
         format = "{size-used} / {size-total} ({size-percentage})";
      }
      {
         type = "uptime";
         key = key mag "uptime ";
      }
      {
         type = "custom";
         format = bottom;
      }
      {
         type = "colors";
         symbol = "circle";
         paddingLeft = 2;
      }
   ];
}
