{ config, pkgs, ... }:
{
  home.sessionVariables.NIXOS_OZONE_WL = "1";

  programs.bash = {
    enable = true;
    initExtra = ''
      PS1='\[\e[34m\]\u@\h \[\e[90m\]\w \[\e[34m\]>\[\e[0m\] '
    '';
  };
}
