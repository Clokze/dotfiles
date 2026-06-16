{ config, pkgs, ... }:
{
  imports = [
    ./packages.nix
    ./shell.nix
    ./git.nix
    ./dotfiles.nix
  ];

  # home.username / home.homeDirectory are set per-host (differ macOS vs Linux).
  home.stateVersion = "24.11";
  programs.home-manager.enable = true;
}
