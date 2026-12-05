{
  config,
  lib,
  pkgs,
  ...
}: {
  options.my.modules.zsh.enable = lib.mkEnableOption "Zsh configuration";

  config = lib.mkIf config.my.modules.zsh.enable {
    programs.zsh = {
      enable = true;

      # Interactive navigation and Vim-style editing
      autocd = true;
      defaultKeymap = "viins";

      # Completion and command suggestions
      syntaxHighlighting.enable = true;
      autosuggestion = {
        enable = true;
        strategy = [
          "completion"
          "history"
        ];
      };

      # Persistent history without duplicate entries
      history = {
        append = true;
        expireDuplicatesFirst = true;
        extended = true;
        findNoDups = true;
        saveNoDups = true;
      };

      # Interactive shell initialization
      initContent = ''
                if [[ -o interactive ]] && command -v fastfetch >/dev/null 2>&1; then
        		    fastfetch
                fi

                setopt interactivecomments

                bindkey -M viins 'jk' vi-cmd-mode

                # Enable Bash-like relative path completion
                zstyle ':completion:*' special-dirs true
      '';

      # Everyday command shortcuts
      shellAliases = {
        ncf = "nvim ~/.config/nvim/";
        cd = "z";
        cat = "bat";
        ":q" = "exit";
      };

      siteFunctions = {
        # Copy combined stdout/stderr while preserving the original command exit status.
        copy = ''
          if (( $# == 0 )); then
            print -u2 "Usage: copy <command> [args...]"
            return 1
          fi

          if ! command -v wl-copy >/dev/null 2>&1; then
            print -u2 "copy: wl-copy is not available"
            return 1
          fi

          { "$@"; } 2>&1 | tee >(wl-copy)
          return ''${pipestatus[1]}
        '';

        # Apply Home Manager changes; activation hooks handle service reloads.
        homMan = ''
          home-manager switch "$@" || return
        '';
      };
    };

    # Shell integrations
    programs.zoxide = {
      enable = true;
      enableZshIntegration = true;
    };

    programs.fzf = {
      enable = true;
      enableZshIntegration = true;

      fileWidget.zsh = {
        command = "${pkgs.fd}/bin/fd --type f --type d --color never";

        options = [
          "--prompt 'Files> '"
          "--header 'Alt+H: Toggle hidden files'"

          "--bind 'alt-h:transform:${pkgs.writeShellScript "fzf-toggle-hidden" ''
            if [ "$FZF_PROMPT" = "Files> " ]; then
              echo "change-prompt(Hidden> )+reload(${pkgs.fd}/bin/fd --type f --type d --color never --hidden --exclude .git --exclude .cache)"
            else
              echo "change-prompt(Files> )+reload(${pkgs.fd}/bin/fd --type f --type d --color never)"
            fi
          ''}'"
        ];
      };
    };

    programs.bat.enable = true;
  };
}
