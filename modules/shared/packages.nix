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
    # ACP bridge for avante.nvim (translates ACP <-> the `claude` CLI). Managed by
    # Nix: it's a stable protocol adapter in nixpkgs, so the "unfree + lags" reasons
    # for keeping `claude` itself on Anthropic's installer don't apply here.
    claude-agent-acp
    # NOTE: `claude` (Claude Code CLI) itself is intentionally NOT managed by Nix
    # — installed via Anthropic's installer so it self-updates (nixpkgs lags, and
    # it's unfree). Lives at ~/.local/bin/claude. See scripts/bootstrap.sh.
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
