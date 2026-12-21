{ config, pkgs, ... }:
{
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;
  };

  programs.gamescope.enable = true;

  environment.systemPackages = with pkgs; [
    wine
    vintagestory
    prismlauncher
    dwarf-fortress
    cataclysm-dda
    bolt-launcher
  ];
}
