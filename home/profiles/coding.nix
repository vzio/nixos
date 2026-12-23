{ config, inputs, pkgs, ... }:
let
  vortex = inputs.vortex.packages.${pkgs.stdenv.hostPlatform.system}.default;
  localLuaDebugger =
    (pkgs.vscode-utils.extensionFromVscodeMarketplace {
      publisher = "tomblind";
      name = "local-lua-debugger-vscode";
      version = "0.3.3";
      hash = "sha256-7uZHbhOa/GT9F7+xikaxuQXIGzre1q1uWTWaTJhi2UA=";
    }).overrideAttrs (old: {
      postPatch = (old.postPatch or "") + ''
        substituteInPlace debugger/lldebugger.lua \
          --replace-fail "path = Path.format(path)" "local path = Path.format(path)" \
          --replace-fail "local LUA_RIDX_MAINTHREAD = 1" "local LUA_RIDX_MAINTHREAD = (_VERSION == \"Lua 5.5\" and 3) or 1"
      '';
    })
    + "/share/vscode/extensions/tomblind.local-lua-debugger-vscode";
in
{
  home.packages = [
    vortex
    pkgs.lldb
    pkgs.lua5_5
    pkgs.love
    pkgs.lua-language-server
    pkgs.stylua
    (pkgs.writeShellScriptBin "local-lua-debugger" ''
      exec ${pkgs.nodejs}/bin/node ${localLuaDebugger}/extension/debugAdapter.js "$@"
    '')
  ];

  xdg.configFile."vortex/languages.toml".source =
    (pkgs.formats.toml { }).generate "vortex-languages.toml" {
      language = [
        {
          name = "lua";
          formatter = {
            command = "stylua";
            args = [ "-" ];
          };
          debugger = {
            name = "local-lua-debugger";
            transport = "stdio";
            command = "local-lua-debugger";
            templates =
              let
                launch = extra: {
                  type = "lua-local";
                  program = {
                    lua = "lua";
                    file = "{0}";
                  };
                  cwd = "\${workspaceFolder}";
                  extensionPath = "${localLuaDebugger}";
                } // extra;
              in
              [
                {
                  name = "source";
                  request = "launch";
                  takes = "source";
                  completion = [ { name = "main"; completion = "filename"; } ];
                  args = launch { };
                }
                {
                  name = "source with arguments";
                  request = "launch";
                  takes = "source";
                  completion = [ { name = "main"; completion = "filename"; } { name = "arguments"; default = ""; } ];
                  args = launch { args = [ "{1}" ]; };
                }
              ];
          };
        }
      ];
    };

  xdg.configFile."vortex/config.toml".source =
    (pkgs.formats.toml { }).generate "vortex-config.toml" {
      theme = "vortex_mono";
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
