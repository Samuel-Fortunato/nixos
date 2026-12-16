# Noctalia's manually editable configuration, applied by Home Manager.
# GUI changes are synchronized here; review the Git diff before committing.
# To restore manually: $(nix-build --no-out-link ./config.nix)/bin/noctalia-restore-settings MONITOR_NAME
{
   pkgs ? import <nixpkgs> { },
}:
let
   settings = {
      "accessibility" = {
         "font_scale" = 1.0;
         "high_contrast" = false;
         "ui_scale" = 1.0;
      };
      "audio" = {
         "application_volume_sinks" = [ ];
         "colorize_icons" = false;
         "enable_notification_sounds" = true;
         "enable_overdrive" = false;
         "enable_power_sounds" = true;
         "enable_screenshot_sounds" = true;
         "enable_sounds" = true;
         "enable_volume_sounds" = false;
         "sound_theme" = "freedesktop";
         "sound_volume" = 0.5;
         "spectrum_frame_rate" = 60;
      };
      "backdrop" = {
         "blur_intensity" = 0.5;
         "enabled" = false;
         "tint_intensity" = 0.3;
      };
      "bar" = {
         "default" = {
            "auto_hide" = false;
            "auto_hide_delay_ms" = 0;
            "auto_hide_reserve_space" = false;
            "background_opacity" = 1.0;
            "border" = "outline_variant";
            "border_width" = 0.0;
            "capsule" = false;
            "capsule_border_width" = 1.0;
            "capsule_fill" = "surface_container";
            "capsule_group" = [
               {
                  "accordion" = false;
                  "accordion_direction" = "end";
                  "border_width" = 1.0;
                  "enabled" = true;
                  "fill" = "surface_container";
                  "id" = "workspace-group";
                  "members" = [
                     "workspaces"
                     "workspace-separator"
                     "special-workspaces"
                  ];
                  "opacity" = 0.0;
                  "padding" = 0.0;
                  "widget_spacing" = 0;
               }
               {
                  "accordion" = false;
                  "accordion_direction" = "start";
                  "border" = "outline_variant";
                  "border_width" = 1.0;
                  "enabled" = true;
                  "fill" = "surface_container";
                  "id" = "g1";
                  "members" = [
                     "network"
                     "bluetooth"
                     "volume"
                  ];
                  "opacity" = 1.0;
                  "padding" = 6.0;
               }
               {
                  "accordion" = false;
                  "accordion_direction" = "end";
                  "border" = "outline_variant";
                  "border_width" = 1.0;
                  "enabled" = true;
                  "fill" = "surface_container";
                  "id" = "g2";
                  "members" = [
                     "battery"
                     "notifications"
                  ];
                  "opacity" = 1.0;
                  "padding" = 6.0;
               }
            ];
            "capsule_opacity" = 1.0;
            "capsule_padding" = 6.0;
            "capsule_thickness" = 0.76;
            "center" = [
               "clock"
            ];
            "compositor_blur" = true;
            "concave_edge_corners" = true;
            "contact_shadow" = true;
            "dead_zone" = {
               "actions" = {
                  "left" = "panel-toggle control-center home";
                  "right" = "none";
               };
               "click_through" = false;
            };
            "enabled" = true;
            "end" = [
               "tray"
               "media"
               "linha"
               "group:g1"
               "group:g2"
            ];
            "font_scale" = 1.0;
            "font_weight" = 500;
            "hover_highlight" = true;
            "layer" = "overlay";
            "margin_edge" = 0;
            "margin_ends" = 0;
            "margin_opposite_edge" = 0;
            "padding" = 14;
            "panel_overlap" = 1;
            "position" = "left";
            "radius" = 0;
            "radius_bottom_left" = 0;
            "radius_bottom_right" = 0;
            "radius_top_left" = 0;
            "radius_top_right" = 0;
            "reserve_space" = true;
            "scale" = 1.4;
            "shadow" = true;
            "show_on_workspace_switch" = true;
            "show_tooltip" = true;
            "smart_auto_hide" = false;
            "start" = [
               "cat"
               "recorder"
               "group:workspace-group"
            ];
            "thickness" = 40;
            "widget_spacing" = 10;
         };
         "order" = [
            "default"
         ];
      };
      "battery" = {
         "warning_threshold" = 10;
      };
      "bluetooth" = {
         "connect_when_enabled" = false;
         "connection_notifications" = true;
      };
      "brightness" = {
         "enable_ddcutil" = true;
         "enable_scheduled_brightness" = false;
         "ignore_mmids" = [ ];
         "minimum_brightness" = 0.01;
         "scheduled_day_brightness" = 1.0;
         "scheduled_night_brightness" = 0.5;
         "sync_all_monitors" = false;
      };
      "calendar" = {
         "account" = {
            "samff2006" = {
               "calendars" = [ ];
               "client_cert_file" = "";
               "client_key_file" = "";
               "color" = "";
               "credential_source" = "secret-service";
               "name" = "";
               "password_file" = "";
               "path" = "";
               "provider" = "";
               "server_url" = "";
               "type" = "google";
               "username" = "";
            };
         };
         "dedupe_events" = false;
         "dedupe_ignore_patterns" = [ ];
         "enabled" = true;
         "event_date_format" = "%A %e %B";
         "event_time_format" = "%H:%M";
         "refresh_minutes" = 5;
         "reminders" = {
            "all_day_digest_time" = "09:00";
            "default_lead_minutes" = 10;
            "enabled" = true;
            "use_event_reminders" = false;
         };
      };
      "control_center" = {
         "calendar" = {
            "hide_past_events" = true;
            "past_events_threshold_minutes" = 0;
            "show_events_card" = true;
            "show_events_location" = false;
            "show_week_numbers" = false;
         };
         "hidden_tabs" = [
            "media"
            "calendar"
            "audio"
            "network"
            "system"
            "power"
            "notifications"
         ];
         "media" = {
            "show_visualizer" = true;
         };
         "shortcuts" = [
            {
               "type" = "wifi";
            }
            {
               "type" = "caffeine";
            }
            {
               "type" = "mic_mute";
            }
            {
               "type" = "bluetooth";
            }
            {
               "type" = "nightlight";
            }
            {
               "type" = "noctalia/screen_recorder:toggle";
            }
         ];
         "show_avatar_border" = true;
         "show_session_button" = true;
         "show_shortcut_labels" = true;
         "sidebar" = "full";
         "sidebar_section" = "compact";
         "width" = 700;
      };
      "desktop_widgets" = {
         "enabled" = true;
         "grid" = {
            "cell_size" = 64;
            "major_interval" = 4;
            "visible" = true;
         };
         "schema_version" = 2;
         "widget" = {
            "desktop-widget-0000000000000001" = {
               "box_height" = 48.0;
               "box_width" = 1560.0;
               "cx" = 984.0;
               "cy" = 1161.6;
               "enabled" = false;
               "output" = "@MONITOR@";
               "placement_height" = 1200.0;
               "placement_width" = 1920.0;
               "rotation" = 0.0;
               "settings" = {
                  "background" = false;
                  "bands" = 124;
                  "centered" = false;
                  "color_2" = "tertiary";
                  "mirrored" = false;
                  "reversed" = false;
                  "show_when_idle" = false;
               };
               "type" = "audio_visualizer";
            };
            "desktop-widget-0000000000000002" = {
               "box_height" = 0.0;
               "box_width" = 0.0;
               "cx" = 1693.2;
               "cy" = 1048.8;
               "enabled" = true;
               "output" = "@MONITOR@";
               "placement_height" = 1200.0;
               "placement_width" = 1920.0;
               "rotation" = 0.0;
               "settings" = {
                  "album_art_background" = true;
                  "album_art_blur" = 24;
                  "hide_when_no_media" = true;
               };
               "type" = "media_player";
            };
         };
         "widget_order" = [
            "desktop-widget-0000000000000001"
            "desktop-widget-0000000000000002"
         ];
      };
      "dock" = {
         "active_monitor_only" = false;
         "active_opacity" = 1.0;
         "active_scale" = 1.0;
         "auto_hide" = false;
         "auto_hide_reveal_delay_ms" = 250;
         "background_opacity" = 0.89;
         "border" = "outline_variant";
         "border_width" = 0.0;
         "colorize_icons" = false;
         "compositor_blur" = true;
         "concave_edge_corners" = true;
         "cross_axis_padding" = 8;
         "enabled" = false;
         "icon_saturation" = 1.0;
         "icon_shadow" = false;
         "icon_size" = 48;
         "inactive_opacity" = 0.85;
         "inactive_scale" = 0.85;
         "item_spacing" = 6;
         "launcher_custom_image" = "";
         "launcher_custom_image_colorize" = false;
         "launcher_icon" = "grid-dots";
         "launcher_position" = "none";
         "layer" = "top";
         "magnification" = true;
         "magnification_scale" = 1.45;
         "main_axis_padding" = 16;
         "margin_edge" = 0;
         "margin_ends" = 0;
         "pinned" = [ ];
         "position" = "bottom";
         "radius" = 16;
         "radius_bottom_left" = 16;
         "radius_bottom_right" = 16;
         "radius_top_left" = 16;
         "radius_top_right" = 16;
         "reserve_space" = true;
         "shadow" = true;
         "show_dots" = false;
         "show_instance_count" = true;
         "show_running" = true;
         "smart_auto_hide" = false;
      };
      "hooks" = {
         "battery_charging" = [ ];
         "battery_discharging" = [ ];
         "battery_percentage_changed" = [ ];
         "battery_plugged" = [ ];
         "bluetooth_disabled" = [ ];
         "bluetooth_enabled" = [ ];
         "colors_changed" = [ ];
         "logging_out" = [ ];
         "power_profile_changed" = [ ];
         "rebooting" = [ ];
         "session_locked" = [ ];
         "session_unlocked" = [
            "~/.local/bin/noctalia-caffeine-lock restore"
         ];
         "shutting_down" = [ ];
         "started" = [
            "$HOME/.nix-profile/bin/noctalia-music-wallpaper startup"
         ];
         "theme_mode_changed" = [ ];
         "wallpaper_changed" = [
            "$HOME/.nix-profile/bin/noctalia-music-wallpaper wallpaper-hook"
         ];
         "wifi_disabled" = [ ];
         "wifi_enabled" = [ ];
      };
      "hot_corners" = {
         "bottom_left" = {
            "action" = "none";
            "command" = "";
         };
         "bottom_right" = {
            "action" = "none";
            "command" = "";
         };
         "delay_ms" = 0;
         "enabled" = false;
         "top_left" = {
            "action" = "none";
            "command" = "";
         };
         "top_right" = {
            "action" = "none";
            "command" = "";
         };
      };
      "idle" = {
         "behavior" = {
            "lock" = {
               "action" = "lock";
               "command" = "";
               "enabled" = true;
               "locked_timeout" = 0.0;
               "resume_command" = "";
               "timeout" = 180.0;
            };
            "lock-and-suspend" = {
               "action" = "lock_and_suspend";
               "command" = "";
               "enabled" = true;
               "locked_timeout" = 0.0;
               "resume_command" = "";
               "timeout" = 900.0;
            };
            "screen-off" = {
               "action" = "screen_off";
               "command" = "";
               "enabled" = true;
               "locked_timeout" = 0.0;
               "resume_command" = "";
               "timeout" = 300.0;
            };
         };
         "behavior_order" = [
            "lock"
            "screen-off"
            "lock-and-suspend"
         ];
         "pre_action_fade_seconds" = 0.0;
      };
      "keybinds" = {
         "cancel" = [
            "Escape"
         ];
         "category_next" = [
            "Ctrl+Tab"
         ];
         "category_previous" = [
            "Ctrl+Shift+ISO_Left_Tab"
         ];
         "copy" = [
            "Ctrl+c"
         ];
         "delete" = [
            "Delete"
         ];
         "down" = [
            "Down"
            "Ctrl+j"
         ];
         "left" = [
            "Left"
            "Ctrl+h"
         ];
         "right" = [
            "Right"
            "Ctrl+l"
         ];
         "save" = [
            "Ctrl+s"
         ];
         "select_all" = [
            "Ctrl+a"
         ];
         "tab_next" = [
            "Tab"
         ];
         "tab_previous" = [
            "Shift+ISO_Left_Tab"
         ];
         "up" = [
            "Up"
            "Ctrl+k"
         ];
         "validate" = [
            "Return"
            "KP_Enter"
            "space"
         ];
      };
      "location" = {
         "address" = "";
         "auto_locate" = true;
         "custom_schedule" = false;
         "sunrise" = "";
         "sunset" = "";
      };
      "lockscreen" = {
         "allow_empty_password" = false;
         "blur_intensity" = 0.5;
         "blurred_desktop" = true;
         "dnd" = false;
         "edge_smoothness" = 0.3;
         "enabled" = true;
         "fingerprint" = false;
         "grace_period_seconds" = 0;
         "lock_before_suspend" = true;
         "monitors" = [ ];
         "tint_color" = "surface";
         "tint_intensity" = 0.3;
         "transition" = [
            "fade"
            "wipe"
            "disc"
            "stripes"
            "zoom"
            "honeycomb"
         ];
         "transition_duration" = 1500.0;
         "wallpaper" = "";
      };
      "lockscreen_widgets" = {
         "enabled" = true;
         "grid" = {
            "cell_size" = 64;
            "major_interval" = 4;
            "visible" = true;
         };
         "schema_version" = 2;
         "widget" = {
            "lockscreen-login-box@@MONITOR@" = {
               "box_height" = 196.0;
               "box_width" = 768.0;
               "cx" = 960.0;
               "cy" = 943.2;
               "enabled" = true;
               "output" = "@MONITOR@";
               "placement_height" = 1200.0;
               "placement_width" = 1920.0;
               "rotation" = 0.0;
               "settings" = {
                  "background_color" = "surface_container";
                  "background_opacity" = 0.88;
                  "background_radius" = 12.0;
                  "center_password_text" = true;
                  "input_opacity" = 1.0;
                  "input_radius" = 6.0;
                  "layout" = "regular";
                  "show_caps_lock" = true;
                  "show_keyboard_layout" = true;
                  "show_login_button" = true;
                  "show_media" = true;
                  "show_media_controls" = true;
                  "show_password_reveal" = true;
                  "show_session_buttons" = true;
                  "show_unlock_hint" = false;
                  "show_weather" = true;
               };
               "type" = "login_box";
            };
            "lockscreen-login-box@HDMI-A-1" = {
               "box_height" = 196.0;
               "box_width" = 810.0;
               "cx" = 960.0;
               "cy" = 898.0;
               "enabled" = true;
               "output" = "HDMI-A-1";
               "placement_height" = 1080.0;
               "placement_width" = 1920.0;
               "rotation" = 0.0;
               "settings" = {
                  "background_color" = "surface_container";
                  "background_opacity" = 0.88;
                  "background_radius" = 12.0;
                  "center_password_text" = false;
                  "input_opacity" = 1.0;
                  "input_radius" = 6.0;
                  "layout" = "regular";
                  "show_caps_lock" = true;
                  "show_keyboard_layout" = true;
                  "show_login_button" = true;
                  "show_media" = true;
                  "show_media_controls" = true;
                  "show_password_reveal" = true;
                  "show_session_buttons" = true;
                  "show_unlock_hint" = true;
                  "show_weather" = true;
               };
               "type" = "login_box";
            };
            "lockscreen-login-box@HDMI-A-2" = {
               "box_height" = 196.0;
               "box_width" = 720.0;
               "cx" = 1920.0;
               "cy" = 1723.2;
               "enabled" = true;
               "output" = "HDMI-A-2";
               "placement_height" = 2160.0;
               "placement_width" = 3840.0;
               "rotation" = 0.0;
               "settings" = {
                  "background_color" = "surface_container";
                  "background_opacity" = 0.88;
                  "background_radius" = 12.0;
                  "center_password_text" = false;
                  "input_opacity" = 1.0;
                  "input_radius" = 6.0;
                  "layout" = "regular";
                  "show_caps_lock" = true;
                  "show_keyboard_layout" = true;
                  "show_login_button" = true;
                  "show_media" = true;
                  "show_media_controls" = true;
                  "show_password_reveal" = true;
                  "show_session_buttons" = true;
                  "show_unlock_hint" = true;
                  "show_weather" = true;
               };
               "type" = "login_box";
            };
            "lockscreen-widget-0000000000000001" = {
               "box_height" = 256.0;
               "box_width" = 512.0;
               "cx" = 831.6;
               "cy" = 446.4001;
               "enabled" = true;
               "output" = "@MONITOR@";
               "placement_height" = 1200.0;
               "placement_width" = 1920.0;
               "rotation" = 0.0;
               "settings" = {
                  "background" = false;
                  "clock_style" = "digital";
               };
               "type" = "clock";
            };
            "lockscreen-widget-0000000000000002" = {
               "box_height" = 256.0;
               "box_width" = 256.0;
               "cx" = 1292.4;
               "cy" = 446.4001;
               "enabled" = true;
               "output" = "@MONITOR@";
               "placement_height" = 1200.0;
               "placement_width" = 1920.0;
               "rotation" = 0.0;
               "settings" = {
                  "background" = false;
                  "clock_style" = "analog";
               };
               "type" = "clock";
            };
         };
         "widget_order" = [
            "lockscreen-login-box@HDMI-A-2"
            "lockscreen-login-box@@MONITOR@"
            "lockscreen-widget-0000000000000001"
            "lockscreen-widget-0000000000000002"
            "lockscreen-login-box@HDMI-A-1"
         ];
      };
      "nightlight" = {
         "enabled" = true;
         "force" = false;
         "temperature_day" = 6500;
         "temperature_night" = 3000;
      };
      "notification" = {
         "background_opacity" = 0.97;
         "border" = true;
         "border_color" = "outline_variant";
         "border_width" = 1.0;
         "collapse_on_dismiss" = true;
         "colorize_icons" = false;
         "enable_daemon" = true;
         "follow_focused_output" = false;
         "group_by_app" = true;
         "history_retention_hours" = 0;
         "keep_dismissed_in_history" = false;
         "layer" = "overlay";
         "max_visible" = 0;
         "monitors" = [ ];
         "newest_on_edge" = false;
         "offset_x" = 20;
         "offset_y" = 8;
         "position" = "top_right";
         "scale" = 1.0;
         "show_actions" = true;
         "show_app_name" = true;
         "show_progress_bar" = true;
         "width" = 360;
      };
      "osd" = {
         "background_opacity" = 0.97;
         "border" = true;
         "border_color" = "outline_variant";
         "border_width" = 1.0;
         "enabled" = true;
         "follow_focused_output" = false;
         "hide_delay_ms" = 1400;
         "kinds" = {
            "bluetooth" = true;
            "brightness" = false;
            "caffeine" = true;
            "custom" = true;
            "dnd" = true;
            "keyboard_backlight" = true;
            "keyboard_layout" = true;
            "lock_keys" = true;
            "media" = true;
            "media_volume" = true;
            "nightlight" = true;
            "power_profile" = true;
            "privacy" = true;
            "volume" = true;
            "volume_input" = true;
            "volume_output" = true;
            "wifi" = true;
         };
         "monitors" = [ ];
         "offset_x" = 0;
         "offset_y" = 33;
         "orientation" = "horizontal";
         "position" = "top_center";
         "position_vertical" = "top_center";
         "scale" = 1.0;
      };
      "plugin_settings" = {
         "ashur-d/wallpaper-widget" = {
            "close_on_apply" = true;
            "hub_layer" = "overlay";
            "notify_on_change" = false;
         };
         "noctalia/screen_recorder" = {
            "audio_codec" = "aac";
            "frame_rate" = 30;
            "glyph_pending" = "player-pause-filled";
            "glyph_recording" = "player-record-filled";
            "hide_inactive" = true;
            "video_qp" = 26;
            "video_source" = "focused";
         };
         "profidev/hypr-screen-mirror" = {
            "panel_open_near_click" = true;
            "panel_placement" = "attached";
         };
         "umedbazarov/crashes" = {
            "agent_cmd" = "codex";
            "probe_agent" = false;
         };
      };
      "plugins" = {
         "auto_update" = "all";
         "enabled" = [
            "profidev/hypr-screen-mirror"
            "dunarand/tmux-provider"
            "aristides/udiskie"
            "ashur-d/wallpaper-widget"
            "noctalia/screen_recorder"
            "umedbazarov/crashes"
            "noctalia/bongocat"
            "jamesfeeder/special-workspaces"
            "omerfuyar/screen-control"
         ];
         "source" = [
            {
               "enabled" = true;
               "kind" = "git";
               "location" = "https://github.com/noctalia-dev/official-plugins";
               "name" = "official";
            }
            {
               "enabled" = true;
               "kind" = "git";
               "location" = "https://github.com/noctalia-dev/community-plugins";
               "name" = "community";
            }
         ];
      };
      "shell" = {
         "animation" = {
            "enabled" = true;
            "speed" = 1.0;
         };
         "app_icon_source" = "desktop";
         "avatar_path" = "/home/samuel/Pictures/avatar.png";
         "button_borders" = true;
         "card_borders" = true;
         "circular_avatar" = false;
         "clipboard_auto_paste" = "auto";
         "clipboard_confirm_clear_history" = true;
         "clipboard_enabled" = true;
         "clipboard_history_max_entries" = 100;
         "clipboard_image_action_command" = "";
         "clipboard_keep_from_closed_apps" = true;
         "corner_radius_scale" = 1.0;
         "date_format" = "%A, %e %b %Y";
         "disable_mipmaps" = false;
         "external_ip_enabled" = false;
         "font_family" = "sans-serif";
         "greeter_sync" = {
            "auto_sync" = true;
         };
         "input_borders" = true;
         "keyboard_layout" = { };
         "launch_apps_as_systemd_services" = true;
         "launch_apps_custom_command" = "";
         "launcher" = {
            "app_grid" = true;
            "auto_paste" = "auto";
            "categories" = false;
            "category_icons_only" = false;
            "colorize_icons" = false;
            "compact" = false;
            "default_view" = "recent";
            "dmenu" = { };
            "fetch_exchange_rates" = true;
            "ignore_mouse" = false;
            "layout" = "simple";
            "panels" = {
               "ignored" = [
                  "polkit"
                  "setup-wizard"
                  "test"
                  "launcher"
               ];
            };
            "pinned" = [ ];
            "provider_prefix" = ".";
            "search_position" = "bottom";
            "show_app_actions" = false;
            "show_app_origin_indicator" = true;
            "show_icons" = true;
            "show_navigation_labels" = true;
            "show_session_button" = true;
            "show_settings_button" = true;
            "sort_by_usage" = true;
            "track_usage" = true;
            "width" = 760;
         };
         "mpris" = {
            "blacklist" = [ ];
         };
         "niri_overview_close_on_launch_enabled" = false;
         "niri_overview_type_to_launch_enabled" = false;
         "offline_mode" = false;
         "panel" = {
            "border_color" = "outline_variant";
            "border_width" = 1.0;
            "borders" = true;
            "clipboard_placement" = "attached";
            "clipboard_position" = "center";
            "control_center_placement" = "attached";
            "control_center_position" = "auto";
            "floating_layer" = "overlay";
            "floating_offset" = 8;
            "launcher_placement" = "attached";
            "launcher_position" = "center";
            "list_item_background" = true;
            "open_near_click_clipboard" = false;
            "open_near_click_control_center" = true;
            "open_near_click_launcher" = false;
            "open_near_click_session" = false;
            "open_near_click_wallpaper" = false;
            "polkit_placement" = "floating";
            "polkit_position" = "center";
            "session_placement" = "floating";
            "session_position" = "top_center";
            "shadow" = true;
            "transparency_mode" = "soft";
            "wallpaper_placement" = "floating";
            "wallpaper_position" = "center";
            "wallpaper_show_names" = true;
         };
         "password_style" = "default";
         "polkit_agent" = true;
         "polkit_colorize_icons" = false;
         "popup_borders" = true;
         "popup_shadows" = true;
         "privacy" = {
            "cam_filter_regex" = "";
            "mic_filter_regex" = "";
            "screen_filter_regex" = "";
         };
         "readline_shortcuts" = false;
         "screen_corners" = {
            "enabled" = false;
            "size" = 32;
         };
         "screen_time_colorize_icons" = false;
         "screen_time_enabled" = true;
         "screenshot" = {
            "annotate" = false;
            "append_mode_suffix" = true;
            "confirm_region" = true;
            "copy_to_clipboard" = true;
            "delete_clears_clipboard" = true;
            "directory" = "~/Pictures/Screenshots/";
            "filename_pattern" = "";
            "format" = "png";
            "freeze_screen" = true;
            "pipe_command" = "";
            "pipe_to_command" = false;
            "quality" = 90;
            "region_border_width" = 2.0;
            "region_dim_opacity" = 0.65;
            "region_modifier" = "none";
            "remember_last_region" = false;
            "save_to_file" = true;
            "show_cursor" = false;
            "show_region_dimensions" = true;
            "show_region_hint" = true;
            "skip_annotate_on_copy_save" = false;
         };
         "session" = {
            "actions" = [
               {
                  "action" = "lock";
                  "command" = "";
                  "countdown_seconds" = 0.0;
                  "enabled" = true;
                  "glyph" = "";
                  "label" = "";
                  "lockscreen_shortcut" = "";
                  "shortcut" = "1";
                  "variant" = "default";
               }
               {
                  "action" = "command";
                  "command" = "~/.local/bin/noctalia-caffeine-lock lock";
                  "countdown_seconds" = 0.0;
                  "enabled" = true;
                  "glyph" = "caffeine-off";
                  "label" = "Caffeine Lock";
                  "lockscreen_shortcut" = "";
                  "shortcut" = "2";
                  "variant" = "default";
               }
               {
                  "action" = "lock_and_suspend";
                  "command" = "";
                  "countdown_seconds" = 0.0;
                  "enabled" = false;
                  "glyph" = "moon";
                  "label" = "Suspend";
                  "lockscreen_shortcut" = "";
                  "shortcut" = "3";
                  "variant" = "default";
               }
               {
                  "action" = "logout";
                  "command" = "hyprctl dispatch \"hl.dsp.exec_cmd('hyprshutdown')\"";
                  "countdown_seconds" = 5.0;
                  "enabled" = true;
                  "glyph" = "";
                  "label" = "";
                  "lockscreen_shortcut" = "";
                  "shortcut" = "3";
                  "variant" = "default";
               }
               {
                  "action" = "reboot";
                  "command" = "hyprctl dispatch \"hl.dsp.exec_cmd('hyprshutdown -p \\\"systemctl reboot\\\"')\"";
                  "countdown_seconds" = 5.0;
                  "enabled" = true;
                  "glyph" = "";
                  "label" = "";
                  "lockscreen_shortcut" = "";
                  "shortcut" = "4";
                  "variant" = "default";
               }
               {
                  "action" = "shutdown";
                  "command" = "hyprctl dispatch \"hl.dsp.exec_cmd('hyprshutdown -p \\\"systemctl poweroff\\\"')\"";
                  "countdown_seconds" = 5.0;
                  "enabled" = true;
                  "glyph" = "";
                  "label" = "";
                  "lockscreen_shortcut" = "";
                  "shortcut" = "5";
                  "variant" = "destructive";
               }
            ];
            "grid" = false;
            "grid_columns" = 3;
            "power" = { };
            "show_shortcuts" = true;
         };
         "settings_expand_all_groups" = false;
         "settings_show_advanced" = true;
         "settings_window_translucent" = true;
         "setup_wizard_enabled" = false;
         "shadow" = {
            "alpha" = 0.55;
            "direction" = "down";
         };
         "shared_gl_context" = true;
         "show_close_buttons" = true;
         "show_location" = true;
         "telemetry_enabled" = false;
         "time_format" = "{:%H:%M}";
         "umbriel_audio_provider_enabled" = false;
         "umbriel_overview_close_on_launch_enabled" = false;
         "umbriel_overview_type_to_launch_enabled" = false;
         "window_switcher" = {
            "colorize_icons" = false;
            "current_workspace_only" = true;
            "mru" = true;
            "show_all_outputs" = true;
            "show_app_icon" = true;
            "show_caption" = true;
            "show_count" = true;
            "style" = "carousel";
         };
      };
      "storage" = {
         "key_file" = "";
         "key_source" = "secret-service";
      };
      "system" = {
         "monitor" = {
            "cpu_freq_activity_threshold" = 2.5;
            "cpu_freq_critical_threshold" = 4.5;
            "cpu_poll_seconds" = 2.0;
            "cpu_temp_activity_threshold" = 60.0;
            "cpu_temp_critical_threshold" = 85.0;
            "cpu_temp_sensor_path" = "";
            "cpu_usage_activity_threshold" = 50.0;
            "cpu_usage_critical_threshold" = 90.0;
            "disk_free_activity_threshold" = 80.0;
            "disk_free_critical_threshold" = 95.0;
            "disk_free_pct_activity_threshold" = 80.0;
            "disk_free_pct_critical_threshold" = 95.0;
            "disk_poll_seconds" = 10.0;
            "disk_used_activity_threshold" = 80.0;
            "disk_used_critical_threshold" = 95.0;
            "disk_used_pct_activity_threshold" = 80.0;
            "disk_used_pct_critical_threshold" = 95.0;
            "enabled" = true;
            "gpu_poll_seconds" = 2.0;
            "gpu_temp_activity_threshold" = 60.0;
            "gpu_temp_critical_threshold" = 85.0;
            "gpu_usage_activity_threshold" = 50.0;
            "gpu_usage_critical_threshold" = 95.0;
            "gpu_vram_activity_threshold" = 50.0;
            "gpu_vram_critical_threshold" = 90.0;
            "memory_poll_seconds" = 2.0;
            "net_rx_activity_threshold" = 1.0;
            "net_rx_critical_threshold" = 50.0;
            "net_tx_activity_threshold" = 1.0;
            "net_tx_critical_threshold" = 50.0;
            "network_poll_seconds" = 1.0;
            "ram_pct_activity_threshold" = 60.0;
            "ram_pct_critical_threshold" = 90.0;
            "swap_pct_activity_threshold" = 20.0;
            "swap_pct_critical_threshold" = 80.0;
         };
      };
      "theme" = {
         "builtin" = "Noctalia";
         "community_palette" = "Gruvbox Material Hard";
         "custom_palette" = "";
         "mode" = "dark";
         "pure_black_dark" = false;
         "shell_mode" = "follow";
         "source" = "wallpaper";
         "sync_color_scheme" = true;
         "templates" = {
            "builtin_ids" = [
               "btop"
               "kitty"
            ];
            "community_ids" = [
               "hyprtoolkit"
               "fzf"
            ];
            "enable_builtin_templates" = true;
            "enable_community_templates" = true;
            "user" = {
               "gtk3_live" = {
                  "compare_to" = "";
                  "enabled" = true;
                  "hook_async" = false;
                  "index" = 100;
                  "input_path" = "~/.config/noctalia/templates/gtk3-live.css";
                  "output_path" = [
                     "~/.config/gtk-3.0/noctalia-live.css"
                  ];
                  "output_path_dynamic" = "";
                  "post_action" = "";
                  "post_hook" = "$HOME/.nix-profile/bin/noctalia-gtk-live {{ mode }}";
                  "pre_hook" = "";
                  "requires_path" = "";
               };
               "gtk4_live" = {
                  "compare_to" = "";
                  "enabled" = true;
                  "hook_async" = false;
                  "index" = 90;
                  "input_path" = "~/.config/noctalia/templates/gtk4-live.css";
                  "output_path" = [
                     "~/.config/gtk-4.0/noctalia-live.css"
                  ];
                  "output_path_dynamic" = "";
                  "post_action" = "";
                  "post_hook" = "";
                  "pre_hook" = "";
                  "requires_path" = "";
               };
               "hyprland_live" = {
                  "compare_to" = "";
                  "enabled" = true;
                  "hook_async" = false;
                  "index" = 80;
                  "input_path" = "~/.config/noctalia/templates/hyprland-live.lua";
                  "output_path" = [
                     "~/.config/noctalia/hyprland-live.lua"
                  ];
                  "output_path_dynamic" = "";
                  "post_action" = "";
                  "post_hook" =
                     "hyprctl eval 'local p = (os.getenv(\"XDG_CONFIG_HOME\") or os.getenv(\"HOME\") .. \"/.config\") .. \"/noctalia/hyprland-live.lua\"; local f = assert(io.open(p, \"r\")); local s = f:read(\"*a\"); f:close(); assert(load(s, \"@\" .. p))().apply_theme()'";
                  "pre_hook" = "";
                  "requires_path" = "";
               };
               "nvim_base16" = {
                  "compare_to" = "";
                  "enabled" = true;
                  "hook_async" = false;
                  "index" = 0;
                  "input_path" = "~/.config/noctalia/templates/neovim-base16.json";
                  "output_path" = [
                     "$XDG_CONFIG_HOME/nvim/base16.json"
                  ];
                  "output_path_dynamic" = "";
                  "post_action" = "";
                  "post_hook" = "pkill -SIGUSR1 -x -u $(id -u) nvim || true";
                  "pre_hook" = "";
                  "requires_path" = "";
               };
               "zathura_live" = {
                  "compare_to" = "";
                  "enabled" = true;
                  "hook_async" = false;
                  "index" = 70;
                  "input_path" = "~/.config/noctalia/templates/zathura-live";
                  "output_path" = [
                     "~/.config/zathura/noctaliarc"
                     "~/.config/zathura/theme/zathurarc"
                  ];
                  "output_path_dynamic" = "";
                  "post_action" = "";
                  "post_hook" = "$HOME/.nix-profile/bin/noctalia-zathura-live";
                  "pre_hook" = "";
                  "requires_path" = "";
               };
            };
         };
         "terminal_colors" = "palette";
         "wallpaper_scheme" = "faithful";
      };
      "wallpaper" = {
         "automation" = {
            "enabled" = false;
            "interval_seconds" = 600;
            "order" = "random";
            "pause_on_fullscreen" = false;
            "recursive" = false;
         };
         "directory" = "/home/samuel/Pictures/Wallpapers/";
         "directory_dark" = "";
         "directory_light" = "";
         "edge_smoothness" = 0.3;
         "enabled" = true;
         "fill_color" = "";
         "fill_mode" = "crop";
         "per_monitor_directories" = false;
         "sync_transitions" = true;
         "transition" = [
            "crt"
            "diamond"
            "disc"
            "fade"
            "golden"
            "honeycomb"
            "melt"
            "pixel"
            "stripes"
            "vortex"
            "wipe"
            "zoom"
         ];
         "transition_duration" = 1500.0;
         "transition_on_startup" = true;
      };
      "weather" = {
         "effects" = true;
         "enabled" = true;
         "refresh_minutes" = 30;
         "unit" = "metric";
      };
      "widget" = {
         "active_window" = {
            "colorize_icons" = false;
            "icon_size" = 14.0;
            "max_length" = 260.0;
            "min_length" = 80.0;
            "title_scroll" = "none";
            "type" = "active_window";
         };
         "battery" = {
            "font_scale" = 0.8;
            "type" = "battery";
         };
         "bluetooth" = {
            "hide_when_no_connected_device" = true;
            "peek" = true;
            "type" = "bluetooth";
         };
         "cat" = {
            "input_devices" = [
               "/dev/input/by-id/usb-ITE_Tech._Inc._ITE_Device_8258_-event-kbd"
            ];
            "type" = "noctalia/bongocat:cat";
         };
         "clock" = {
            "capsule" = false;
            "capsule_border" = "outline_variant";
            "capsule_radius" = 10;
            "scale" = 1.5;
            "type" = "clock";
         };
         "control-center" = {
            "enabled" = true;
            "type" = "control-center";
         };
         "cpu" = {
            "stat" = "cpu_usage";
            "type" = "sysmon";
         };
         "date" = {
            "format" = "{:%a %d %b}";
            "type" = "clock";
         };
         "espaco" = {
            "length" = 15;
            "type" = "spacer";
         };
         "input_volume" = {
            "device" = "input";
            "type" = "volume";
         };
         "keyboard_layout" = {
            "hide_when_single_layout" = false;
            "type" = "keyboard_layout";
         };
         "linha" = {
            "enabled" = false;
            "text" = "――";
            "type" = "text";
         };
         "lock_keys" = {
            "display" = "short";
            "hide_when_off" = false;
            "show_caps_lock" = true;
            "show_num_lock" = true;
            "show_scroll_lock" = false;
            "type" = "lock_keys";
         };
         "media" = {
            "art_size" = 22;
            "hide_when_no_media" = true;
            "max_length" = 220.0;
            "min_length" = 80.0;
            "rotate_album_art" = false;
            "title_scroll" = "none";
            "type" = "media";
         };
         "network" = {
            "font_scale" = 0.6;
            "type" = "network";
         };
         "network_rx" = {
            "stat" = "net_rx";
            "type" = "sysmon";
         };
         "network_tx" = {
            "stat" = "net_tx";
            "type" = "sysmon";
         };
         "output_volume" = {
            "device" = "output";
            "type" = "volume";
         };
         "ram" = {
            "stat" = "ram_used";
            "type" = "sysmon";
         };
         "recorder" = {
            "type" = "noctalia/screen_recorder:recorder";
         };
         "spacer" = {
            "interactive" = false;
            "type" = "spacer";
         };
         "special-workspaces" = {
            "capsule_min_width" = 0;
            "capsule_padding" = 2;
            "inactive_style" = "ghost";
            "type" = "jamesfeeder/special-workspaces:special-workspaces";
         };
         "taskbar" = {
            "colorize_icons" = false;
            "type" = "taskbar";
         };
         "temp" = {
            "stat" = "cpu_temp";
            "type" = "sysmon";
         };
         "tray" = {
            "colorize_icons" = false;
            "type" = "tray";
         };
         "volume" = {
            "font_scale" = 0.8;
            "type" = "volume";
         };
         "workspace-separator" = {
            "capsule" = false;
            "show_tooltip" = false;
            "text" = "──";
            "type" = "text";
         };
         "workspaces" = {
            "active_pill_size" = 2.0;
            "colorize_icons" = false;
            "monitors" = [
               "*"
            ];
            "type" = "workspaces";
         };
      };
   };
   settingsToml = (pkgs.formats.toml { }).generate "noctalia-settings.toml" settings;
