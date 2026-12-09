{
   pkgs,
   lib,
   ...
}:
{
   # Shared modules and profiles
   imports = builtins.filter (path: lib.hasSuffix ".nix" (toString path)) (
      lib.filesystem.listFilesRecursive ./modules/nixos
      ++ lib.filesystem.listFilesRecursive ./profiles/nixos
   );

   # Nix and package management
   nixpkgs.config.allowUnfree = true;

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
}
