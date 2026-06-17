{ ... }:
{
  homebrew = {
    enable = true;
    onActivation = {
      autoUpdate = true;
      upgrade = true;
      cleanup = "none";  # Phase A: don't remove unlisted pkgs on first switch.
                         # Flip to "zap" once the keep-list is fully curated.
    };
    global.brewfile = true;

    taps = [
      "teamookla/speedtest"
    ];

    # Formulae intentionally NOT migrated to nixpkgs (version managers, macOS-only, heavy).
    brews = [
      "asdf"
      "pyenv"
      "pyenv-virtualenv"
      "rbenv"
      "nvm"
      "reattach-to-user-namespace"
      "pngpaste"
      "azure-cli"
      # NOTE: 'mas' intentionally NOT listed. nix-darwin's homebrew module ships
      # its own pinned mas (6.0.1) for the bundle step. Installing Homebrew's mas
      # (7.0.0) shadows it on PATH, and 7.0's reworked `install` semantics fail
      # for already-installed apps, aborting the whole bundle.
    ];

    casks = [
      # Core tooling
      "1password"
      "1password-cli"
      "raycast"
      "iterm2"
      "ghostty"
      "visual-studio-code"
      "sublime-text"
      "sublime-merge"
      "google-chrome"
      "font-meslo-lg-nerd-font"
      "font-iosevka"
      # Comms / media / games (core per user decision)
      "discord"
      "whatsapp"
      "spotify"
      "steam"
      "battle-net"
      "iina"
      "obs"
      "parsec"
      "hstracker"
      "viscosity"
      # Dev / virtualization kept (vagrant dropped: moved to untrusted
      # hashicorp/tap; rancher/lima/qemu/podman cover VM/container needs)
      "rancher"
      # Additional keepers (user-curated from currently-installed set)
      "chromium"
      "postman"
      "gcloud-cli"
      "daisydisk"
      "dash"
      "fantastical"
      "miro"
      "mumble"
      "setapp"
    ];

    # Mac App Store apps are NOT managed here. With homebrew autoUpdate enabled,
    # `brew bundle`'s mas step fails (the auto-update phase breaks mas), aborting
    # the whole bundle. Keeping autoUpdate is the priority, so App Store apps are
    # installed/updated manually instead. Reference list (install via App Store):
    #
    #   1Password for Safari, Amphetamine, AdGuard Mini, Consent-O-Matic, Numbers,
    #   Pages, Keynote, WireGuard, iHosts, Windows App, Darkroom, Gyroflow,
    #   GarageBand, Goodnotes, Divvy, FruitJuice, Noir, ScreenBrush, Keystroke Pro,
    #   PPTControl Desktop, Microsoft To Do, Discovery, Raycast Companion
    # masApps = { };  # intentionally unmanaged
  };
}
