host := `scutil --get LocalHostName 2>/dev/null || hostname`

# Apply the config for THIS machine (override: `just switch macbook-personal`)
switch target="macbook-work":
    sudo darwin-rebuild switch --flake .#{{target}}

# Apply standalone home-manager (Linux)
switch-home target="linux-desktop":
    home-manager switch --flake .#{{target}}

# Update all flake inputs
update:
    nix flake update

# Validate without applying (eval + dry-build of macbook-work)
check:
    nix flake check
    nix build .#darwinConfigurations.macbook-work.system --no-link

# Garbage-collect old generations
gc:
    sudo nix-collect-garbage -d
    nix-collect-garbage -d
