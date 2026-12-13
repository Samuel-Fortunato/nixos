{ config, lib, pkgs, ... }:
let
   sharedSettings = (import ../../noctalia/_settings/config.nix { inherit pkgs; }).settings;
in
{
   xdg.configFile."home-manager".enable = false;
   home.file.".local/bin/noctalia-caffeine-lock".enable = false;
   home.sessionVariables = {
      HYPRLAND_CHATGPT_COMMAND = "google-chrome-stable --new-window https://chatgpt.com";
      HYPRLAND_MONITOR_MODE = "preferred";
      HYPRLAND_MONITOR_SCALE = "auto";
   };

   # Seed a writable, empty keyring before greetd starts. Never replace an
   # existing keyring, and never link secrets into the Nix store.
   home.activation.liveKeyring = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      keyrings=${lib.escapeShellArg "${config.xdg.dataHome}/keyrings"}
      if [ ! -e "$keyrings/default" ] && ! compgen -G "$keyrings/*.keyring" >/dev/null; then
         run install -d -m 0700 "$keyrings"
         run install -m 0600 ${pkgs.writeText "live-login.keyring" ''
            [keyring]
            display-name=Login
            ctime=0
            mtime=0
            lock-on-idle=false
            lock-after=false
         ''} "$keyrings/login.keyring"
         run install -m 0600 ${pkgs.writeText "live-keyring-default" "login"} "$keyrings/default"
      fi
   '';

   # The ISO must not inherit personal accounts or require a specific monitor.
   programs.git.settings.user = lib.mkForce { };
   programs.noctalia.settings = {
      # A passwordless live session must not offer any locking actions.
      shell.session.actions = lib.mkForce (map (action:
         if action.action == "lock" || action.command == "~/.local/bin/noctalia-caffeine-lock lock" then
            action // { enabled = false; }
         else action
      ) sharedSettings.shell.session.actions);
      hooks.session_unlocked = lib.mkForce [ ];
      hooks.started = lib.mkForce [ ];
      hooks.wallpaper_changed = lib.mkForce [ ];
      calendar.account = lib.mkForce { };
      calendar.enabled = lib.mkForce false;
      lockscreen.enabled = lib.mkForce false;
      lockscreen.lock_before_suspend = lib.mkForce false;
      idle.behavior.lock.enabled = lib.mkForce false;
      idle.behavior.lock-and-suspend.enabled = lib.mkForce false;
      desktop_widgets = {
         enabled = lib.mkForce false;
         widget = lib.mkForce { };
         widget_order = lib.mkForce [ ];
      };
      lockscreen_widgets = {
         enabled = lib.mkForce false;
         widget = lib.mkForce { };
         widget_order = lib.mkForce [ ];
      };
      theme.source = lib.mkForce "builtin";
      shell.avatar_path = lib.mkForce "";
      wallpaper.directory = lib.mkForce "";
   };
}
