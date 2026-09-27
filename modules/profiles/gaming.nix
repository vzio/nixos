{ config, pkgs, ... }:
{
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;
    extraPackages = with pkgs; [
      vulkan-loader
      libGL
      mesa
    ];
  };

  programs.gamescope.enable = true;

  environment.systemPackages = with pkgs; [
    wine
    bolt-launcher
    appimage-run
  ];
}
