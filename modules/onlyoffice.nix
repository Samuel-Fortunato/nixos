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

         xdg.mimeApps = {
            enable = true;

            defaultApplications = lib.genAttrs [
               # Microsoft Word
               "application/msword"
               "application/vnd.openxmlformats-officedocument.wordprocessingml.document"
               "application/vnd.ms-word.document.macroenabled.12"

               # Microsoft Excel
               "application/vnd.ms-excel"
               "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
               "application/vnd.ms-excel.sheet.macroenabled.12"

               # Microsoft PowerPoint
               "application/vnd.ms-powerpoint"
               "application/vnd.openxmlformats-officedocument.presentationml.presentation"
               "application/vnd.ms-powerpoint.presentation.macroenabled.12"

               # OpenDocument
               "application/vnd.oasis.opendocument.text"
               "application/vnd.oasis.opendocument.spreadsheet"
               "application/vnd.oasis.opendocument.presentation"

               # Other office formats
               "application/rtf"
               "text/rtf"
               "text/csv"
            ] (_: [ "onlyoffice-desktopeditors.desktop" ]);
         };
      };
}
