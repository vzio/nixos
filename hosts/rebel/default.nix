{ config, pkgs, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ./nvidia.nix
    ./keyboard.nix

    ../../modules/core
    ../../modules/profiles/desktop.nix
    ../../modules/profiles/hyprland.nix
    ../../modules/profiles/coding.nix
    ../../modules/profiles/gaming.nix
    ../../modules/profiles/office.nix
  ];

  networking.hostName = "rebel";

  services.power-profiles-daemon.enable = true;

  services.logind.settings.Login = {
    HandleLidSwitch = "ignore";
    HandleLidSwitchExternalPower = "ignore";
    HandleLidSwitchDocked = "ignore";
    IdleAction = "ignore";
  };

  systemd.targets = {
    sleep.enable = false;
    suspend.enable = false;
    hibernate.enable = false;
    hybrid-sleep.enable = false;
  };

  system.stateVersion = "26.05";
}
