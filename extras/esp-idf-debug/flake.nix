{
   description = "Shared ESP-IDF development environment for SEA projects";

   inputs.esp-dev.url = "github:Cbeck527/esp-idf-nix/a00f59d98fdb35d4c3accaea586f7760c968c56f";

   outputs =
      { esp-dev, ... }:
      let
         system = "x86_64-linux";
         version = "6.1";
         upstreamTools = builtins.fromJSON (
            builtins.readFile esp-dev.lib.knownVersions.${version}.toolsJsonPath
         );

         # Keep ESP-Clangd 22 for Doxygen documentation in Neovim.
         clangdVersion = {
            name = "esp-22.1.4_20260825";
            status = "recommended";
            linux-amd64 = {
               url = "https://github.com/espressif/llvm-project/releases/download/esp-22.1.4_20260825/clangd-esp-22.1.4_20260825-x86_64-linux-gnu.tar.xz";
               sha256 = "b467908e16c367d6ea7da824a539cb3d5b3edafb94b15a26e7fb1246e3f9dca5";
            };
         };

         # Keep only tools applicable to the ESP32-C6 or all targets.
         selectedTools = builtins.filter (
            tool: builtins.elem "esp32c6" tool.supported_targets || builtins.elem "all" tool.supported_targets
         ) upstreamTools.tools;

         toolsJson = upstreamTools // {
            tools = map (
               tool: if tool.name == "esp-clangd" then tool // { versions = [ clangdVersion ]; } else tool
            ) selectedTools;
         };

         idfEnv = esp-dev.lib.mkEspIdfEnv { inherit system version toolsJson; };
         pkgs = esp-dev.inputs.nixpkgs.legacyPackages.${system};

         # Use the standalone DAP entry point from the published CDT extension.
         # No VS Code installation or mutable global npm packages are required.
         cdtAdapter = pkgs.runCommand "cdt-gdb-target-adapter-3.0.0" {
            nativeBuildInputs = [ pkgs.unzip pkgs.makeWrapper ];
            src = pkgs.fetchurl {
               url = "https://open-vsx.org/api/eclipse-cdt/cdt-gdb-vscode/3.0.0/file/eclipse-cdt.cdt-gdb-vscode-3.0.0.vsix";
               hash = "sha256-oZAKh9c/JyPhvcpZW6lFwp2RdV2kqsi8x84JNzputPY=";
            };
         } ''
            mkdir -p "$out/lib" "$out/bin"
            unzip -q "$src" 'extension/node_modules/*' -d "$out/lib"
            makeWrapper ${pkgs.nodejs}/bin/node "$out/bin/cdtDebugTargetAdapter" \
               --add-flags "$out/lib/extension/node_modules/cdt-gdb-adapter/dist/debugTargetAdapter.js" \
               --prefix LD_LIBRARY_PATH : "${pkgs.lib.makeLibraryPath [ pkgs.stdenv.cc.cc.lib ]}"
         '';
      in
      {
         devShells.${system}.default = idfEnv.devShells.full.overrideAttrs (old: {
            nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ cdtAdapter ];
            shellHook =
               builtins.replaceStrings
                  [ "xtensa-esp-elf-gcc --version" ]
                  [ "xtensa-esp-elf-gcc --version 2>/dev/null" ]
                  old.shellHook;
         });
      };
}
