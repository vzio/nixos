{ config, pkgs, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ./nvidia.nix

    ../../modules/core
    ../../modules/profiles/desktop.nix
    ../../modules/profiles/hyprland.nix
    ../../modules/profiles/coding.nix
    ../../modules/profiles/gaming.nix
    ../../modules/profiles/office.nix
  ];

  networking.hostName = "rebel";

  services.power-profiles-daemon.enable = true;

  system.stateVersion = "26.05";
}
