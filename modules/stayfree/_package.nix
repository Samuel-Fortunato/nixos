{ lib, fetchurl, appimageTools, runCommand, asar, nodejs, hyprland, patch }:
let
   pname = "stayfree";
   version = "3.8.15";
   src = fetchurl {
      url = "https://github.com/stayfree-app/desktop-releases/releases/download/v${version}/stayfree-linux-x86_64.AppImage";
      hash = "sha256-bWGyCOXrWjGpgOpSMDE4YrjVysGRop4WqKHuYUAYKmM=";
   };
   extracted = appimageTools.extract { inherit pname version src; };
   contents = runCommand "stayfree-${version}-patched" {
      nativeBuildInputs = [ asar nodejs patch ];
   } ''
      cp -r ${extracted} "$out"
      chmod -R u+w "$out"
      asar extract "$out/resources/app.asar" app
      cd app
      patch -p1 < ${./hyprland.patch}
      patch -p1 < ${./main.patch}
      node --check out/index.js
      node --check node_modules/get-windows/lib/linux.js
      cd ..
      asar pack --unpack-dir '{node_modules,resources}' app app.asar
      cp app.asar "$out/resources/app.asar"
      cp -r app.asar.unpacked/. "$out/resources/app.asar.unpacked/"
   '';
in
appimageTools.wrapAppImage {
   inherit pname version src contents;
   extraPkgs = _: [ hyprland ];
   extraInstallCommands = ''
      install -Dm644 ${extracted}/stayfree-desktop.desktop "$out/share/applications/stayfree.desktop"
      substituteInPlace "$out/share/applications/stayfree.desktop" --replace-fail 'Exec=AppRun --no-sandbox %U' 'Exec=stayfree %U'
      cp -r ${extracted}/usr/share/icons "$out/share/"
   '';
   meta = {
      description = "Application usage monitor with Hyprland support";
      mainProgram = "stayfree";
      platforms = [ "x86_64-linux" ];
      license = lib.licenses.unfree;
   };
}
