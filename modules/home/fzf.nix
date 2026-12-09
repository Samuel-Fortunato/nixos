{
  config,
  lib,
  pkgs,
  ...
}: let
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
      exec ${lib.getExe config.programs.fzf.package} ${lib.escapeShellArgs fileArgs} "$@"
    fi
    exec ${lib.getExe config.programs.fzf.package} "$@"
  '';
in {
  options.my.modules.fzf.enable = lib.mkEnableOption "Fuzzy file finder" // {
    default = config.my.modules.zsh.enable || config.my.modules.yazi.enable;
  };

  config = lib.mkIf config.my.modules.fzf.enable {
    programs.fzf = {
      enable = true;
      enableZshIntegration = config.my.modules.zsh.enable;
      defaultCommand = searchCommand;

      fileWidget.zsh = {
        command = searchCommand;
        options = map lib.escapeShellArg fileArgs;
      };
    };

    programs.yazi.package = lib.mkIf config.my.modules.yazi.enable (pkgs.yazi.override {
      fzf = yaziFzf;
    });
  };
}
