{
   flake.modules.nixos.chrome-stayfree = { ... }: {
      # Enforce StayFree without changing other extensions or browsing modes.
      environment.etc."opt/chrome/policies/managed/stayfree.json".text = builtins.toJSON {
         ExtensionSettings."elfaihghhjjoknimpccccmkioofjjfkf" = {
            installation_mode = "force_installed";
            update_url = "https://clients2.google.com/service/update2/crx";
         };
      };
   };

   flake.modules.homeManager.chrome = { pkgs, ... }: {
      home.packages = [ pkgs.google-chrome ];

      # External URL and HTML launches should get their own browser window.
      # Retain Chrome's upstream desktop ID, metadata and desktop actions.
      xdg.dataFile."applications/google-chrome.desktop".source =
         pkgs.runCommand "google-chrome-new-window.desktop" { } ''
            sed 's/^\(Exec=.*\) %U$/\1 --new-window %U/' \
               ${pkgs.google-chrome}/share/applications/google-chrome.desktop > "$out"
            grep -q '^Exec=.* --new-window %U$' "$out"
         '';
   };

   flake.modules.homeManager.chrome-web-theme =
      {
         config,
         lib,
         pkgs,
         ...
      }:
      let
         # Chrome derives its unpacked extension ID from the public key.
         extensionId = builtins.readFile ./extension-id.txt;
         host = pkgs.writeShellScript "noctalia-web-theme-host" ''
            exec ${pkgs.python3}/bin/python3 ${./native-host.py}
         '';
      in
      {
         assertions = [
            {
               assertion =
                  config.programs.noctalia.enable && builtins.elem pkgs.google-chrome config.home.packages;
               message = "Chrome web theming requires Chrome and Noctalia.";
            }
         ];

         # Chrome does not inject scripts whose symlinks resolve outside the
         # unpacked extension root. Deploy real files at a stable path instead.
         home.activation.noctaliaWebTheme = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
            target="''${XDG_CONFIG_HOME:-$HOME/.config}/noctalia-web-theme/extension"
            run mkdir -p "$target/styles"
            for file in manifest.json background.js content.js styles/google.css styles/whatsapp.css; do
              if [ -L "$target/$file" ] || ! cmp -s "${./extension}/$file" "$target/$file"; then
                run rm -f "$target/$file"
                run install -m 0644 "${./extension}/$file" "$target/$file"
              fi
            done
         '';
         xdg.configFile."google-chrome/NativeMessagingHosts/local.noctalia.web_theme.json".text =
            builtins.toJSON
               {
                  name = "local.noctalia.web_theme";
                  description = "Read-only Noctalia palette bridge";
                  path = "${host}";
                  type = "stdio";
                  allowed_origins = [ "chrome-extension://${lib.removeSuffix "\n" extensionId}/" ];
               };

      };
}
