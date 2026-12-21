{ pkgs }:
# Small helpers shared by the Hyprland and Waybar profiles.
let
  fuzzel = "${pkgs.fuzzel}/bin/fuzzel";
in
{
  # Open a TUI in a floating, padded terminal (see the "popup" window rule).
  popup = cmd: "${pkgs.alacritty}/bin/alacritty --class popup -o 'window.padding={x=16,y=12}' -e ${cmd}";

  powermenu = pkgs.writeShellScript "powermenu" ''
    choice=$(printf '%s\n' \
      "󰌾  Lock" \
      "󰍃  Log out" \
      "󰜉  Reboot" \
      "󰐥  Shut down" \
      | ${fuzzel} --dmenu --prompt "" --placeholder "Power" --lines 4 --width 18 --no-sort)

    case "$choice" in
      *Lock) ${pkgs.systemd}/bin/loginctl lock-session ;;
      *"Log out") ${pkgs.systemd}/bin/loginctl terminate-session "$XDG_SESSION_ID" ;;
      *Reboot) ${pkgs.systemd}/bin/systemctl reboot ;;
      *"Shut down") ${pkgs.systemd}/bin/systemctl poweroff ;;
    esac
  '';

  clipboard = pkgs.writeShellScript "clipboard-picker" ''
    ${pkgs.cliphist}/bin/cliphist list \
      | ${fuzzel} --dmenu --placeholder "Clipboard history" --width 60 \
      | ${pkgs.cliphist}/bin/cliphist decode \
      | ${pkgs.wl-clipboard}/bin/wl-copy
  '';
}
