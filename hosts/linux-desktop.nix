{ pkgs, inputs, ... }:
{
  imports = [ ../modules/shared ];
  home.username = "arcade";
  home.homeDirectory = "/home/arcade";

  # No Homebrew/casks on Linux. Disable commit signing (op-ssh-sign is a macOS path).
  programs.git.settings.commit.gpgSign = pkgs.lib.mkForce false;
}
