{
   config,
   lib,
   pkgs,
   ...
}:
let
   cfg = config.services.snx-rs;
in
{
   options.services.snx-rs = {
      enable = lib.mkEnableOption "the SNX-RS VPN command service";
      package = lib.mkPackageOption pkgs "snx-rs" { };
   };

   config = lib.mkIf cfg.enable {
      environment.systemPackages = [ cfg.package ];
      systemd.packages = [ cfg.package ];
      # Enable the vendor unit; its executable path is fixed in the package.
      systemd.services.snx-rs.wantedBy = [ "multi-user.target" ];
   };
}
