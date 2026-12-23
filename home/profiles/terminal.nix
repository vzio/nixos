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

    # Every Zellij key uses Alt, so Ctrl always reaches the program in the pane.
    # Alt+h/j/k/l (move), Alt+n (new pane) and Alt+f (floating) are defaults.
    # Modes keep their default letter except resize (n -> r), move (h -> m) and
    # session (o -> w), whose Alt keys are taken; pane grouping moves p -> v.
    extraConfig = ''
      keybinds {
          unbind "Ctrl b" "Ctrl c" "Ctrl f" "Ctrl g" "Ctrl h" "Ctrl n" "Ctrl o" "Ctrl p" "Ctrl q" "Ctrl s" "Ctrl t"
          shared_except "locked" {
              bind "Alt N" { NewTab; }
              bind "Alt g" { SwitchToMode "Locked"; }
              bind "Alt q" { Quit; }
              bind "Alt v" { TogglePaneInGroup; }
              bind "Alt V" { ToggleGroupMarking; }
              bind "Alt p" { SwitchToMode "Pane"; }
              bind "Alt t" { SwitchToMode "Tab"; }
              bind "Alt r" { SwitchToMode "Resize"; }
              bind "Alt m" { SwitchToMode "Move"; }
              bind "Alt s" { SwitchToMode "Scroll"; }
              bind "Alt w" { SwitchToMode "Session"; }
              bind "Alt b" { SwitchToMode "Tmux"; }
              unbind "Alt P"
          }
          // the same key leaves the mode again
          locked { bind "Alt g" { SwitchToMode "Normal"; }; }
          pane { bind "Alt p" { SwitchToMode "Normal"; }; }
          tab { bind "Alt t" { SwitchToMode "Normal"; }; }
          resize { bind "Alt r" { SwitchToMode "Normal"; }; }
          move { bind "Alt m" { SwitchToMode "Normal"; }; }
          session { bind "Alt w" { SwitchToMode "Normal"; }; }
          tmux { bind "Alt b" { SwitchToMode "Normal"; }; }
          scroll {
              bind "Alt s" { SwitchToMode "Normal"; }
              bind "Alt c" { ScrollToBottom; SwitchToMode "Normal"; }
          }
          search {
              bind "Alt s" { SwitchToMode "Normal"; }
              bind "Alt c" { ScrollToBottom; SwitchToMode "Normal"; }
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
