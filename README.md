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
5. Install Xcode manually from the App Store (not managed here — too large via mas).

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
- Homebrew is managed declaratively (`modules/darwin/homebrew.nix`) with
  `cleanup = "zap"` — anything not listed there is removed on `switch`.
