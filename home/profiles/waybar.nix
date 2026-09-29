{ config, pkgs, ... }:
{
  programs.waybar = {
    enable = true;
    systemd.enable = true;

    settings.mainBar = {
      layer = "top";
      position = "top";
      height = 28;

      modules-left = [ "hyprland/workspaces" ];
      modules-center = [ "clock" ];
      modules-right = [ "pulseaudio" "cpu" "memory" "battery" "network" "tray" ];

      "hyprland/workspaces" = {
        disable-scroll = true;
        format = "{name}";
      };

      clock = {
        format = "{:%a %d %b  %H:%M}";
        tooltip = false;
      };

      pulseaudio = {
        format = "vol {volume}%";
        format-muted = "vol --";
        scroll-step = 5;
        on-click = "${pkgs.alacritty}/bin/alacritty --class launcher -e ${pkgs.wiremix}/bin/wiremix";
      };

      cpu = {
        interval = 5;
        format = "cpu {usage}%";
      };

      memory = {
        interval = 5;
        format = "mem {percentage}%";
      };

      battery = {
        format = "bat {capacity}%";
        format-charging = "chg {capacity}%";
        states = {
          warning = 30;
          critical = 15;
        };
      };

      network = {
        format-wifi = "{essid}";
        format-ethernet = "eth";
        format-disconnected = "offline";
        tooltip = false;
        on-click = "${pkgs.alacritty}/bin/alacritty --class launcher -e ${pkgs.impala}/bin/impala";
      };

      tray.icon-size = 16;
    };

    style = builtins.readFile ./assets/waybar.css;
  };
}
