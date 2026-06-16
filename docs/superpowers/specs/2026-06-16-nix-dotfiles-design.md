# Nix-based Reproducible macOS/Linux Setup — Design

**Date:** 2026-06-16
**Status:** Approved design, pending implementation plan
**Repo:** `~/Documents/playground/dotfiles`

## Goal

Replace the current brittle yadm-based dotfile management with a Nix flake that
reproducibly provisions a machine — dotfiles, CLI tools, GUI apps, and macOS
system settings — so a new laptop can be made a near-mirror of an existing one.
Cross-platform: macOS (primary) and Linux (supported).

## Non-goals

- Porting existing projects off `nvm`/`pyenv`/`rbenv`/`asdf` (those stay on
  Homebrew for now to avoid breaking project workflows; see Phase E).
- Rewriting Neovim or tmux into native home-manager modules in this phase (verbatim
  symlinks first; native porting is a later phase).
- Managing iTerm2 GUI preferences declaratively (plist prefs stay manual).
- Encrypted-in-repo secrets (sops-nix/agenix) — deferred; 1Password covers needs.

## Architecture

A single Nix **flake** is the source of truth. Three layers:

- **nix-darwin** — macOS system settings (defaults, fonts, services) and drives
  Homebrew declaratively for casks + mas apps.
- **home-manager** — user environment: CLI packages from nixpkgs, dotfiles, shell,
  git, ssh. Runs under nix-darwin on macOS and standalone on Linux.
- **nix-homebrew** — lets nix-darwin own the Homebrew install and a generated
  Brewfile (casks + mas), so GUI apps are listed in config but installed by brew.

**Linux:** home-manager standalone (no nix-darwin, no Homebrew). Same shared
modules, same CLI tools.

### Hosts

| Host              | Machine                         | Notes                                  |
|-------------------|---------------------------------|----------------------------------------|
| `macbook-work`    | THIS machine (current work Mac) | Base + work tools                      |
| `macbook-personal`| New laptop being set up         | Base + personal apps (games/media)     |
| `linux-desktop`   | Future Linux box (placeholder)  | Base only, no casks/mas                |

Flake targets: `darwin-rebuild switch --flake .#macbook-work` (macOS),
`home-manager switch --flake .#linux-desktop` (Linux).

### Repo layout

```
~/Documents/playground/dotfiles/
├── flake.nix                  # inputs + outputs (darwinConfigurations.*, homeConfigurations.*)
├── flake.lock                 # pins all inputs (replaces yadm submodules)
├── README.md                  # bootstrap instructions
├── justfile                   # just switch / update / check
├── hosts/
│   ├── macbook-work.nix       # this machine
│   ├── macbook-personal.nix   # new laptop
│   └── linux-desktop.nix      # linux placeholder
├── modules/
│   ├── shared/                # cross-platform (home-manager)
│   │   ├── default.nix
│   │   ├── packages.nix       # core CLI tools from nixpkgs
│   │   ├── shell.nix          # zprezto (pinned input) + starship/atuin/zoxide/direnv/fzf
│   │   ├── git.nix            # programs.git + 1Password signing
│   │   ├── ssh.nix            # ~/.ssh/config → 1Password agent
│   │   └── dotfiles.nix       # verbatim symlinks: nvim, tmux
│   ├── darwin/
│   │   ├── default.nix
│   │   ├── system.nix         # macOS defaults (keyboard, finder, dock)
│   │   └── homebrew.nix       # casks + mas (declarative, core vs per-host)
│   └── linux/
│       └── default.nix        # linux-only (placeholder)
├── config/                    # raw dotfiles migrated from yadm
│   ├── nvim/                  # LazyVim config verbatim
│   ├── tmux/                  # tmux config verbatim
│   └── iterm2/                # shell integration / imgcat tools verbatim
└── scripts/
    └── bootstrap.sh           # nix install, op-fetch secrets, first switch
```

## Package categorization

Source of truth = what is **actually installed** (snapshot of `brew leaves`,
`brew list --cask`, `mas list`), reconciled against the drifted `.Brewfile`.
**User reviews final lists before lock-in.**

### CLI tools → nixpkgs (home-manager, shared)

Bulk of formulae map 1:1, e.g. `ripgrep, fd, fzf, bat, eza, zoxide, atuin,
direnv, starship, jq, yq, jless, git, gh, glab, git-delta, difftastic,
git-absorb, git-lfs, neovim, tmux, tmuxinator, htop, btop, dust, bandwhich,
hyperfine, sd, httpie, wget, curl, mosh, mtr, nmap, helm, kubectx, stern, k6,
lazygit, lazydocker, podman, qemu, lima` …

### Stays on Homebrew or dropped (flagged for user decision)

- **Obsolete after migration:** `yadm` (replaced), `mas` (used internally by
  nix-darwin; stop calling directly).
- **Version managers — keep on brew for now:** `nvm`, `pyenv`,
  `pyenv-virtualenv`, `rbenv`, `asdf`. (Phase E migrates to devshells.)
- **macOS-specific:** `reattach-to-user-namespace` (keep), `pngpaste`.
- **Heavy/awkward in nixpkgs — keep on brew:** `azure-cli`, gcloud (cask),
  `mactex`.

### GUI casks → nix-managed Homebrew

