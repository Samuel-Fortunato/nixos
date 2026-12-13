{
   pkgs,
   fzf ? pkgs.fzf,
}:
(import ./_file-search.nix { inherit pkgs fzf; }).yaziFzf
