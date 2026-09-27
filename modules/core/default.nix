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

  # root needs git on PATH for `nixos-rebuild --flake` to read this repo.
  environment.systemPackages = with pkgs; [ git ];
}
