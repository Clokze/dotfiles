{
  description = "Reproducible macOS/Linux setup (nix-darwin + home-manager)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    nix-darwin = {
      url = "github:LnL7/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-homebrew.url = "github:zhaofengli/nix-homebrew";

    # zsh framework + plugin manager, pinned (replaces yadm submodule)
    zprezto = {
      url = "github:sorin-ionescu/prezto";
      flake = false;
    };
  };

  outputs = inputs @ { self, nixpkgs, nix-darwin, home-manager, nix-homebrew, zprezto }:
    let
      darwinSystem = "aarch64-darwin";
    in
    {
      darwinConfigurations.macbook-work = nix-darwin.lib.darwinSystem {
        system = darwinSystem;
        specialArgs = { inherit inputs; };
        modules = [
          home-manager.darwinModules.home-manager
          nix-homebrew.darwinModules.nix-homebrew
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.extraSpecialArgs = { inherit inputs; };
          }
          ./hosts/macbook-work.nix
        ];
      };

      homeConfigurations = { };
    };
}
