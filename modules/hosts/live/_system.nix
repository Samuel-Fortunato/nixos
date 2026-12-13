{ config, lib, pkgs, modulesPath, ... }:
{
   imports = [ (modulesPath + "/installer/cd-dvd/installation-cd-base.nix") ];

   networking.hostName = "nixos-live";
   isoImage.edition = "live";
   isoImage.prependToMenuLabel = "Boot ";
   isoImage.appendToMenuLabel = " (live recovery)";
   isoImage.squashfsCompression = "zstd -Xcompression-level 3";

   # The live environment is disposable. Do not copy any host passwords or keys.
   users.users.samuel.initialHashedPassword = "";
   services.openssh.enable = false;
   nix.gc.automatic = lib.mkForce false;
   nix.optimise.automatic = lib.mkForce false;

   # Keep the stock installer console available for recovery, and start the
   # graphical session automatically as the live desktop user.
   services.greetd.settings.initial_session = {
      user = "samuel";
      command = "${lib.getExe config.programs.uwsm.package} start -e -D Hyprland hyprland.desktop";
   };
   systemd.services.greetd = {
      after = [ "home-manager-samuel.service" ];
      requires = [ "home-manager-samuel.service" ];
   };
   # Noctalia's graphical login remains available after ending the session.
   security.pam.services.greetd.allowNullPassword = true;

   # The live desktop already has passwordless sudo. Permit GParted's
   # specific polkit action for an active, local administrator as well.
   security.polkit.extraConfig = ''
      polkit.addRule(function(action, subject) {
         if (action.id === "org.gnome.gparted" &&
             subject.local && subject.active && subject.isInGroup("wheel")) {
            return polkit.Result.YES;
         }
      });
   '';

   environment.systemPackages = with pkgs; [
      cryptsetup
      dosfstools
      e2fsprogs
      exfatprogs
      f2fs-tools
      gptfdisk
      gparted
      mesa-demos
      ntfs3g
      smartmontools
      testdisk
      usbutils
   ];
}
