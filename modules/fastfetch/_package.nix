{ pkgs, nix-wrapper-modules }:
nix-wrapper-modules.wrappers.fastfetch.wrap {
   inherit pkgs;
   settings = import ./_settings.nix { inherit pkgs; };
}
