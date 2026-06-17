# dotfiles

Reproducible macOS/Linux setup via Nix (nix-darwin + home-manager).

## Hosts
- `macbook-work` — work MacBook (this machine)
- `macbook-personal` — personal MacBook
- `linux-desktop` — Linux (standalone home-manager)

## Bootstrap a new Mac
Order matters on a factory-clean machine (no git/compiler until CLT is installed):

1. **Sign into the Mac App Store** (System Settings / App Store app). The switch
   installs App Store apps via `mas`, which needs you authenticated first.
2. **Clone this repo** to `~/Documents/playground/dotfiles`. (Run
   `xcode-select --install` first if `git` is missing — bootstrap also checks
   this and prompts.)
3. **Run** `./scripts/bootstrap.sh macbook-personal` (or `macbook-work`). This
   installs Nix, then `darwin-rebuild switch` — which installs Homebrew (brew is
   bootstrapped automatically), all casks/brews/mas apps, Nix CLI tools,
   dotfiles, fonts, and macOS settings — then installs Claude Code.
4. **Open a new terminal.**
5. **1Password** (installed by the switch): sign in, enable Settings → Developer
   → "Integrate with 1Password CLI" + Touch ID, and the SSH agent — needed for
   git SSH and commit signing.
6. **Install Xcode** + any other App Store apps not auto-installed (Xcode is too
   large for mas; full app list is in `modules/darwin/homebrew.nix`).
7. **Log into Claude**: `claude` (or `claude login`). nvim's claude-code.nvim
   drives this logged-in CLI (Max subscription) — no API key or token needed.
8. **Log into Setapp** to restore subscription apps (no CLI/declarative install).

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
- AI in nvim: claude-code.nvim runs the `claude` CLI in a terminal split
  (`<C-,>` toggles it), using the Max subscription — sanctioned, no API key.
  avante was dropped: it can only reach Claude via the API (pay-per-use) or the
  Agent SDK, which Anthropic's policy bars from subscription auth — so it can't
  use the Max sub. `claude` (the CLI) is NOT Nix-managed (Anthropic installer,
  self-updates, unfree).
- Homebrew is managed declaratively (`modules/darwin/homebrew.nix`) with
  `cleanup = "zap"` — anything not listed there is removed on `switch`.
