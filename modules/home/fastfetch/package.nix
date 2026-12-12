{ pkgs, nix-wrapper-modules }:
nix-wrapper-modules.wrappers.fastfetch.wrap {
   inherit pkgs;
   settings = import ./settings.nix { inherit pkgs; };
}
