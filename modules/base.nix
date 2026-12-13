{ config, ... }:
let
   modules = config.flake.modules;
in
{
   flake.modules.nixos.base =
      {
         pkgs,
         lib,
         ...
      }:
      {
         imports = with modules.nixos; [
            grub-defaults
            ly
         ];

         # Nix and package management
         nix = {
            settings.experimental-features = [
               "nix-command"
               "flakes"
            ];

            gc = {
               automatic = true;
               dates = "weekly";
               options = "--delete-older-than 30d";
            };

            optimise = {
               automatic = true;
            };
         };

         # Boot and shutdown: show failed systemd units instead of successful status messages
         boot.kernelParams = [
            "systemd.show_status=error"
            "rd.systemd.show_status=error"
         ];

         # Localization
         time.timeZone = "Europe/Lisbon";
         i18n = {
            defaultLocale = "en_US.UTF-8";
            extraLocaleSettings.LC_TIME = "en_GB.UTF-8";
         };
         services.xserver.xkb.layout = "pt";

         # Users
         users = {
            defaultUserShell = pkgs.zsh;

            users.samuel = {
               isNormalUser = true;
               extraGroups = [ "wheel" ];
            };
         };

         # Shell and editor
         programs = {
            zsh.enable = true;

            neovim = {
               enable = true;
               defaultEditor = true;
               viAlias = true;
               vimAlias = true;
            };
         };

         # Expose Zsh site functions and completions in the system profile
         environment.pathsToLink = [ "/share/zsh" ];
      };

   flake.modules.homeManager.base =
      {
         config,
         lib,
         pkgs,
         ...
      }:
      {
         options.my.repositoryPath = lib.mkOption {
            type = lib.types.str;
            default = "/etc/nixos";
            description = "Path to the writable configuration checkout.";
         };

         config = {
            xdg.configFile."home-manager".source = config.lib.file.mkOutOfStoreSymlink config.my.repositoryPath;
            home = {
               username = "samuel";
               homeDirectory = "/home/samuel";
               backupFileExtension = "bak";
               stateVersion = "26.05";
               packages = with pkgs; [
                  tree
                  noto-fonts
               ];
            };
         };
      };
}
