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
    # Coreutils / GNU (cross-platform-safe set)
    coreutils gnused gnutar gawk findutils
  ];
}
