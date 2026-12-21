{ config, inputs, pkgs, ... }:
let
  terminal = "${pkgs.alacritty}/bin/alacritty";
  herdr = "${inputs.herdr.packages.${pkgs.stdenv.hostPlatform.system}.herdr}/bin/herdr";
  loginctl = "${pkgs.systemd}/bin/loginctl";
  wpctl = "${pkgs.wireplumber}/bin/wpctl";
  desktop = import ./lib/desktop.nix { inherit pkgs; };

  # Stable symlinks created by the udev rules in hosts/rebel/nvidia.nix;
  # cardN numbering can change between boots.
  nvidiaCard = "/dev/dri/nvidia-dgpu";
  intelCard = "/dev/dri/intel-igpu";

  wallpaper = ./assets/bg.jpg;

  lockCmd = "${pkgs.waylock}/bin/waylock -fork-on-lock -init-color 0x121212 -input-color 0x89492a -input-alt-color 0xd87c4a -fail-color 0xc53030";

  gpuFanKick = pkgs.writeShellScript "gpu-fan-kick" ''
    export __NV_PRIME_RENDER_OFFLOAD=1
    export __GLX_VENDOR_LIBRARY_NAME=nvidia

    burn=
    cleanup() {
      if [ -n "$burn" ]; then kill "$burn" 2>/dev/null || true; fi
    }
    trap cleanup EXIT

    elapsed=0
    while [ "$elapsed" -lt 180 ]; do
      if [ -z "$burn" ] || ! kill -0 "$burn" 2>/dev/null; then
        ${pkgs.glmark2}/bin/glmark2-wayland --off-screen >&2 &
        burn=$!
      fi
      sleep 2
      elapsed=$((elapsed + 2))
    done
  '';
