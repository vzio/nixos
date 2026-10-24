{ config, inputs, pkgs, ... }:
{
  programs.helix = {
    enable = true;
    package = inputs.helix.packages.${pkgs.stdenv.hostPlatform.system}.default;
    settings = {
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
      keys.normal = {
        space.l = ":toggle lsp.display-inlay-hints";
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
