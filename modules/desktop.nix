{ config, ... }:
let
   modules = config.flake.modules;
in
{
   flake.modules.nixos.desktop =
      {
         config,
         lib,
         pkgs,
         ...
      }:
      {
         imports = with modules.nixos; [
            hyprland
            networkmanager
            noctalia-greeter
            pipewire
         ];

         networking.networkmanager.enable = lib.mkDefault true;
         hardware.graphics.enable = lib.mkDefault true;

         services = {
            pipewire.enable = lib.mkDefault true;
            accounts-daemon.enable = lib.mkDefault true;
            udisks2.enable = lib.mkDefault true;

            displayManager.noctalia-greeter.enable = lib.mkDefault true;
            gnome.gnome-keyring.enable = lib.mkDefault true;

            tumbler.enable = lib.mkDefault true;
            gvfs.enable = lib.mkDefault true;
         };
         programs.hyprland.enable = lib.mkDefault true;
         security.polkit.enable = lib.mkDefault true;

         environment.systemPackages = with pkgs; [
            wl-clipboard
            glib
         ];

      };

   flake.modules.homeManager.desktop.imports = with modules.homeManager; [
      hyprland
      noctalia
      gtk
      cursor
      fonts
      xdg
   ];
}