in
(pkgs.writeShellScriptBin "noctalia-restore-settings" ''
   set -eu
   PATH=${pkgs.coreutils}/bin:$PATH
   umask 077
   if [ "$#" -ne 1 ]; then
     echo "Usage: noctalia-restore-settings MONITOR_NAME" >&2
     exit 2
   fi
   monitor="$1"
   case "$monitor" in
     ""|*[!A-Za-z0-9_.-]*)
       echo "Invalid monitor name: $monitor" >&2
       exit 2
       ;;
   esac
   if [ -n "''${NOCTALIA_STATE_HOME:-}" ]; then
     dir="$NOCTALIA_STATE_HOME/noctalia"
   elif [ -n "''${XDG_STATE_HOME:-}" ]; then
     dir="$XDG_STATE_HOME/noctalia"
   else
     dir="$HOME/.local/state/noctalia"
   fi
   mkdir -p "$dir"
   if [ -e "$dir/settings.toml" ]; then
     cp "$dir/settings.toml" "$dir/settings.toml.bak-$(date +%Y%m%d-%H%M%S)"
   fi
   tmp=$(mktemp "$dir/.settings.toml.XXXXXX")
   # config.nix is host-independent; replace its monitor placeholder at restore time.
   ${pkgs.gnused}/bin/sed "s/@MONITOR@/$monitor/g" ${settingsToml} > "$tmp"
   chmod 600 "$tmp"
   mv -f "$tmp" "$dir/settings.toml"
   touch "$dir/.setup-complete"
   echo "Noctalia settings restored. Restart Noctalia to activate plugins."
'')
// {
   inherit settings;
}
