{ config, inputs, pkgs, ... }:
let
  herdr = inputs.herdr.packages.${pkgs.stdenv.hostPlatform.system}.herdr;
in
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

  home.packages = [ herdr pkgs.zip pkgs.unzip ];
}
