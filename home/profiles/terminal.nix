{ config, pkgs, ... }:
{
  programs.alacritty = {
    enable = true;
    settings = {
      window.padding = { x = 0; y = 0; };
      font = {
        normal.family = "AnonymicePro Nerd Font Mono";
        size = 15.0;
        offset = { y = 1; x = 1; };
      };

      colors = {
        primary = {
          background = "#0f0f0f";
          foreground = "#c6c6c9";
        };
        cursor = {
          text = "#ffffff";
          cursor = "#d32836";
        };
        selection = {
          background = "#4a141c";
          text = "#d7d7da";
        };
        normal = {
          black   = "#1d1d1e";
          red     = "#d32836";
          green   = "#d7d7da";
          yellow  = "#b9625e";
          blue    = "#979799";
          magenta = "#9c6a66";
          cyan    = "#c6c6c9";
          white   = "#b1b1b3";
        };
        bright = {
          black   = "#7d7d7f";
          red     = "#e2595c";
          green   = "#ffffff";
          yellow  = "#b9625e";
          blue    = "#b1b1b3";
          magenta = "#e2595c";
          cyan    = "#d7d7da";
          white   = "#ffffff";
        };
      };
    };
  };

  programs.zellij = {
    enable = true;

    settings = {
      theme = "vortex_mono";
      copy_command = "wl-copy";
      pane_frames = false;
      session_serialization = false;

      # First-run screens want to write to config.kdl, which is read-only here.
      show_release_notes = false;
      show_setup_screen = false;
      show_startup_tips = false;
    };

    # Alt+h/j/k/l (move) and Alt+n (new pane) are Zellij defaults.
    # Session mode moves from Ctrl+o to Alt+w: vortex uses Ctrl+o to jump back.
    extraConfig = ''
      keybinds {
          unbind "Ctrl o"
          shared_except "locked" {
              bind "Alt N" { NewTab; }
          }
          shared_except "session" "locked" {
              bind "Alt w" { SwitchToMode "Session"; }
          }
          session {
              bind "Alt w" { SwitchToMode "Normal"; }
          }
      }
    '';

    themes.vortex_mono = ./assets/zellij-vortex_mono.kdl;

    # Agent status needs no setup: Claude Code reports it to Zellij >= 0.46,
    # and the compact bar marks the tab.
    layouts.default = ''
      layout {
        default_tab_template {
          pane size=1 borderless=true {
            plugin location="compact-bar"
          }
          children
        }
        tab {
          pane command="bash" {
            args "-c" "fastfetch; exec bash"
          }
        }
      }
    '';
  };

  home.packages = [ pkgs.zip pkgs.unzip ];
}
