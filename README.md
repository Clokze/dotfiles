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
6. Claude subscription token (for avante's Claude Code ACP provider): run
   `claude setup-token`, then store the result in 1Password at
   `op://Personal/CLAUDE_CODE_OAUTH_TOKEN`.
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
- Claude Code (`claude`) and its ACP bridge (`@zed-industries/claude-code-acp`,
  used by avante.nvim) are installed via Anthropic's installer + npm, NOT Nix —
  nixpkgs/brew lag behind. `claude` self-updates (`claude update`); update the
  bridge with `npm update -g @zed-industries/claude-code-acp`. avante uses the
  Claude subscription via this ACP bridge (sanctioned), with the API-key
  providers as a fallback.
- Homebrew is managed declaratively (`modules/darwin/homebrew.nix`) with
  `cleanup = "zap"` — anything not listed there is removed on `switch`.
