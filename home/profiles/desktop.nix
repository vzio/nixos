{ config, pkgs, ... }:
{
  home.sessionVariables.NIXOS_OZONE_WL = "1";

  home.packages = [ (pkgs.callPackage ../../pkgs/claude-desktop.nix { }) ];

  programs.obs-studio.enable = true;

  programs.bash = {
    enable = true;
    initExtra = ''
      PS1='\[\e[34m\]\u@\h \[\e[90m\]\w \[\e[34m\]>\[\e[0m\] '
      export PKG_CONFIG_PATH=/etc/profiles/per-user/vaz/lib/pkgconfig
    '';
  };
}
