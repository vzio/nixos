{ config, inputs, pkgs, ... }:
let
  vortex = inputs.vortex.packages.${pkgs.stdenv.hostPlatform.system}.default;
in
{
  home.packages = [ vortex ];

  xdg.configFile."vortex/config.toml".source =
    (pkgs.formats.toml { }).generate "vortex-config.toml" {
      theme = "ashen";
      editor = {
        lsp = {
          display-messages = true;
          display-inlay-hints = false;
        };
        end-of-line-diagnostics = "warning";
        inline-diagnostics = {
          cursor-line = "hint";
          other-lines = "disable";
        };
      };
    };

  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "vaz-dev";
        email = "lucas@vazdev.com.br";
      };
      init.defaultBranch = "main";
      pull.rebase = true;
      push.autoSetupRemote = true;
    };
  };

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };
}
