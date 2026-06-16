{ pkgs, inputs, ... }:
{
  imports = [ ../modules/darwin ];

  # nix-homebrew: let nix-darwin own the Homebrew installation.
  nix-homebrew = {
    enable = true;
    enableRosetta = false;     # arm64 native
    user = "arcade";
    autoMigrate = true;        # adopt the existing /opt/homebrew install
  };

  # nix-darwin runs system activation as root; options that affect a specific
  # user (homebrew, system.defaults, ...) apply to system.primaryUser.
  system.primaryUser = "arcade";

  users.users.arcade.home = "/Users/arcade";

  home-manager.users.arcade = { ... }: {
    imports = [ ../modules/shared ];
    home.username = "arcade";
    home.homeDirectory = "/Users/arcade";
  };
}
