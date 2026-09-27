{ config, pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    gh

    rustc
    cargo
    rustfmt
    clippy
    rust-analyzer

    clang
    vscode-langservers-extracted

    zed-editor
    claude-code
  ];
}
