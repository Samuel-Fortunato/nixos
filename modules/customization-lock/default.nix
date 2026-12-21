{ ... }:
{
   flake.modules.nixos.customization-lock =
      { config, lib, pkgs, ... }:
      let
         cfg = config.my.customizationLock;
         unit = "customization-lock";
         controller = "${pkgs.python3}/bin/python3 ${./controller.py}";
         mountArgs = lib.escapeShellArgs [
            "--path"
            "/etc/nixos"
            "--mount"
            "${lib.getBin pkgs.util-linux}/bin/mount"
         ];
         ensureLocked = "${controller} ensure-locked ${mountArgs}";
         serve = "${controller} serve ${mountArgs} " + lib.escapeShellArgs (
            [
               "--user"
               cfg.user
               "--notify"
               "${lib.getBin pkgs.libnotify}/bin/notify-send"
            ]
            ++ lib.concatMap (window: [ "--window" window ]) cfg.windows
         );
         commands = map (action: pkgs.writeShellScriptBin "config-${action}" ''
            exec ${controller} ${action} "$@"
         '') [ "unlock" "lock" "status" ];
      in
      {
         options.my.customizationLock = {
            enable = lib.mkEnableOption "time-limited editing of /etc/nixos";
            user = lib.mkOption {
               type = lib.types.str;
               default = "samuel";
               description = "Desktop user allowed to request write sessions.";
            };
            windows = lib.mkOption {
               type = lib.types.listOf (lib.types.strMatching "([01][0-9]|2[0-3]):[0-5][0-9]-(([01][0-9]|2[0-3]):[0-5][0-9]|24:00)");
               default = [ ];
               example = [ "14:00-17:00" "20:00-23:30" ];
               description = ''
                  Daily authorization windows in local time. Each wait and session
                  must fit inside one window. Use 24:00 for the end of the day.
               '';
            };
         };

         config = lib.mkIf cfg.enable {
            assertions = [
               {
                  assertion = cfg.windows != [ ] && lib.all (
                     window:
                     let endpoints = lib.splitString "-" window;
                     in builtins.lessThan (builtins.elemAt endpoints 0) (builtins.elemAt endpoints 1)
                  ) cfg.windows;
                  message = "Define at least one valid customizationLock window before enabling the lock.";
               }
               {
                  assertion = builtins.hasAttr cfg.user config.users.users;
                  message = "The customizationLock user must be a declared NixOS user.";
               }
            ];

            environment.systemPackages = commands;
            systemd.sockets.${unit} = {
               description = "Local interface for the configuration lock";
               wantedBy = [ "sockets.target" ];
               socketConfig = {
                  ListenSequentialPacket = "/run/customization-lock/control";
                  SocketUser = cfg.user;
                  SocketMode = "0600";
                  RemoveOnStop = true;
               };
            };

            systemd.services.${unit} = {
               description = "Keep the NixOS checkout read-only outside authorized sessions";
               wantedBy = [ "multi-user.target" ];
               requires = [ "${unit}.socket" ];
               after = [ "${unit}.socket" "local-fs.target" ];
               before = [ "systemd-user-sessions.service" ];
               unitConfig.StartLimitIntervalSec = 0;
               # Stopping the controller revokes the active session before a restart.
               stopIfChanged = true;
               serviceConfig = {
                  Type = "exec";
                  ExecStartPre = ensureLocked;
                  ExecStart = serve;
                  ExecStopPost = ensureLocked;
                  Restart = "on-failure";
                  RestartSec = "5s";
                  TimeoutStartSec = "10s";
                  TimeoutStopSec = "6s";
               };
            };

            systemd.services.customization-lock-sleep = {
               description = "End configuration editing before system sleep";
               wantedBy = [ "sleep.target" ];
               before = [ "sleep.target" ];
               unitConfig.StopWhenUnneeded = true;
               serviceConfig = {
                  Type = "oneshot";
                  RemainAfterExit = true;
                  ExecStart = "${controller} lock";
                  ExecStop = "${controller} lock";
                  TimeoutStartSec = "8s";
                  TimeoutStopSec = "8s";
               };
            };
         };
      };
}
