{
   flake.modules.nixos.pipewire =
      { config, lib, ... }:
      {
         config = lib.mkIf config.services.pipewire.enable {
            services.pipewire = {
               pulse.enable = true;
               alsa.enable = true;
            };
         };
      };
}
