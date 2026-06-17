{ pkgs, ... }:
{
  system.stateVersion = 5;
  nixpkgs.hostPlatform = "aarch64-darwin";

  # Allow unfree packages (e.g. claude-code, terraform, some fonts/drivers).
  nixpkgs.config.allowUnfree = true;

  # This machine uses Determinate Nix, which manages the Nix installation via
  # its own daemon. Tell nix-darwin not to manage Nix (required, else activation
  # aborts). Determinate already enables flakes + nix-command, so we don't set
  # nix.settings here (they'd be ineffective with nix.enable = false).
  nix.enable = false;

  # Let nix-darwin manage the zsh shell integration (PATH etc.). We keep our own .zshrc.
  programs.zsh.enable = true;

  # nix-darwin's /etc/zshrc runs `brew shellenv`, which invokes macOS path_helper
  # and rebuilds PATH from /etc/paths(.d), dropping the Nix profile dirs. This
  # snippet is appended to /etc/zshrc AFTER that line, so it restores Nix paths
  # to the front for every interactive shell, system-wide and reproducibly.
  programs.zsh.interactiveShellInit = ''
    for _nixbin in \
      "$HOME/.nix-profile/bin" \
      "/etc/profiles/per-user/$USER/bin" \
      "/run/current-system/sw/bin" \
      "/nix/var/nix/profiles/default/bin"; do
      [[ -d "$_nixbin" ]] && export PATH="$_nixbin:$PATH"
    done
    unset _nixbin
  '';

  # Keyboard modifier remap: Caps Lock -> Escape (matches this machine's
  # com.apple.keyboard.modifiermapping: Src 0x700000039 -> Dst 0x700000029).
  system.keyboard = {
    enableKeyMapping = true;
    remapCapsLockToEscape = true;
  };

  # Authenticate `sudo` with Touch ID (incl. in the terminal). nix-darwin manages
  # /etc/pam.d/sudo_local, which survives macOS updates (unlike editing sudo directly).
  security.pam.services.sudo_local.touchIdAuth = true;

  # Pin Homebrew's `mas` to the working nixpkgs build (6.0.1). `brew bundle`
  # auto-installs the latest mas (7.0.0), whose `mas info` lookup is broken and
  # fails the whole bundle for already-installed App Store apps. Before the
  # homebrew activation runs, overwrite /opt/homebrew/bin/mas with a symlink to
  # the working nix mas and pin it so `brew upgrade` won't replace it.
  # `brew bundle` auto-installs the latest mas (7.0.0), whose `mas info` lookup is
  # broken and fails the bundle for already-installed App Store apps. preActivation
  # runs (as root) right before the Homebrew step, so we point /opt/homebrew/bin/mas
  # at the working nixpkgs mas (6.0.1) just in time for the bundle's mas-app step.
  # If brew later reinstalls 7.0.0, the next switch re-applies this.
  system.activationScripts.preActivation.text = ''
    if [ -d /opt/homebrew/bin ]; then
      echo "pointing Homebrew mas -> ${pkgs.mas}/bin/mas (6.0.1)" >&2
      ln -sf "${pkgs.mas}/bin/mas" /opt/homebrew/bin/mas
    fi
  '';

  fonts.packages = [ ];  # fonts come via Homebrew casks (nerd fonts) in homebrew.nix

  # All values below were read from this machine (macbook-work) and verified to
  # match its live `defaults`, so applying them is a no-op here and reproduces
  # the same behavior on a new machine.
  system.defaults = {
    NSGlobalDomain = {
      # Keyboard
      KeyRepeat = 2;
      InitialKeyRepeat = 15;
      ApplePressAndHoldEnabled = false;
      # Appearance
      AppleInterfaceStyle = "Dark";
      AppleShowAllExtensions = true;
      # Text input substitutions
      NSAutomaticCapitalizationEnabled = true;
      NSAutomaticPeriodSubstitutionEnabled = false;
      NSAutomaticSpellingCorrectionEnabled = false;
    };

    dock = {
      autohide = true;
      show-recents = false;
      mru-spaces = false;
      tilesize = 56;
      # Hot corner: bottom-right = Quick Note (14).
      wvous-br-corner = 14;
    };

    finder = {
      AppleShowAllExtensions = true;
      FXPreferredViewStyle = "Nlsv";           # list view
      ShowPathbar = true;
      FXDefaultSearchScope = "SCcf";           # search current folder
      NewWindowTarget = "Home";                # new windows open at ~ (PfHm)
      FXEnableExtensionChangeWarning = false;
      ShowHardDrivesOnDesktop = false;
      ShowExternalHardDrivesOnDesktop = false;
      ShowRemovableMediaOnDesktop = false;
    };

    trackpad = {
      Clicking = true;                         # tap to click
      TrackpadThreeFingerDrag = false;
      TrackpadRightClick = true;
    };

    WindowManager = {
      GloballyEnabled = false;                 # Stage Manager off
    };
  };
}
