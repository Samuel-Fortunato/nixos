{ ... }: {
   # Shared environments
   my.profiles = {
      cli.enable = true;
      development.enable = true;
      desktop.enable = true;
      media.enable = true;
      academic.enable = true;
   };

   # Laptop-specific features
   my.modules = {
      chrome.webTheme.enable = true;
      matlab.enable = true;
      codex.enable = true;
      mega-sync.enable = true;
      bath-royale-backup.enable = true;
      razer.enable = true;
      kicad.enable = true;
      desktop-commander = {
         enable = true;
         autoStart = true;
      };
   };
}
