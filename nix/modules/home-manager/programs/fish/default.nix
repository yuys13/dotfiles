{ lib, pkgs, ... }:
let
  fzf = lib.getExe pkgs.fzf;
  ghq = lib.getExe pkgs.ghq;
  git = lib.getExe pkgs.git;
in
{
  programs.fish = {
    enable = true;

    functions = {
      vi = {
        wraps = "$EDITOR";
        description = "alias vi $EDITOR";
        body = ''
          if test -z "$EDITOR"
              command vi $argv
          else
              eval $EDITOR $argv
          end
        '';
      };

      __autols = {
        onVariable = "PWD";
        description = "Automatically ls when the \\$PWD changes.";
        body = ''
          if not status --is-interactive
              return
          end

          ls
        '';
      };

      __cdf_chpwd_recent_dirs = {
        onVariable = "PWD";
        description = "Recording recent_dirs";
        body = ''
          if not status --is-interactive
              return
          end

          set -U __cdf_recent_dirs (string match -v (pwd) $__cdf_recent_dirs)
          set -U --prepend __cdf_recent_dirs (pwd)

          if test (count $__cdf_recent_dirs) -gt 500
              set -U __cdf_recent_dirs $__cdf_recent_dirs[..500]
          end
        '';
      };

      __cdf_clean_chpwd_recent_dirs = {
        description = "Filter non-existent directories from __cdf_recent_dirs";
        body = ''
          set -l filterd

          for item in $__cdf_recent_dirs
              if test -d $item
                  set -a filterd $item
              end
          end

          set __cdf_recent_dirs $filterd
        '';
      };

      cdf = {
        description = "cd to recent dir";
        body = ''
          __cdf_clean_chpwd_recent_dirs

          set --local selected_repo (printf "%s\n" $__cdf_recent_dirs | env FZF_DEFAULT_OPTS="$FZF_DEFAULT_OPTS $FZF_ALT_C_OPTS" ${fzf})
          if test -z "$selected_repo"
              commandline -f repaint
              return
          end

          commandline --replace " cd $selected_repo"
          commandline -f repaint
          commandline -f execute
        '';
      };

      __bd_list = {
        body = ''
          set -l dir (pwd)
          for i in (seq 1 20)
              set dir (dirname $dir)
              echo $dir
              if test $dir = /
                  break
              end
          end
        '';
      };

      bd = {
        description = "Quickly go back to a parent directory up in \\$PWD";
        body = ''
          set --local selected_repo (__bd_list | env FZF_DEFAULT_OPTS="$FZF_DEFAULT_OPTS $FZF_ALT_C_OPTS" ${fzf})
          if test -z "$selected_repo"
              commandline -f repaint
              return
          end

          commandline --replace " cd $selected_repo"
          commandline -f repaint
          commandline -f execute
        '';
      };

      gcd = {
        description = "Go to the top of the git repository.";
        body = ''
          set -l dir (${git} rev-parse --show-toplevel)
          if test -n "$dir"
              builtin cd $dir
          end
        '';
      };

      __ghq-fzf = {
        description = "Find and open directories using ghq and fzf";
        body = ''
          set --local selected_repo (${ghq} list -p | env FZF_DEFAULT_OPTS="$FZF_DEFAULT_OPTS $FZF_ALT_C_OPTS" ${fzf})
          if test -z "$selected_repo"
              commandline -f repaint
              return
          end

          commandline --replace " cd $selected_repo"
          commandline -f repaint
          commandline -f execute
        '';
      };

      pathed = {
        description = "Edit fish_user_paths";
        body = ''
          set -l editor
          if set -q VISUAL
              set editor $VISUAL
          else if set -q EDITOR
              set editor $EDITOR
          else if type -q vi
              set editor vi
          else
              echo 'Set your editor to $VISUAL or $EDITOR'
              return 3
          end

          set -l tempfile (mktemp)

          for p in $fish_user_paths
              echo $p >>$tempfile
          end

          if not eval $editor $tempfile
              echo "edit failed"
              return 4
          end

          set -l edited
          for p in (cat $tempfile)
              set edited $edited $p
          end

          set -U fish_user_paths $edited

          echo '$fish_user_paths'
          echo $fish_user_paths
          echo '$PATH'
          echo $PATH

          rm $tempfile
        '';
      };
    };

    binds = {
      "ghq-fzf-default" = {
        name = "\\cg";
        command = "__ghq-fzf";
      };
      "ghq-fzf-insert" = {
        name = "\\cg";
        mode = "insert";
        command = "__ghq-fzf";
      };
    };

    plugins = [
      {
        name = "tide";
        src = pkgs.fishPlugins.tide.src;
      }
    ];

    interactiveShellInit = ''
      # Workaround for tide prompt icon issue in fish 4.3+
      set -gx tide_character_vi_icon_default "❯"
    '';
  };
}
