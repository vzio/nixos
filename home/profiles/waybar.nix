{ config, osConfig, pkgs, ... }:
let
  nvidiaSmi = "${osConfig.hardware.nvidia.package.bin}/bin/nvidia-smi";
  systemctl = "${pkgs.systemd}/bin/systemctl";

  gpuStatus = pkgs.writeShellScript "waybar-gpu-status" ''
    temp=$(${nvidiaSmi} --query-gpu=temperature.gpu --format=csv,noheader 2>/dev/null)
    case "$temp" in
      ''' | *[!0-9]* ) temp="--" ;;
    esac

    case "$(${systemctl} --user is-active gpu-fan-kick 2>/dev/null)" in
      active | activating ) class="burning" ;;
      * ) class="" ;;
    esac

    printf '{"text":"%s","class":"%s"}\n' "$temp" "$class"
  '';

  gpuToggle = pkgs.writeShellScript "waybar-gpu-toggle" ''
    case "$(${systemctl} --user is-active gpu-fan-kick 2>/dev/null)" in
      active | activating ) ${systemctl} --user stop gpu-fan-kick ;;
      * ) ${systemctl} --user start --no-block gpu-fan-kick ;;
    esac
  '';
in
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
      modules-right = [ "pulseaudio" "cpu" "temperature" "custom/gpu" "memory" "battery" "network" "tray" ];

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

      temperature = {
        interval = 5;
        hwmon-path-abs = "/sys/devices/platform/coretemp.0/hwmon";
        input-filename = "temp1_input";
        format = "cpu {temperatureC}°C";
        critical-threshold = 90;
      };

      "custom/gpu" = {
        interval = 2;
        return-type = "json";
        exec = "${gpuStatus}";
        on-click = "${gpuToggle}";
        format = "gpu {}°C";
        tooltip = false;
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
        interval = 2;
        format-wifi = "↓{bandwidthDownBytes} ↑{bandwidthUpBytes}";
        format-ethernet = "↓{bandwidthDownBytes} ↑{bandwidthUpBytes}";
        format-disconnected = "offline";
        tooltip = false;
        on-click = "${pkgs.alacritty}/bin/alacritty --class launcher -e ${pkgs.impala}/bin/impala";
      };

      tray.icon-size = 16;
    };

    style = builtins.readFile ./assets/waybar.css;
  };
}
