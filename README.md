# dotfiles

Reproducible macOS/Linux setup via Nix (nix-darwin + home-manager).

## Hosts
- `macbook-work` — work MacBook (this machine)
- `macbook-personal` — personal MacBook
- `linux-desktop` — Linux (standalone home-manager)

## Bootstrap a new Mac
1. Install 1Password, enable the SSH agent, sign in (`op signin`).
2. Clone this repo to `~/Documents/playground/dotfiles`.
3. Run: `./scripts/bootstrap.sh macbook-personal` (or `macbook-work`).
4. Open a new terminal.
5. Install App Store apps manually (incl. Xcode). Nix can't install them (no
   hash-addressable source — only Apple's authenticated store can), and the
   `mas` CLI is too brittle alongside Homebrew auto-update, so they're
   unmanaged. The list to reinstall is in `modules/darwin/homebrew.nix`.
6. Log into Claude: run `claude` (or `claude login`). avante's Claude Code (ACP)
   provider drives this logged-in CLI — no API key or token in the env needed.
7. Log into Setapp to restore subscription apps (no CLI/declarative install).

## Daily use
- Apply changes: `just switch` (or `just switch macbook-personal`)
- Update inputs: `just update`
- Validate: `just check`
- Clean old generations: `just gc`

## Notes
- Dotfiles (nvim, tmux, zsh) are symlinked verbatim from `config/`; zsh uses
  zprezto (pinned flake input) + zinit (self-bootstrapping). Native porting is
  planned in later phases (see `docs/superpowers/specs`).
- `~/.ssh/config` is intentionally NOT managed by Nix (it holds tool-managed
  blocks + already points at the 1Password agent).
- Git commits are signed via the 1Password SSH agent (`op-ssh-sign`).
- AI in nvim: avante.nvim uses the Claude subscription via its Claude Code (ACP)
  provider, which drives the logged-in `claude` CLI (sanctioned — no API key).
  - `claude` (Claude Code CLI) is NOT Nix-managed: installed via Anthropic's
    installer, self-updates (`claude update`); it's unfree and nixpkgs lags.
  - `claude-agent-acp` (the ACP bridge) IS Nix-managed (`pkgs.claude-agent-acp`)
    — it's a stable adapter that's current in nixpkgs.
- Homebrew is managed declaratively (`modules/darwin/homebrew.nix`) with
  `cleanup = "zap"` — anything not listed there is removed on `switch`.
