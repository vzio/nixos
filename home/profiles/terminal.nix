{ config, pkgs, ... }:
{
  programs.alacritty = {
    enable = true;
    settings = {
      window.padding = { x = 0; y = 0; };
      font = {
        normal.family = "JetBrainsMono Nerd Font Mono";
        size = 13.0;
        offset = { y = 1; x = 1; };
      };

      colors = {
        primary = {
          background = "#121212";
          foreground = "#b4b4b4";
        };
        cursor = {
          text = "#121212";
          cursor = "#d87c4a";
        };
        selection = {
          background = "#323232";
          text = "#e5e5e5";
        };
        normal = {
          black   = "#191919";
          red     = "#c53030";
          green   = "#6d8b5a";
          yellow  = "#e5a72a";
          blue    = "#4a8b8b";
          magenta = "#b14242";
          cyan    = "#5fa0a0";
          white   = "#b4b4b4";
        };
        bright = {
          black   = "#535353";
          red     = "#df6464";
          green   = "#86a870";
          yellow  = "#e49a44";
          blue    = "#5fa0a0";
          magenta = "#d87c4a";
          cyan    = "#7fb8b8";
          white   = "#e5e5e5";
        };
      };
    };
  };

  programs.zellij = {
    enable = true;
    settings = {
      copy_command = "wl-copy";
      pane_frames = false;
      session_serialization = false;
      support_kitty_keyboard_protocol = false;
    };
  };

  xdg.configFile."zellij/layouts/default.kdl".text = ''
    layout {
      pane size=1 borderless=true {
        plugin location="zellij:compact-bar"
      }
      pane command="bash" {
        args "-c" "fastfetch; exec bash"
      }
    }
  '';
}
