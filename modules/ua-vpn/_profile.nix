{
   config,
   lib,
   pkgs,
   ...
}:
let
   profile = pkgs.writeText "ua-vpn-profile" (builtins.readFile ./profile.conf);
   configureProfile = pkgs.writeShellApplication {
      name = "configure-ua-vpn-profile";
      runtimeInputs = with pkgs; [
         coreutils
         diffutils
         gawk
         gnugrep
      ];
      text = ''
         dir="$1"
         file="$dir/snx-rs.conf"
         # Refuse to overwrite a different VPN profile or an existing
         # plaintext password. Keep the existing username/UI settings.
         if [[ -L "$file" || ( -e "$file" && ! -f "$file" ) ]]; then
            echo "UA VPN: unexpected profile file type" >&2
            exit 1
         fi
         if [[ -f "$file" ]]; then
            if ! grep -Fxq 'server-name=go.ua.pt' "$file"; then
               echo "UA VPN: existing default profile is not the UA VPN" >&2
               exit 1
            fi
            if grep -Eq '^password=.+$' "$file"; then
               echo "UA VPN: remove the stored profile password before migration" >&2
               exit 1
            fi
         fi
         umask 077
         install -d -m 0700 "$dir"
         tmp="$(mktemp "$dir/.ua-vpn.XXXXXX")"
         trap 'rm -f "$tmp"' EXIT
         if [[ -f "$file" ]]; then
            awk -F= 'NR==FNR { managed[$1]=1; next } !($1 in managed)' ${profile} "$file" > "$tmp"
         fi
         cat ${profile} >> "$tmp"
         # Preserve a mutable private profile for the native GUI and keyring.
         if [[ -f "$file" ]] && cmp -s "$tmp" "$file"; then
            chmod 0600 "$file"
         else
            mv -f "$tmp" "$file"
         fi
      '';
   };
in
{
   home.activation.uaVpnProfile = lib.hm.dag.entryBetween [ "reloadSystemd" ] [ "writeBoundary" ] ''
      run ${configureProfile}/bin/configure-ua-vpn-profile "${config.xdg.configHome}/snx-rs"
   '';
}
