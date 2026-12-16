{ pkgs, ... }: {
   imports = [
      ./_hardware-configuration.nix
      ./_graphics.nix
      ./_virtualization.nix
      ./_power.nix
   ];

   # Host identity and networking
   networking.hostName = "nixos-laptop";

   # Bootloader and kernel
   boot = {
      kernelPackages = pkgs.linuxPackages_latest;

      loader = {
         grub = {
            enable = true;
            device = "nodev";
            efiSupport = true;
            useOSProber = false;
            extraEntries = ''
               menuentry "Windows Boot Manager" --class windows --class os {
                  insmod part_gpt
                  insmod fat
                  search --no-floppy --fs-uuid --set=root 36A0-5C16
                  chainloader /EFI/Microsoft/Boot/bootmgfw.efi
               }
            '';
            default = "0";
         };

         efi = {
            canTouchEfiVariables = true;
            efiSysMountPoint = "/boot/efi";
         };
      };
   };

   # Hardware
   hardware = {
      bluetooth = {
         enable = true;
         powerOnBoot = true;
         settings.General.ReverseServiceDiscovery = false;
      };
   };

   # System services
   services = {
      # Keep the greeter at the desktop scale regardless of DRM connector numbering.
      displayManager.noctalia-greeter.settings.output.scales =
         "Chimei Innolux Corporation N153JMA-G51 0x00000400:1";

      udev.extraRules = ''
         # LabJack U12
         SUBSYSTEM=="usb", ATTR{idVendor}=="0cd5", ATTR{idProduct}=="0001", \
           MODE="0660", GROUP="labjack"
      '';
   };

   # Programs
   programs = {
      umbriel.enable = true;
      steam.enable = true;
      gpu-screen-recorder.enable = true;
   };

   users = {
      groups.labjack = { };
      users.samuel.extraGroups = [
         "dialout"
         "input" # Noctalia Bongo Cat
         "labjack"
      ];
   };

   # Windows dual-boot partition
   fileSystems."/mnt/windows" = {
      device = "/dev/disk/by-label/Windows-SSD";
      fsType = "ntfs3";

      options = [
         "rw"
         "uid=1000"
         "gid=100"
         "umask=077"
         "windows_names"
         "nofail"
         "x-systemd.automount"
      ];
   };

   # Documentation
   documentation.man.cache.enable = true;

   # System compatibility
   system.stateVersion = "26.05";
}
