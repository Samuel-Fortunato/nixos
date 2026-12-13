{
   perSystem = { pkgs, ... }: {
      devShells.music-wallpaper = pkgs.mkShell {
         packages = [
            (pkgs.python3.withPackages (p: [ p.pillow ]))
            pkgs.pyright
            pkgs.playerctl
         ];
      };
   };
}
