{ config, pkgs, ... }:
{
  imports = [
    ../profiles/desktop.nix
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
