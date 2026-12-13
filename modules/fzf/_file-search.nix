{
   pkgs,
   fzf ? pkgs.fzf,
}:
let
   inherit (pkgs) lib;
   searchCommand = "${pkgs.fd}/bin/fd --type f --type d --color never";
   hiddenCommand = "${searchCommand} --hidden --exclude .git --exclude .cache";
   toggleHidden = pkgs.writeShellScript "fzf-toggle-hidden" ''
      if [ "$FZF_PROMPT" = "Files> " ]; then
        echo "change-prompt(Hidden> )+reload(${hiddenCommand})"
      else
        echo "change-prompt(Files> )+reload(${searchCommand})"
      fi
   '';
   fileArgs = [
      "--prompt=Files> "
      "--header=Alt+H: Toggle hidden files"
      "--bind=alt-h:transform:${toggleHidden}"
   ];
   # The built-in Yazi plugin pipes selected files, but inherits stdin when browsing.
   # Only enable file discovery and its toggle in the latter case.
   yaziFzf = pkgs.writeShellScriptBin "fzf" ''
      if [ -t 0 ]; then
        export FZF_DEFAULT_COMMAND=${lib.escapeShellArg searchCommand}
        exec ${lib.getExe fzf} ${lib.escapeShellArgs fileArgs} "$@"
      fi
      exec ${lib.getExe fzf} "$@"
   '';
in
{
   inherit searchCommand fileArgs yaziFzf;
}
