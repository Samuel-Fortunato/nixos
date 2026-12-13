{ lib, sharedSettings }:
let
   # The exporter owns the canonical settings; derive a portable view without
   # rewriting its file or losing laptop-specific GUI edits.
   without = excluded: builtins.filter (value: !(builtins.elem value excluded));
   lockscreen = sharedSettings.lockscreen_widgets;
   laptopLogin = "lockscreen-login-box@HDMI-A-2";
in
sharedSettings // {
   bar = lib.mapAttrs (_: bar:
      if builtins.isAttrs bar then bar // {
         start = without [ "cat" ] bar.start;
      } else bar
   ) sharedSettings.bar;
   widget = builtins.removeAttrs sharedSettings.widget [ "cat" ];
   plugins = sharedSettings.plugins // {
      enabled = without [ "noctalia/bongocat" "omerfuyar/screen-control" ] sharedSettings.plugins.enabled;
   };
   lockscreen_widgets = lockscreen // {
      widget = builtins.removeAttrs lockscreen.widget [ laptopLogin ];
      widget_order = without [ laptopLogin ] lockscreen.widget_order;
   };
}
