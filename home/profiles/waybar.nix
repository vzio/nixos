{ config, osConfig, pkgs, ... }:
let
  desktop = import ./lib/desktop.nix { inherit pkgs; };

  # Icon in the accent colour, value in the normal text colour.
  icon = glyph: "<span color='#d32836'>${glyph}</span>";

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
      height = 30;
      spacing = 0;

      modules-left = [ "custom/logo" "hyprland/workspaces" "hyprland/window" ];
      modules-center = [ "clock" ];
      modules-right = [ "group/hardware" "group/connectivity" "tray" "custom/power" ];

      "custom/logo" = {
        format = "";
        tooltip-format = "Launch app";
        on-click = "${pkgs.fuzzel}/bin/fuzzel";
      };

      "hyprland/workspaces" = {
        disable-scroll = true;
        format = "{name}";
      };

      "hyprland/window" = {
        format = "{title}";
        max-length = 60;
        separate-outputs = true;
      };

      clock = {
        # The date is dimmed; the span opens before the time field because chrono
        # format specs must start with "%".
        format = "<span color='#7d7d7f'>{:%a %d %b</span>  %H:%M}";
        tooltip-format = "<tt>{calendar}</tt>";
        calendar = {
          mode = "month";
          weeks-pos = "";
          format = {
            months = "<span color='#d7d7da'><b>{}</b></span>";
            weekdays = "<span color='#7d7d7f'>{}</span>";
            today = "<span color='#e2595c'><b>{}</b></span>";
          };
        };
      };

      "group/hardware" = {
        orientation = "horizontal";
        modules = [ "cpu" "temperature" "custom/gpu" "memory" ];
      };

      cpu = {
        interval = 5;
        format = "${icon ""} {usage}%";
      };

      temperature = {
        interval = 5;
        hwmon-path-abs = "/sys/devices/platform/coretemp.0/hwmon";
        input-filename = "temp1_input";
        format = "${icon ""} {temperatureC}°";
        critical-threshold = 90;
      };

      "custom/gpu" = {
        interval = 2;
        return-type = "json";
        exec = "${gpuStatus}";
        on-click = "${gpuToggle}";
        format = "${icon "󰢮"} {}°";
        tooltip = false;
      };

      memory = {
        interval = 5;
        format = "${icon ""} {percentage}%";
        tooltip-format = "{used:0.1f} / {total:0.1f} GiB used";
      };

      "group/connectivity" = {
        orientation = "horizontal";
        modules = [ "network" "bluetooth" "pulseaudio" "battery" ];
      };

      network = {
        interval = 2;
        format-wifi = "${icon "󰖩"} <span color='#636364'>↓</span>{bandwidthDownBytes} <span color='#636364'>↑</span>{bandwidthUpBytes}";
        format-ethernet = "${icon "󰈀"} <span color='#636364'>↓</span>{bandwidthDownBytes} <span color='#636364'>↑</span>{bandwidthUpBytes}";
        format-disconnected = "󰖪 offline";
        tooltip-format-wifi = "{essid} ({signalStrength}%)\n{ipaddr}";
        tooltip-format-ethernet = "{ifname}\n{ipaddr}";
        on-click = desktop.popup "${pkgs.networkmanager}/bin/nmtui connect";
      };

      bluetooth = {
        format = "${icon "󰂯"}";
        format-connected = "${icon "󰂱"} {num_connections}";
        format-off = "󰂲";
        format-disabled = "󰂲";
        tooltip-format-connected = "{device_enumerate}";
        tooltip-format-enumerate-connected = "{device_alias}";
        on-click = desktop.popup "${pkgs.bluetuith}/bin/bluetuith";
      };

      pulseaudio = {
        format = "${icon "{icon}"} {volume}%";
        format-bluetooth = "${icon "󰋋"} {volume}%";
        format-muted = "󰖁 muted";
        format-icons.default = [ "󰕿" "󰖀" "󰕾" ];
        scroll-step = 5;
        on-click = desktop.popup "${pkgs.wiremix}/bin/wiremix";
        on-click-right = "${pkgs.wireplumber}/bin/wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
      };

      battery = {
        format = "${icon "{icon}"} {capacity}%";
        format-charging = "${icon "󰂄"} {capacity}%";
        format-plugged = "${icon "󰚥"} {capacity}%";
        format-icons = [ "󰁺" "󰁼" "󰁾" "󰂀" "󰁹" ];
        tooltip-format = "{timeTo}";
        states = {
          warning = 30;
          critical = 15;
        };
      };

      tray = {
        icon-size = 15;
        spacing = 10;
      };

      "custom/power" = {
        format = "󰐥";
        tooltip-format = "Power menu";
        on-click = "${desktop.powermenu}";
      };
    };

    style = builtins.readFile ./assets/waybar.css;
  };
}
