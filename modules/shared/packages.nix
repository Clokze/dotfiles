{ pkgs, ... }:
{
  home.packages = with pkgs; [
    # Search / nav / files
    ripgrep fd fzf eza bat zoxide tree
    dust
    # Shell UX
    starship atuin direnv
    # Data wrangling
    jq yq-go jless
    # Git ecosystem
    git gh glab delta difftastic git-absorb git-lfs
    lazygit lazydocker
    # Editors / multiplexers
    neovim tmux tmuxinator
    # NOTE: claude-code (and its ACP bridge) are intentionally NOT managed by
    # Nix — installed via Anthropic's own installer so they self-update (nixpkgs
    # lags behind). See scripts/bootstrap.sh. Both live under ~/.local/bin.
    # System / monitoring
    htop btop bandwhich hyperfine
    # Network
    wget curl mosh mtr nmap iperf3 websocat httpie
    # Kubernetes / cloud-native
    kubectl kubectx kubernetes-helm stern k6 minikube
    # Build / lang toolchain (non-version-manager)
    cmake meson ninja gnumake
    # Containers / VMs
    podman qemu lima
    # Misc utils
    sd pv watch qrencode imagemagick ffmpeg just
    chafa  # terminal image rendering (Kitty placeholders work in tmux+Ghostty)
    # Coreutils / GNU (cross-platform-safe set)
    coreutils gnused gnutar gawk findutils
  ];
}
