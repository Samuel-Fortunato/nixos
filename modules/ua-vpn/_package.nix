{
   fetchFromGitHub,
   fontconfig,
   lib,
   libGL,
   libx11,
   libxcursor,
   libxi,
   libxkbcommon,
   nix-update-script,
   openssl,
   pkg-config,
   rustPlatform,
   sqlite,
   versionCheckHook,
   wayland,
}:
rustPlatform.buildRustPackage (finalAttrs: {
   pname = "snx-rs";
   version = "6.9.1";

   src = fetchFromGitHub {
      owner = "ancwrd1";
      repo = "snx-rs";
      tag = "v${finalAttrs.version}";
      hash = "sha256-O8MspfkmoEtduVHc6nM4N1w5oQvhX29AgMtNX6E2qRU=";
   };

   passthru.updateScript = nix-update-script { };

   nativeBuildInputs = [
      pkg-config
   ];

   buildInputs = [
      fontconfig
      openssl
      sqlite
   ];

   checkFlags = [
      "--skip=platform::linux::net::tests::test_default_ip"
      "--skip=platform::linux::tests::test_xfrm_check"
      # Sandbox / and its system files are owned by the unmapped UID 65534,
      # not root or the build user. This one positive-path fixture cannot pass.
      "--skip=platform::unix::tests::system_file_is_accepted_by_canonical_path"
   ];

   postInstall = ''
      install -Dm644 package/snx-rs-gui.desktop -t $out/share/applications
      substituteInPlace $out/share/applications/snx-rs-gui.desktop \
        --replace-fail "/usr/bin/snx-rs-gui" "snx-rs-gui" \
        --replace-fail "Icon=network-vpn" "Icon=snx-rs"
      install -Dm644 package/wix/snx-rs.png $out/share/icons/hicolor/256x256/apps/snx-rs.png
      install -Dm644 package/snx-rs.service -t $out/lib/systemd/system
      substituteInPlace $out/lib/systemd/system/snx-rs.service \
        --replace-fail "/usr/bin/snx-rs" "$out/bin/snx-rs"
   '';

   # Slint/winit loads the display and GL libraries via dlopen.
   postFixup = ''
      patchelf --add-rpath "${
         lib.makeLibraryPath [
            wayland
            libxkbcommon
            libGL
            libx11
            libxcursor
            libxi
         ]
      }" $out/bin/snx-rs-gui
   '';

   nativeInstallCheckInputs = [
      versionCheckHook
   ];

   cargoHash = "sha256-UX7Q8XEGZjFqmhO/VxSQ8slLbXlpwWwzu3wjoaWrLig=";

   doInstallCheck = true;
   versionCheckProgram = "${placeholder "out"}/bin/snx-rs";

   meta = {
      description = "Open source Linux client for Checkpoint VPN tunnels";
      homepage = "https://github.com/ancwrd1/snx-rs";
      license = lib.licenses.agpl3Plus;
      platforms = lib.platforms.linux;
      changelog = "https://github.com/ancwrd1/snx-rs/blob/v${finalAttrs.version}/CHANGELOG.md";
      maintainers = with lib.maintainers; [
         shavyn
      ];
      mainProgram = "snx-rs";
   };
})
