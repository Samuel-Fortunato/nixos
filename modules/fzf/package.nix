{
   pkgs,
   fzf ? pkgs.fzf,
}:
(import ./file-search.nix { inherit pkgs fzf; }).yaziFzf
