{ pkgs }:
let
   inherit (pkgs) lib;
   # Temporarily use the upstream security fixes until nixpkgs catches up.
   snx =
      if lib.versionAtLeast pkgs.snx-rs.version "6.9.1" then
         pkgs.snx-rs
      else
         pkgs.snx-rs.overrideAttrs (
            final: prev: {
               version = "6.9.1";
               src = pkgs.fetchFromGitHub {
                  owner = "ancwrd1";
                  repo = "snx-rs";
                  tag = "v${final.version}";
                  hash = "sha256-O8MspfkmoEtduVHc6nM4N1w5oQvhX29AgMtNX6E2qRU=";
               };
               # /bin/sh in the Nix sandbox does not satisfy the trusted-path
               # fixture assumption. Keep all other PKCS#11 security tests.
               checkFlags = (prev.checkFlags or [ ]) ++ [
                  "--skip=platform::unix::tests::system_file_is_accepted_by_canonical_path"
               ];
               cargoDeps = pkgs.rustPlatform.fetchCargoVendor {
                  inherit (final) src;
                  hash = "sha256-UX7Q8XEGZjFqmhO/VxSQ8slLbXlpwWwzu3wjoaWrLig=";
               };
            }
         );
in
snx.overrideAttrs (prev: {
   nativeBuildInputs = (prev.nativeBuildInputs or [ ]) ++ [ pkgs.makeWrapper ];
   # Slint/winit dynamically loads Wayland/X11 and OpenGL libraries.
   postFixup = (prev.postFixup or "") + ''
      wrapProgram "$out/bin/snx-rs-gui" --prefix LD_LIBRARY_PATH : ${
         lib.makeLibraryPath (
            with pkgs;
            [
               wayland
               libxkbcommon
               libglvnd
               libx11
               libxcursor
               libxi
               libxrandr
            ]
         )
      }
   '';
})
