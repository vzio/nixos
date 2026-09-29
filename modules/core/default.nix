{ config, pkgs, ... }:
{
  imports = [
    ./boot.nix
    ./locale.nix
    ./networking.nix
    ./nix.nix
    ./users.nix
  ];

  nixpkgs.config.allowUnfree = true;

  zramSwap.enable = true;

  # root needs git on PATH for `nixos-rebuild --flake` to read this repo, and
  # nix's libgit2 refuses a repo owned by another user without safe.directory.
  programs.git = {
    enable = true;
    config.safe.directory = [ "/home/vaz/Codes/nixos" ];
  };
}
