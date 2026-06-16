{ pkgs, inputs, ... }:
{
  imports = [ ../modules/darwin ];

  system.primaryUser = "arcade";

  nix-homebrew = {
    enable = true;
    enableRosetta = false;
    user = "arcade";
    autoMigrate = true;
  };

  # Personal-only casks layered on top of the core set (additive — nix-darwin merges lists).
  homebrew.casks = [ "telegram" "tidal" "plex" ];

  users.users.arcade.home = "/Users/arcade";

  home-manager.users.arcade = { ... }: {
    imports = [ ../modules/shared ];
    home.username = "arcade";
    home.homeDirectory = "/Users/arcade";
  };
}