in
{
  wayland.windowManager.hyprland = {
    enable = true;
    systemd.enable = true;
    configType = "hyprlang";

    settings = {
      "$mod" = "SUPER";
      "$terminal" = terminal;

      env = [
        "XCURSOR_THEME,Hackneyed"
        "XCURSOR_SIZE,24"
        "AQ_DRM_DEVICES,${nvidiaCard}:${intelCard}"
      ];

      monitor = [
        "eDP-1,preferred,0x0,1"
        "HDMI-A-2,preferred,auto,1"
      ];

      exec-once = [
        "[workspace special:main silent] ${terminal} --class scratchpad -e ${herdr}"
      ];

      general = {
        gaps_in = 0;
        gaps_out = 0;
        border_size = 2;
        layout = "dwindle";
        "col.active_border" = "rgb(d87c4a)";
        "col.inactive_border" = "rgb(262626)";
      };

      # TUIs opened from the bar or keybinds (wiremix, impala, bluetuith)
      windowrule = [
        "float on, size 960 620, center on, match:class ^(popup)$"
      ];

      animations = {
        enabled = true;
        bezier = [ "linear, 0, 0, 1, 1" ];
        animation = [
          "windows, 1, 3, linear"
          "workspaces, 1, 3, linear"
          "fade, 1, 3, linear"
          "border, 1, 3, linear"
        ];
      };

      input.touchpad.natural_scroll = true;

      bind = [
        "$mod, T, exec, $terminal"
        "$mod, Q, killactive"
        "$mod, V, togglefloating"
        "$mod, F, fullscreen"
        "$mod, S, layoutmsg, togglesplit"
        "$mod, SPACE, togglespecialworkspace, main"
        "$mod, R, exec, ${pkgs.fuzzel}/bin/fuzzel"
        "$mod, E, exec, ${pkgs.kdePackages.dolphin}/bin/dolphin"
        "$mod, ESCAPE, exec, ${loginctl} lock-session"
        "$mod SHIFT, ESCAPE, exec, ${desktop.powermenu}"
        "$mod SHIFT, M, exit"
        "$mod SHIFT, V, exec, ${desktop.clipboard}"

        "$mod, H, movefocus, l"
        "$mod, L, movefocus, r"
        "$mod, K, movefocus, u"
        "$mod, J, movefocus, d"

        "$mod SHIFT, H, movewindow, l"
        "$mod SHIFT, L, movewindow, r"
        "$mod SHIFT, K, movewindow, u"
        "$mod SHIFT, J, movewindow, d"

        "$mod CTRL, H, resizeactive, -40 0"
        "$mod CTRL, L, resizeactive, 40 0"
        "$mod CTRL, K, resizeactive, 0 -40"
        "$mod CTRL, J, resizeactive, 0 40"

        "$mod, TAB, swapactiveworkspaces, HDMI-A-2 eDP-1"
        "$mod, O, movecurrentworkspacetomonitor, +1"

        "$mod, mouse_down, workspace, e+1"
        "$mod, mouse_up, workspace, e-1"

        ", Print, exec, ${pkgs.grimblast}/bin/grimblast copy area"
        "SHIFT, Print, exec, ${pkgs.grimblast}/bin/grimblast save area"
        "$mod, Print, exec, ${pkgs.grimblast}/bin/grimblast --freeze save area - | ${pkgs.satty}/bin/satty --filename -"
      ]
      ++ (
        builtins.concatLists (builtins.genList (i:
          let ws = toString (i + 1);
          in [
            "$mod, ${ws}, workspace, ${ws}"
            "$mod SHIFT, ${ws}, movetoworkspace, ${ws}"
          ]
        ) 9)
      );

      bindel = [
        ",XF86AudioRaiseVolume, exec, ${wpctl} set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+"
        ",XF86AudioLowerVolume, exec, ${wpctl} set-volume @DEFAULT_AUDIO_SINK@ 5%-"
        ",XF86MonBrightnessUp, exec, ${pkgs.brightnessctl}/bin/brightnessctl set 5%+"
        ",XF86MonBrightnessDown, exec, ${pkgs.brightnessctl}/bin/brightnessctl set 5%-"
      ];

      bindl = [
        ",XF86AudioMute, exec, ${wpctl} set-mute @DEFAULT_AUDIO_SINK@ toggle"
        ",XF86AudioMicMute, exec, ${wpctl} set-mute @DEFAULT_AUDIO_SOURCE@ toggle"
        ",XF86AudioPlay, exec, ${pkgs.playerctl}/bin/playerctl play-pause"
        ",XF86AudioNext, exec, ${pkgs.playerctl}/bin/playerctl next"
        ",XF86AudioPrev, exec, ${pkgs.playerctl}/bin/playerctl previous"
      ];

      bindm = [
        "$mod, mouse:272, movewindow"
        "$mod, mouse:273, resizewindow"
        "$mod ALT, mouse:272, resizewindow"
      ];
    };
  };

  systemd.user.services.swaybg = {
    Unit = {
      Description = "Wallpaper";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "${pkgs.swaybg}/bin/swaybg --mode fill --image ${wallpaper}";
      Restart = "on-failure";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

  services.hypridle = {
    enable = true;
    settings = {
      general = {
        lock_cmd = "${pkgs.procps}/bin/pidof waylock || ${lockCmd}";
      };

      listener = [
        {
          timeout = 1800;
          on-timeout = "${loginctl} lock-session";
        }
      ];
    };
  };

  systemd.user.services.gpu-fan-kick = {
    Unit = {
      Description = "Spike the dGPU at login so its firmware takes over the fans";
      After = [ "graphical-session.target" ];
      PartOf = [ "graphical-session.target" ];
      ConditionEnvironment = "WAYLAND_DISPLAY";
      RefuseManualStart = true;
    };
    Service = {
      Type = "oneshot";
      ExecStart = "${gpuFanKick}";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

  services.mako = {
    enable = true;
    settings = {
      font = "JetBrainsMono Nerd Font Mono 10";
      background-color = "#121212";
      text-color = "#b4b4b4";
      border-color = "#89492a";
      border-size = 1;
      padding = "8";
      default-timeout = 5000;
      anchor = "top-right";
    };
  };

  services.cliphist.enable = true;

  systemd.user.services.hyprpolkitagent = {
    Unit = {
      Description = "Hyprland polkit authentication agent";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "${pkgs.hyprpolkitagent}/libexec/hyprpolkitagent";
      Restart = "on-failure";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

  home.pointerCursor = {
    package = pkgs.hackneyed;
    name = "Hackneyed";
    size = 24;
    gtk.enable = true;
  };

  gtk = {
    enable = true;
    font = {
      name = "Noto Sans";
      size = 11;
    };
    theme = {
      name = "Adwaita-dark";
      package = pkgs.gnome-themes-extra;
    };
    iconTheme = {
      name = "Papirus-Dark";
      package = pkgs.papirus-icon-theme;
    };
  };

  qt = {
    enable = true;
    platformTheme.name = "gtk3";
  };

  home.packages = [
    pkgs.kdePackages.dolphin
    pkgs.kdePackages.ark
  ];

  xdg.configFile."menus/applications.menu".text = ''
    <!DOCTYPE Menu PUBLIC "-//freedesktop//DTD Menu 1.0//EN" "http://www.freedesktop.org/standards/menu-spec/menu-1.0.dtd">
    <Menu>
      <Name>Applications</Name>
      <DefaultAppDirs/>
      <DefaultDirectoryDirs/>
      <Include><All/></Include>
    </Menu>
  '';

  programs.btop.enable = true;
}
