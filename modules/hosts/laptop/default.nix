{
   config,
   inputs,
   withSystem,
   ...
}:
let
   modules = config.flake.modules;
   mkHost = import ../_mk-host.nix { inherit inputs config withSystem; };
in
{
   config = mkHost {
      name = "nixos-laptop";
      system = "x86_64-linux";
      monitorName = "N153JMA-G51";
      systemModule = ./_system.nix;
      extraModules = [
         inputs.umbriel.nixosModules.default
         modules.nixos.desktop
         modules.nixos.printing
         modules.nixos.customization-lock
         modules.nixos.chrome-stayfree
         {
            my.customizationLock = {
               enable = true;
               windows = [ "09:00-23:00" ];
            };
         }
         modules.nixos.razer
         modules.nixos.ua-vpn
      ];

      homeModule = {
         imports = with modules.homeManager; [
            common
            desktop
            printing
            chrome-web-theme
            chatgpt
            spotify
            showtime
            music-wallpaper
            onlyoffice
            latex
            matlab
            kicad
            loupe
            litemdview
            trash
            udiskie
            calculator
            seahorse
            proton-pass
            codex
            mega-sync
            bath-royale-backup
            razer
            desktop-commander
            stayfree
            ua-vpn
         ];
         my.desktop-commander.autoStart = true;
         my.noctalia = {
            laptopHardware = true;
            exporter.enable = true;
         };
      };
   };
}
