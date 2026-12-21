{ config, pkgs, ... }:
{
  imports = [
    ../profiles/desktop.nix
    ../profiles/hyprland.nix
    ../profiles/launcher.nix
    ../profiles/waybar.nix
    ../profiles/terminal.nix
    ../profiles/coding.nix
  ];

  home = {
    username = "vaz";
    homeDirectory = "/home/vaz";
    stateVersion = "26.05";
    packages = [ ];
  };
}
