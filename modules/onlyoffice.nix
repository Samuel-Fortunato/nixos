{
   flake.modules.homeManager.onlyoffice =
      {
         config,
         lib,
         ...
      }:
      {
         programs.onlyoffice.enable = true;

         # Keep ONLYOFFICE's mutable preferences while enforcing system decorations.
         home.activation.onlyofficeSystemTitlebar = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
            configFile="${config.xdg.configHome}/onlyoffice/DesktopEditors.conf"
            if [ -f "$configFile" ]; then
              if grep -q '^titlebar=' "$configFile"; then
                run sed -i 's/^titlebar=.*/titlebar=system/' "$configFile"
              else
                run sed -i '/^\[General\]$/a titlebar=system' "$configFile"
              fi
            else
              run mkdir -p "$(dirname "$configFile")"
              run sh -c 'printf "[General]\ntitlebar=system\n" > "$1"' sh "$configFile"
            fi
         '';
      };
}
