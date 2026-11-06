{ config, lib, pkgs, ... }:

{
  home.sessionVariables.EDITOR = "vim";

  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "nova";
        email = "nova@zlowl.net";
      };
      init.defaultBranch = "main";
      pull.rebase = true;
      push.autoSetupRemote = true;
      core.editor = "vim";
    };
  };

  programs.bash = {
    enable = true;
    shellAliases = {
      ll = "ls -lah";
      rebuild = "sudo nixos-rebuild switch --flake /etc/nixos#ceil";
      wp = "nasa-wallpaper fetch";
    };
  };

  programs.oh-my-posh = {
    enable = true;
    enableBashIntegration = true;
    settings = {
      "$schema" = "https://raw.githubusercontent.com/JanDeDobbeleer/oh-my-posh/main/themes/schema.json";
      version = 3;
      final_space = true;
      console_title_template = "{{ .Folder }}";
      blocks = [
        {
          type = "prompt";
          alignment = "left";
          segments = [
            {
              type = "path";
              style = "plain";
              foreground = "blue";
              template = "{{ .Path }}";
              properties = {
                style = "full";
                home_icon = "~";
              };
            }
            {
              type = "git";
              style = "plain";
              foreground = "magenta";
              template = " {{ .HEAD }}{{ if or .Working.Changed .Staging.Changed }} *{{ end }}";
              properties = {
                fetch_status = true;
                branch_icon = "";
              };
            }
            {
              type = "nix-shell";
              style = "plain";
              foreground = "cyan";
              template = " nix";
            }
          ];
        }
        {
          type = "rprompt";
          segments = [
            {
              type = "python";
              style = "plain";
              foreground = "yellow";
              template = "{{ if .Venv }}{{ .Venv }}{{ end }}";
              properties.fetch_version = false;
            }
            {
              type = "executiontime";
              style = "plain";
              foreground = "darkGray";
              template = "{{ .FormattedMs }}";
              properties = {
                threshold = 3000;
                style = "round";
              };
            }
          ];
        }
        {
          type = "prompt";
          alignment = "left";
          newline = true;
          segments = [
            {
              type = "text";
              style = "plain";
              foreground = "green";
              foreground_templates = [ "{{ if gt .Code 0 }}red{{ end }}" ];
              template = ">";
            }
          ];
        }
      ];
    };
  };
}
