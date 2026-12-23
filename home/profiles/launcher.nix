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
        background = "0f0f0ff2";
        text = "b1b1b3ff";
        prompt = "d32836ff";
        placeholder = "636364ff";
        input = "d7d7daff";
        match = "e2595cff";
        selection = "5a1a22ff";
        selection-text = "d7d7daff";
        selection-match = "ffffffff";
        counter = "636364ff";
        border = "d32836ff";
      };

      border = {
        width = 2;
        radius = 0;
      };
    };
  };
}
