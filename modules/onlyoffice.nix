{
   flake.modules.homeManager.onlyoffice =
      {
         config,
         lib,
         ...
      }:
      {
         programs.onlyoffice.enable = true;

         # The native Home Manager settings option owns the entire Qt config file.
         # Keep its other mutable preferences (theme, paths and window geometry)
         # while declaring system decorations and independent document windows.
         home.activation.onlyofficePreferences = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
            configFile="${config.xdg.configHome}/onlyoffice/DesktopEditors.conf"
            if [ -f "$configFile" ]; then
              for setting in titlebar=system editorWindowMode=true; do
                key="''${setting%%=*}"
                if grep -qxF "$setting" "$configFile"; then
                  continue
                fi
                if grep -q "^$key=" "$configFile"; then
                  run sed -i "s/^$key=.*/$setting/" "$configFile"
                else
                  run sed -i "/^\[General\]$/a $setting" "$configFile"
                fi
              done
            else
              run mkdir -p "$(dirname "$configFile")"
              run sh -c 'printf "[General]\ntitlebar=system\neditorWindowMode=true\n" > "$1"' sh "$configFile"
            fi
         '';
      };
}
