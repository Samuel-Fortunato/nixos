{ pkgs, nix-wrapper-modules }:
let
   settings = import ./_settings.nix { inherit pkgs; };

in
nix-wrapper-modules.wrappers.fastfetch.wrap {
   inherit pkgs settings;

   runShell = [
      ''
         # Avoid slow graphics passthrough in tmux and unsupported graphics in Neovim.
         if [[ -t 1 && ( "''${TERM-}" != xterm-kitty || -n "''${NVIM-}" ) ]]; then
            set -- --logo-type builtin --logo nixos_small "$@"
         fi
      ''
   ];
}
