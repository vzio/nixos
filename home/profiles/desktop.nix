{ config, pkgs, ... }:
{
  home.sessionVariables.NIXOS_OZONE_WL = "1";

  home.packages = [ (pkgs.callPackage ../../pkgs/claude-desktop.nix { }) ];

  programs.obs-studio.enable = true;

  # Mixer opened from the bar's volume module; colours match the terminal.
  xdg.configFile."wiremix/wiremix.toml".source =
    let
      accent = "#d87c4a";
      dim = "#535353";
      line = "#323232";
    in
    (pkgs.formats.toml { }).generate "wiremix.toml" {
      theme = "vaz";
      themes.vaz = {
        selector = { fg = accent; };
        tab = { fg = dim; };
        tab_selected = { fg = accent; add_modifier = "BOLD"; };
        tab_marker = { fg = accent; };
        list_more = { fg = dim; };
        node_title = { fg = "#e5e5e5"; };
        node_target = { fg = dim; };
        volume = { fg = "#b4b4b4"; };
        volume_empty = { fg = line; };
        volume_filled = { fg = accent; };
        meter_inactive = { fg = line; };
        meter_active = { fg = "#86a870"; };
        meter_overload = { fg = "#df6464"; };
        meter_center_inactive = { fg = line; };
        meter_center_active = { fg = "#86a870"; };
        default_device = { fg = accent; };
        default_stream = { fg = accent; };
        dropdown_border = { fg = accent; };
        dropdown_selected = { fg = "#121212"; bg = accent; };
        dropdown_more = { fg = dim; };
        help_border = { fg = accent; };
        help_more = { fg = dim; };
      };
      char_sets.default = {
        default_device = "◆";
        default_stream = "◆";
        selector_top = "▎";
        selector_middle = "▎";
        selector_bottom = "▎";
        dropdown_border = "Plain";
        help_border = "Plain";
      };
    };

  programs.bash = {
    enable = true;
    initExtra = ''
      PS1='\[\e[34m\]\u@\h \[\e[90m\]\w \[\e[34m\]>\[\e[0m\] '
      export PKG_CONFIG_PATH=/etc/profiles/per-user/vaz/lib/pkgconfig
    '';
  };
}
