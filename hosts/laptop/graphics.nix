{ pkgs, ... }: {
   # Intel integrated GPU: VA-API video acceleration
   hardware.graphics.extraPackages = [ pkgs.intel-media-driver ];

   # NVIDIA discrete GPU
   services.xserver.videoDrivers = [ "nvidia" ];

   hardware.nvidia = {
      modesetting.enable = true;
      open = true;

      # Use kernel suspend notifiers instead of the NVIDIA systemd sleep services
      powerManagement.enable = false;
      moduleParams.nvidia.NVreg_UseKernelSuspendNotifiers = 1;
   };

   # External monitor brightness control over DDC/CI
   hardware.i2c.enable = true;
   users.users.samuel.extraGroups = [ "i2c" ];
   environment.systemPackages = [ pkgs.ddcutil ];
}
