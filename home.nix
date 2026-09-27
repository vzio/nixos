{ config, pkgs, ... }:
{
  home = {
    username = "vaz";
    homeDirectory = "/home/vaz";
    stateVersion = "26.05";
    packages = [];

    sessionVariables.NIXOS_OZONE_WL = "1";
  };

  programs.alacritty = {
    enable = true;
    settings = {
      window.padding = { x = 0; y = 0; };
      font = {
        size = 13.0;
        offset = { y = 1; x = 1; };
      };
      terminal.shell = {
        program = "${pkgs.zellij}/bin/zellij";
        args = [ "--layout" "default" "attach" "-c" "main" ];
      };

      colors = {
        primary = {
          background = "#202020";
          foreground = "#e7e7e7";
        };
        normal = {
          black   = "#202020";
          red     = "#ff7171";
          green   = "#C3E88D";
          yellow  = "#ffb45e";
          blue    = "#5f9dff";
          magenta = "#C792EA";
          cyan    = "#89DDFF";
          white   = "#e7e7e7";
        };
        bright = {
          black   = "#777777";
          red     = "#ff8a8a";
          green   = "#d5f0a2";
          yellow  = "#ffc880";
          blue    = "#85b5ff";
          magenta = "#d9b3f0";
          cyan    = "#b0e8ff";
          white   = "#ffffff";
        };
      };
    };
  };

  programs.zellij = {
    enable = true;
    settings = {
      copy_command = "wl-copy";
      pane_frames = false;
      default_layout = "compact";
    };
  };

  xdg.configFile."zellij/layouts/default.kdl".text = ''
    layout {
      pane command="bash" {
        args "-c" "fastfetch; exec bash"
      }
    }
  '';

  systemd.user.services.zellij-cleanup = {
    Unit.Description = "Kill lingering zellij sessions on shutdown";
    Install.WantedBy = [ "default.target" ];
    Service = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = "${pkgs.coreutils}/bin/true";
      ExecStop = "${pkgs.zellij}/bin/zellij kill-all-sessions -y";
    };
  };

  programs.helix = {
    enable = true;
    settings = {
      theme = "ashen";
      editor = {
        lsp = {
          display-messages = true;
          display-inlay-hints = false;
        };
        end-of-line-diagnostics = "warning";
        inline-diagnostics = {
          cursor-line = "hint";
          other-lines = "disable";
        };
      };
      keys.normal = {
        space.l = ":toggle lsp.display-inlay-hints";
      };
    };
  };

  programs.bash = {
    enable = true;
    initExtra = ''
      PS1='\[\e[34m\]\u@\h \[\e[90m\]\w \[\e[34m\]>\[\e[0m\] '
    '';
  };
}
