{ pkgs, ... }:
{
  system.stateVersion = 5;
  nixpkgs.hostPlatform = "aarch64-darwin";

  # This machine uses Determinate Nix, which manages the Nix installation via
  # its own daemon. Tell nix-darwin not to manage Nix (required, else activation
  # aborts). Determinate already enables flakes + nix-command, so we don't set
  # nix.settings here (they'd be ineffective with nix.enable = false).
  nix.enable = false;

  # Let nix-darwin manage the zsh shell integration (PATH etc.). We keep our own .zshrc.
  programs.zsh.enable = true;

  fonts.packages = [ ];  # fonts come via Homebrew casks (nerd fonts) in homebrew.nix

  system.defaults = {
    NSGlobalDomain = {
      KeyRepeat = 2;
      InitialKeyRepeat = 15;
      ApplePressAndHoldEnabled = false;
      AppleInterfaceStyle = "Dark";
    };
    finder = {
      AppleShowAllExtensions = true;
      FXPreferredViewStyle = "Nlsv";
      ShowPathbar = true;
    };
    dock = {
      autohide = true;
      show-recents = false;
      mru-spaces = false;
    };
    trackpad.Clicking = true;
  };
}
