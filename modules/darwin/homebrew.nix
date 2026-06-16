{ ... }:
{
  homebrew = {
    enable = true;
    onActivation = {
      autoUpdate = true;
      cleanup = "none";  # Phase A: don't remove unlisted pkgs on first switch.
                         # Flip to "zap" once the keep-list is fully curated.
      upgrade = true;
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

    # Mac App Store apps are NOT managed here. `brew bundle` (which nix-darwin
    # invokes) installs mas apps via Homebrew's `mas`, and Homebrew keeps
    # reinstalling mas 7.0.0, whose reworked `install` fails on already-installed
    # apps and aborts the entire bundle. All these apps are already installed;
    # managing them via Nix is currently more trouble than it's worth (Apple has
    # repeatedly broken the mas CLI). On a NEW machine, install them manually from
    # the App Store (like Xcode/Setapp). Reference list kept below for that purpose.
    #
    # masApps = {
    #   "1Password for Safari" = 1569813296;
    #   "Amphetamine" = 937984704;
    #   "AdGuard Mini" = 1440147259;
    #   "Consent-O-Matic" = 1606897889;
    #   "Numbers" = 409203825;
    #   "Pages" = 409201541;
    #   "Keynote" = 409183694;
    #   "WireGuard" = 1451685025;
    #   "iHosts" = 1102004240;
    #   "Windows App" = 1295203466;
    #   "Darkroom" = 953286746;
    #   "Gyroflow" = 6447994244;
    #   "GarageBand" = 682658836;
    #   "Goodnotes" = 1444383602;
    #   "Divvy" = 413857545;
    #   "FruitJuice" = 671736912;
    #   "Noir" = 1592917505;
    #   "ScreenBrush" = 1233965871;
    #   "Keystroke Pro" = 1572206224;
    #   "PPTControl Desktop" = 1627913245;
    #   "Microsoft To Do" = 1274495053;
    #   "Discovery" = 1381004916;
    #   "Raycast Companion" = 6738274497;
    # };
  };
}
