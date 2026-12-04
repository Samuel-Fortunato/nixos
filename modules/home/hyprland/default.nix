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
        runtimeInputs = [pkgs.coreutils pkgs.util-linux pkgs.jq];
        text = ''
          state="$XDG_RUNTIME_DIR/noctalia-bar-peek-$WAYLAND_DISPLAY"
          exec 9>"$state.lock"
          flock 9

          # Track the manual visibility, not the current animated visibility.
          socket_id=$(stat -Lc '%d:%i' "$XDG_RUNTIME_DIR/noctalia-$WAYLAND_DISPLAY.sock")
          mode=""
          held=0
          peek=0
          if [[ -f "$state" ]]; then
            read -r saved_socket mode held peek < "$state" || true
            if [[ "$saved_socket" != "$socket_id" ]]; then
              mode=""
              held=0
              peek=0
            fi
          fi
          # Migrate the original three-field runtime state.
          if [[ -z "$peek" ]]; then
            peek=0
            if [[ "$mode" == hidden && "$held" == 1 ]]; then peek=1; fi
          fi
          if [[ "$mode" != visible && "$mode" != hidden ]]; then
            visible=$(noctalia msg status | jq -r '.barVisible')
            case "$visible" in
              true) mode=visible ;;
              false) mode=hidden ;;
              *) exit 1 ;;
            esac
          fi

          msg() { noctalia msg "$@" >/dev/null; }
          panel_open() { noctalia msg status | jq -e '.panelOpen == true' >/dev/null; }
          reveal() {
            if [[ "$peek" == 0 ]]; then
              msg bar-reserve-toggle
              msg bar-show
              peek=1
            fi
          }
          hide_peek() {
            if [[ "$peek" == 1 ]]; then
              msg bar-hide
              msg bar-reserve-toggle
              peek=0
            fi
          }
          settle() {
            if [[ "$mode" == hidden && "$held" == 0 && "$peek" == 1 ]] && ! panel_open; then
              hide_peek
            fi
          }
          watch=0
          case "$1" in
            press)
              held=1
              msg bar-layer-set overlay
              if [[ "$mode" == hidden ]]; then reveal; fi
              ;;
            release)
              held=0
              # Restore native auto-layer handling even after a rapid tap.
              # Noctalia keeps an attached panel and its bar above fullscreen.
              msg bar-layer-set auto
              settle
              if [[ "$peek" == 1 ]]; then watch=1; fi
              ;;
            toggle)
              if [[ "$mode" == visible ]]; then
                mode=hidden
                if [[ "$held" == 1 ]] || panel_open; then
                  reveal
                else
                  msg bar-hide
                fi
              else
                mode=visible
                if [[ "$peek" == 1 ]]; then
                  msg bar-reserve-toggle
                  peek=0
                else
                  msg bar-show
                fi
              fi
              if [[ "$peek" == 1 && "$held" == 0 ]]; then watch=1; fi
              ;;
            panel-open)
              if [[ "$mode" == hidden ]]; then
                reveal
                # The native attachment check uses animated bar visibility.
                for _ in {1..20}; do
                  if noctalia msg status | jq -e '.barVisible == true' >/dev/null; then break; fi
                  sleep 0.02
                done
              fi
              msg panel-open control-center
              if [[ "$held" == 0 ]]; then msg bar-layer-set auto; fi
              if [[ "$peek" == 1 ]]; then watch=1; fi
              ;;
            panel-close)
              msg panel-close control-center
              settle
              if [[ "$peek" == 1 ]]; then watch=1; fi
              ;;
            settle)
              settle
              ;;
            *) exit 2 ;;
          esac
          printf '%s %s %s %s\n' "$socket_id" "$mode" "$held" "$peek" > "$state"

          # Watch only while a manually hidden bar is temporarily revealed.
          # A panel can also be dismissed by clicking outside or pressing Escape.
          if [[ "$watch" == 1 ]]; then
            (
              exec 9>&-
              exec 8>"$state.watch.lock"
              flock -n 8 || exit 0
              while sleep 0.1; do
                "$0" settle || exit 0
                read -r current_socket current_mode _ current_peek < "$state" || exit 0
                [[ "$current_socket" == "$socket_id" && "$current_mode" == hidden && "$current_peek" == 1 ]] || exit 0
              done
            ) </dev/null >/dev/null 2>&1 &
          fi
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
