{ config, pkgs, ... }:
{
  # App launcher; also used in dmenu mode by the clipboard picker and power menu
  # (see lib/desktop.nix).
  programs.fuzzel = {
    enable = true;
    settings = {
      main = {
        font = "JetBrainsMono Nerd Font Propo:size=12";
        terminal = "${pkgs.alacritty}/bin/alacritty -e";
        prompt = ''"❯ "'';
        placeholder = "Search";
        icon-theme = "Papirus-Dark";
        width = 42;
        lines = 10;
        horizontal-pad = 20;
        vertical-pad = 16;
        inner-pad = 10;
        line-height = 26;
        layer = "overlay";
      };

      colors = {
        background = "121212f2";
        text = "b4b4b4ff";
        prompt = "d87c4aff";
        placeholder = "535353ff";
        input = "e5e5e5ff";
        match = "d87c4aff";
        selection = "262626ff";
        selection-text = "e5e5e5ff";
        selection-match = "d87c4aff";
        counter = "535353ff";
        border = "d87c4aff";
      };

      border = {
        width = 2;
        radius = 0;
      };
    };
  };
}
