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
      monitorName = "eDP-1";
      systemModule = ./_system.nix;
      extraModules = [
         inputs.umbriel.nixosModules.default
         modules.nixos.desktop
         modules.nixos.razer
      ];

      homeModule = {
         imports = with modules.homeManager; [
            common
            desktop
            fastfetch
            btop
            tmux
            kitty
            chrome
            chrome-web-theme
            chatgpt
            spotify
            showtime
            music-wallpaper
            onlyoffice
            latex
            matlab
            kicad
            zathura
            loupe
            litemdview
            thunar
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
         ];
         my.modules.desktop-commander.autoStart = true;
      };
   };
}
