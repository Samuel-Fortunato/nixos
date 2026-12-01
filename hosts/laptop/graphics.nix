{pkgs, ...}: {
  # Intel GPU video acceleration
  hardware.graphics.extraPackages = [pkgs.intel-media-driver];

  # NVIDIA GPU
  services.xserver.videoDrivers = ["nvidia"];

  hardware = {
    i2c.enable = true;

    nvidia = {
      modesetting.enable = true;
      open = true;
      powerManagement.enable = false;
      moduleParams.nvidia.NVreg_UseKernelSuspendNotifiers = 1;
    };
  };

users.users.samuel.extraGroups = ["i2c"];

  environment.systemPackages = [
    pkgs.ddcutil
  ];
}
