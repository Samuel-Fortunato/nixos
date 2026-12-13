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
      name = "nixos-vm";
      system = "x86_64-linux";
      monitorName = "Virtual-1";
      systemModule = ./_system.nix;
      extraModules = [
         modules.nixos.desktop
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
            chatgpt
            spotify
            showtime
            music-wallpaper
            zathura
            loupe
            litemdview
            thunar
            trash
            udiskie
            calculator
            seahorse
            proton-pass
         ];
         home.sessionVariables.HYPRLAND_VIRTIO_WORKAROUND = "1";
      };
   };
}
