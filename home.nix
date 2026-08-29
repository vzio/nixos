{ config, pkgs, ... }:
{
  home = {
    username = "vaz";
    homeDirectory = "/home/vaz";
    stateVersion = "26.05";
    packages = [];

    sessionVariables.NIXOS_OZONE_WL = "1";

    pointerCursor = {
      gtk.enable = true;
      package = pkgs.bibata-cursors;
      name = "Bibata-Modern-Classic";
      size = 24;
    };
  };

  programs.alacritty = {
    enable = true;
    settings = {
      window.padding = { x = 2; y = 2; };
      copy_command = "wl_copy";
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
        };
      };
    };
  };

  programs.zellij = {
    enable = true;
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
