{ pkgs }:
let
   settings = import ./settings.nix { inherit pkgs; };
   configFile = pkgs.writeText "fastfetch-config.json" (builtins.toJSON settings);
in
pkgs.symlinkJoin {
   name = "fastfetch-configured";
   paths = [ pkgs.fastfetch ];
   nativeBuildInputs = [ pkgs.makeWrapper ];

   postBuild = ''
      wrapProgram "$out/bin/fastfetch" --add-flags "--config ${configFile}"
   '';

   meta.mainProgram = "fastfetch";
}
