{
  config,
  pkgs,
  lib,
  ...
}: {
  options.my.modules.hyprland.enable = lib.mkEnableOption "Hyprland user configuration";

  config = lib.mkIf config.my.modules.hyprland.enable {
    home.packages = [
      pkgs.hyprshutdown
      pkgs.brightnessctl
      (pkgs.writeShellApplication {
        name = "noctalia-bar-peek";
        runtimeInputs = [pkgs.python3];
        text = ''
          exec python3 ${./bar-peek.py}
        '';
      })
      (pkgs.writeShellApplication {
        name = "hypr-ddc-brightness";
        runtimeInputs = [pkgs.coreutils pkgs.util-linux pkgs.gawk pkgs.jq pkgs.ddcutil];
        text = ''
          monitor="$1"
          serial="$2"
          step="$3"
          cache="$XDG_RUNTIME_DIR/hypr-ddc-brightness-$serial"
          exec 9>"$cache.lock"
          flock 9

          # Read once per adjustment burst; never poll after every write.
          now=$(date +%s)
          if [[ -f "$cache" ]] && (( now - $(stat -c %Y "$cache") < 15 )); then
            read -r value < "$cache"
          else
            value=$(ddcutil --sn "$serial" --terse getvcp 10 | awk '$1 == "VCP" && $2 == "10" && $3 == "C" && $5 > 0 {printf "%.0f\n", 100*$4/$5}')
          fi
          [[ "$value" =~ ^[0-9]+$ ]] || exit 1
          value=$((value + step))
          (( value < 0 )) && value=0
          (( value > 100 )) && value=100

          # Noctalia queues the hardware write; no extra DDC readback.
          if ! noctalia msg brightness-set "$monitor" "$value%" >/dev/null; then
            rm -f "$cache"
            exit 1
          fi
          printf '%s\n' "$value" > "$cache"
          payload=$(jq -cn --argjson value "$value" '{icon: (if $value < 40 then "brightness-low" else "brightness-high" end), value: "\($value)%", progress: ($value / 100)}')
          noctalia msg osd-show "$payload"
        '';
      })
    ];

    wayland.windowManager.hyprland = {
      enable = true;
      package = null;
      portalPackage = null;
      systemd.enable = false;
    };

    xdg.configFile = {
      "hypr" = {
        source = ./config;
        recursive = true;
      };

      "uwsm/env".source = "${config.home.sessionVariablesPackage}/etc/profile.d/hm-session-vars.sh";

      "xdg-desktop-portal-termfilechooser/config".text = ''
        [filechooser]
        default_dir=$HOME
        open_mode=default
        save_mode=last
      '';
    };
  };
}