- **Core (all Macs):** `1password, 1password-cli, raycast, iterm2,
  visual-studio-code, sublime-text, sublime-merge, google-chrome,
  font-meslo-lg-nerd-font, font-iosevka, discord, whatsapp, spotify, steam,
  battle-net, iina, obs, parsec, nvidia-geforce-now, hstracker, viscosity`.
- **Personal-only (`macbook-personal`):** `telegram, tidal, plex`.
- **Removed entirely:** `boom-3d, shadow, adium, evernote, gotomeeting,
  wine-stable`.
- **Kept on brew (dev/virtualization):** `vagrant, rancher`.

### mas apps → nix-managed (`masApps`)

- **Core (all Macs):** `1Password for Safari, Amphetamine, AdGuard Mini,
  Consent-O-Matic, Numbers, Pages, Keynote, WireGuard, iHosts, Windows App,
  Darkroom, Gyroflow, GarageBand, Goodnotes, Divvy, FruitJuice, Noir,
  ScreenBrush, Keystroke Pro, PPTControl Desktop, Microsoft To Do, Discovery,
  Raycast Companion`.
- **Removed entirely:** `Airmail`.
- **Personal-only:** none (all mas apps are core).
- **Xcode:** manual install (not declared via mas — huge/slow). Noted in README.

## Terminal

Core terminal = **iTerm2** (matches current muscle memory). iTerm2 shell
integration + imgcat/it2* tools symlinked verbatim from `config/iterm2/`. GUI
plist preferences remain manual (not Nix-managed).

## Dotfile migration — verbatim now, native later

### Phase A (this project) — verbatim symlinks + easy native wins

Symlinked verbatim via home-manager:
- `config/nvim/` → `~/.config/nvim` (LazyVim; lazy.nvim manages its own plugins)
- `config/tmux/` → `~/.config/tmux` + `~/.tmux.conf` (tpm stays / bootstrapped)
- zsh: zprezto pulled as a **pinned flake input**; `.zpreztorc`, `.zshrc`,
  `.zprofile`, `.zshenv` symlinked verbatim

Done natively immediately (low-risk, HM does these better than raw files):
`programs.git`, `programs.starship`, `programs.ssh`, `programs.direnv`,
`programs.fzf`, `programs.atuin`, `programs.zoxide`.

### Phased porting roadmap (each its own spec → plan in later sessions)

- **Phase B — tmux → `programs.tmux`:** native plugin list, retire tpm. Medium.
- **Phase C — zsh → fully native (optional):** only if leaving zprezto; user
  wants to KEEP zprezto, so low priority. zprezto stays a managed input.
- **Phase D — neovim → `programs.neovim` (optional, largest):** likely NOT worth
  it given LazyVim; default recommendation is nvim stays verbatim permanently.
  Documented as a tradeoff, not a commitment.
- **Phase E — devshells:** per-project flake devshells + direnv replace global
  `nvm`/`pyenv`/`rbenv`/`asdf`, retiring the global version managers.

## Secrets & identity

- **SSH + git signing via 1Password agent** (declarative). `~/.ssh/config`
  `IdentityAgent` points at the 1Password agent socket; git uses
  `gpg.format = ssh`, `gpg.ssh.program = op-ssh-sign`, `user.signingKey =
  <pubkey>`. Keys never land on disk or in the Nix store.
- **`op` CLI bootstrap fetch** for a small, explicit list of secrets that must be
  files on disk (e.g. tokens, irssi config): `op read "op://Vault/Item/field"`.
  Imperative, needs an authenticated `op` session — acceptable for a handful of
  items.
- Git identity (name/email — not secret) set per-host in the host file.

## Bootstrap (fresh machine)

`scripts/bootstrap.sh`, idempotent and re-runnable:

1. Install Nix (Determinate Systems installer — strong flakes support, clean
   uninstall).
2. Sign into 1Password + `op` CLI; enable the 1Password SSH agent.
3. `op`-fetch the named secrets to disk.
4. Clone this repo to `~/Documents/playground/dotfiles`.
5. First switch: `darwin-rebuild switch --flake .#<host>` (macOS) or
   `home-manager switch --flake .#<host>` (Linux).

## Error handling & safety

- `flake.lock` pins everything.
- `darwin-rebuild` is atomic with rollback (`--rollback`).
- home-manager errors on pre-existing unmanaged files; bootstrap backs up
  conflicting files to `*.before-nix` before switching.
- `just check` runs `nix flake check` + a dry build (`darwin-rebuild check`) to
  validate before applying.

## Testing strategy

- `nix flake check` — flake evaluates, modules type-check.
- Dry build (`darwin-rebuild build` / `home-manager build`) before `switch`.
- Manual verification after first switch: shell loads (zprezto + starship), nvim
  opens with plugins, tmux works, git signing via 1Password succeeds, core apps
  present.

## Open items for user review

1. Approve the final CLI package list (exact nixpkgs vs brew splits) during
   implementation — to be confirmed against the full `brew leaves` snapshot.

**Resolved:**
- `reattach-to-user-namespace` kept (brew).
- Core casks expanded: `discord, whatsapp, spotify, steam, battle-net, iina,
  obs, parsec, nvidia-geforce-now, hstracker, viscosity`.
- Casks removed: `boom-3d, shadow, adium, evernote, gotomeeting, wine-stable`.
- Casks kept on brew: `vagrant, rancher`.
- mas: all apps core; `Airmail` removed.
- Personal-only casks: `telegram, tidal, plex`.
- Xcode: manual install (not via mas).
