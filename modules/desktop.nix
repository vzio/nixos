{ config, pkgs, ... }:
{	
  services.xserver.enable = true;
  services.displayManager.sddm.enable = true;
  services.desktopManager.plasma6.enable = true;

  environment.plasma6.excludePackages = with pkgs.kdePackages; [
    elisa       # music player
    konsole     # terminal (you have alacritty)
    kate        # text editor (you have helix)
    khelpcenter
    plasma-browser-integration
  ];
}
