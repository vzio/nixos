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
    # Java 21 only: Minecraft 1.21.1 + NeoForge (Cozy Create) won't run on 25
    (prismlauncher.override { jdks = [ jdk21 ]; })
    dwarf-fortress
    cataclysm-dda
    bolt-launcher
  ];
}
