# Nix Dotfiles — Phase A Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Stand up a working Nix flake at `~/Documents/playground/dotfiles` that, via `darwin-rebuild switch`, reproducibly installs CLI tools (nixpkgs), GUI apps (declarative Homebrew casks + mas), macOS system defaults, and symlinks the existing dotfiles — replacing yadm on this machine (`macbook-work`).

**Architecture:** A flake exposes `darwinConfigurations.macbook-work` (nix-darwin + home-manager + nix-homebrew) and a `homeConfigurations.linux-desktop` for standalone Linux. Shared home-manager modules hold cross-platform config; `modules/darwin` holds macOS system + Homebrew; per-host files compose them. Existing dotfiles (nvim, tmux, zsh via zprezto+zinit, iterm2 integration) are symlinked verbatim from `config/`; git/starship/ssh/direnv/fzf/atuin/zoxide become native home-manager modules.

**Tech Stack:** Nix (flakes), nix-darwin, home-manager, nix-homebrew, Determinate Systems Nix installer, just, 1Password SSH agent + `op` CLI.

**Scope note:** This plan is Phase A only. Spec phases B (tmux native), C (zsh native), D (nvim native), E (devshells) are deferred to their own plans. Verbatim symlinks are intentional here.

**Critical constraints discovered from the live machine (do NOT break these):**
- zsh uses BOTH zprezto (pmodules) AND zinit (plugins) — `.zshrc` self-bootstraps zinit; `.zprezto` is the sorin-ionescu repo at commit `9195b66161b196238cbd52a8a4abd027bdaf5f73`.
- `.zprofile` has heavy machine-specific PATH (asdf, pyenv, rancher, wasmtime, dotnet, gcloud). Port verbatim — do not "clean up".
- `~/.ssh/config` already uses the 1Password agent AND contains tool-managed blocks (Coder VSCode). Do NOT let Nix own this file in Phase A — leave it untouched.
- Git currently signs with krgpg/gpgSign=false. Phase A switches to 1Password SSH signing (`op-ssh-sign`), commit.gpgSign=true.
- This is `arm64`; Homebrew prefix is `/opt/homebrew`. `op` is at `/usr/local/bin/op` (works regardless).

---

## File Structure

| Path | Responsibility |
|------|----------------|
| `flake.nix` | Inputs (nixpkgs, nix-darwin, home-manager, nix-homebrew, zprezto, zinit) + outputs |
| `flake.lock` | Pins all inputs (generated) |
| `justfile` | `switch`, `update`, `check`, `gc` shortcuts |
| `README.md` | Bootstrap + daily-use instructions |
| `.gitignore` | Ignore secrets/local files |
| `hosts/macbook-work.nix` | This machine: imports darwin + shared + work extras |
| `hosts/macbook-personal.nix` | New laptop placeholder: darwin + shared + personal extras |
| `hosts/linux-desktop.nix` | Linux placeholder: shared only (standalone HM) |
| `modules/shared/default.nix` | Imports all shared modules; common HM settings |
| `modules/shared/packages.nix` | Core CLI tools from nixpkgs |
| `modules/shared/shell.nix` | zprezto+zinit verbatim wiring; starship/atuin/zoxide/direnv/fzf native |
| `modules/shared/git.nix` | `programs.git` native incl. 1Password signing |
| `modules/shared/dotfiles.nix` | Verbatim symlinks: nvim, tmux, iterm2 integration |
| `modules/darwin/default.nix` | Imports darwin modules |
| `modules/darwin/system.nix` | macOS `system.defaults` |
| `modules/darwin/homebrew.nix` | Declarative casks + mas (core), nix-homebrew config |
| `config/nvim/` | LazyVim config, copied verbatim from `~/.config/nvim` |
| `config/tmux/` | tmux config, copied verbatim from `~/.config/tmux` + `.tmux.conf` |
| `config/zsh/` | `.zshrc`, `.zshenv`, `.zprofile`, `.zpreztorc` copied verbatim |
| `config/iterm2/` | iTerm2 shell integration + it2* tools copied verbatim |
| `scripts/bootstrap.sh` | Fresh-machine: install Nix, op-fetch secrets, first switch |

---

## Task 1: Initialize flake skeleton that evaluates

**Files:**
- Create: `~/Documents/playground/dotfiles/flake.nix`
- Create: `~/Documents/playground/dotfiles/.gitignore`

The repo is already a git repo (the spec was committed here). **Prerequisite (manual, run once before this task):** Nix is not yet installed on this machine. Install it with the Determinate Systems installer, then open a new shell:

```bash
curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix | sh -s -- install
```

Files authored in Tasks 2–8 are validated with `nix-instantiate --parse` (pure syntax, works immediately); full evaluation/build happens in Task 9 once Nix is present.

- [ ] **Step 1: Write `.gitignore`**

Create `~/Documents/playground/dotfiles/.gitignore`:

```gitignore
# Nix
result
result-*

# Local / secret overrides (never commit)
*.local
secrets.local.nix
.env
.env.*
!.env.example

# OS
.DS_Store
```

- [ ] **Step 2: Write a minimal evaluating `flake.nix`**

Create `~/Documents/playground/dotfiles/flake.nix`. This is the full inputs block + an empty-but-valid outputs that we expand in later tasks. `system = "aarch64-darwin"`.

```nix
{
  description = "Reproducible macOS/Linux setup (nix-darwin + home-manager)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    nix-darwin = {
      url = "github:LnL7/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-homebrew.url = "github:zhaofengli/nix-homebrew";

    # zsh framework + plugin manager, pinned (replaces yadm submodule)
    zprezto = {
      url = "github:sorin-ionescu/prezto";
      flake = false;
    };
  };

  outputs = inputs @ { self, nixpkgs, nix-darwin, home-manager, nix-homebrew, zprezto }:
    let
      darwinSystem = "aarch64-darwin";
    in
    {
      # Filled in by later tasks.
      darwinConfigurations = { };
      homeConfigurations = { };
    };
}
```

- [ ] **Step 3: Verify the flake evaluates**

Run: `cd ~/Documents/playground/dotfiles && nix flake check --no-build 2>&1 | head -30`
Expected: No evaluation errors. It may warn that there are no checks/configurations — that is fine. It must NOT error on syntax or unknown inputs. First run downloads inputs and writes `flake.lock`.

- [ ] **Step 4: Commit**

```bash
cd ~/Documents/playground/dotfiles
git add flake.nix flake.lock .gitignore
git commit -m "feat: initialize flake skeleton with inputs"
```

---

## Task 2: Shared CLI packages module

**Files:**
- Create: `modules/shared/packages.nix`

This is the reconciled CLI list (nixpkgs names). Tools intentionally left on Homebrew (version managers, azure-cli, mactex, reattach-to-user-namespace, pngpaste) are NOT here.

- [ ] **Step 1: Write `modules/shared/packages.nix`**

Create `~/Documents/playground/dotfiles/modules/shared/packages.nix`:

```nix
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    # Search / nav / files
    ripgrep fd fzf eza bat zoxide tree
    dust du-dust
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
    kubectl kubectx helm stern k6 minikube
    # Build / lang toolchain (non-version-manager)
    cmake meson ninja gnumake
    # Containers / VMs
    podman qemu lima
    # Misc utils
    sd ripgrep-all pv watch qrencode imagemagick ffmpeg
    # Coreutils / GNU (cross-platform-safe set)
    coreutils gnused gnutar gawk findutils
  ];
}
```

NOTE during execution: if any attribute name fails to resolve (e.g. `du-dust` vs `dust` — only one exists; `ripgrep-all` is `rga` binary), remove the duplicate/invalid one. `dust` is the correct attr; `du-dust` is an alias that may or may not exist — keep `dust`, drop `du-dust` if it errors. This is the only task where you reconcile names against `nix search`.

- [ ] **Step 2: Verify the file parses in isolation**

Run: `cd ~/Documents/playground/dotfiles && nix-instantiate --parse modules/shared/packages.nix >/dev/null && echo PARSE_OK`
Expected: `PARSE_OK` (pure syntax check; full resolution happens at switch time in Task 9).

- [ ] **Step 3: Commit**

```bash
cd ~/Documents/playground/dotfiles
git add modules/shared/packages.nix
git commit -m "feat: add shared CLI packages module"
```

---

## Task 3: Copy dotfiles verbatim into config/

**Files:**
- Create: `config/nvim/` (copied tree)
- Create: `config/tmux/` (copied tree)
- Create: `config/zsh/{.zshrc,.zshenv,.zprofile,.zpreztorc}`
- Create: `config/iterm2/` (shell integration + it2* tools)

- [ ] **Step 1: Copy the dotfile trees from $HOME**

Run:
```bash
cd ~/Documents/playground/dotfiles
mkdir -p config/nvim config/tmux config/zsh config/iterm2
cp -R ~/.config/nvim/. config/nvim/
cp -R ~/.config/tmux/. config/tmux/
cp ~/.tmux.conf config/tmux/dot-tmux.conf
cp ~/.zshrc      config/zsh/zshrc
cp ~/.zshenv     config/zsh/zshenv
cp ~/.zprofile   config/zsh/zprofile
cp ~/.zpreztorc  config/zsh/zpreztorc
cp ~/.iterm2_shell_integration.zsh config/iterm2/iterm2_shell_integration.zsh
cp -R ~/.iterm2/. config/iterm2/bin/
```

- [ ] **Step 2: Remove nvim runtime state that must NOT be tracked**

`lazy-lock.json` SHOULD be tracked (it pins plugins). But remove any local caches if present:
```bash
cd ~/Documents/playground/dotfiles
rm -rf config/nvim/.git config/tmux/.git config/tmux/plugins/*/.git 2>/dev/null || true
find config -name '.DS_Store' -delete 2>/dev/null || true
```

- [ ] **Step 3: Verify the key files exist**

Run:
```bash
cd ~/Documents/playground/dotfiles
ls config/nvim/init.lua config/zsh/zshrc config/tmux/tmux.conf config/iterm2/iterm2_shell_integration.zsh && echo FILES_OK
```
Expected: paths listed + `FILES_OK`.

- [ ] **Step 4: Commit**

```bash
cd ~/Documents/playground/dotfiles
git add config/
git commit -m "feat: vendor existing dotfiles verbatim into config/"
```

---

## Task 4: Shared shell module (zprezto + zinit verbatim, native tool integrations)

**Files:**
- Create: `modules/shared/shell.nix`

Strategy: symlink the four zsh dotfiles verbatim (so zinit-bootstrap in `.zshrc` keeps working), and place the pinned zprezto input at `~/.zprezto`. We do NOT enable `programs.zsh` (it would fight the verbatim `.zshrc`). starship/atuin/zoxide/direnv/fzf are already `eval`'d inside the verbatim `.zshrc`, so we install the binaries via Task 2 and do NOT double-init them here (avoids duplicate hooks). This keeps behavior identical to today.

- [ ] **Step 1: Write `modules/shared/shell.nix`**

Create `~/Documents/playground/dotfiles/modules/shared/shell.nix`:

```nix
{ config, pkgs, inputs, ... }:
{
  # zsh dotfiles, symlinked verbatim from the repo (zinit self-bootstraps at runtime).
  home.file.".zshrc".source      = ../../config/zsh/zshrc;
  home.file.".zshenv".source     = ../../config/zsh/zshenv;
  home.file.".zprofile".source   = ../../config/zsh/zprofile;
  home.file.".zpreztorc".source  = ../../config/zsh/zpreztorc;

  # zprezto framework: pinned flake input placed at ~/.zprezto (replaces yadm submodule).
  home.file.".zprezto".source = inputs.zprezto;

  # iTerm2 shell integration (sourced by the verbatim .zshrc on macOS).
  home.file.".iterm2_shell_integration.zsh".source =
    ../../config/iterm2/iterm2_shell_integration.zsh;
}
```

NOTE: `inputs` must be passed through `extraSpecialArgs` (wired in Task 8). `home.file."X".source = inputs.zprezto;` symlinks the whole pinned tree read-only into `~/.zprezto`.

- [ ] **Step 2: Verify parse**

Run: `cd ~/Documents/playground/dotfiles && nix-instantiate --parse modules/shared/shell.nix >/dev/null && echo PARSE_OK`
Expected: `PARSE_OK`

- [ ] **Step 3: Commit**

```bash
cd ~/Documents/playground/dotfiles
git add modules/shared/shell.nix
git commit -m "feat: shell module wiring zprezto+zinit verbatim"
```

---

## Task 5: Shared git module (native, with 1Password SSH signing)

**Files:**
- Create: `modules/shared/git.nix`

This ports your `.gitconfig` into `programs.git` AND switches signing to 1Password's `op-ssh-sign`. The signing public key is account-specific — it is filled in during execution (Step 1 note).

- [ ] **Step 1: Retrieve your 1Password SSH public key**

Run (you must be signed into the 1Password app with SSH agent enabled):
```bash
ssh-add -l
```
Expected: lists your 1Password-managed key(s). To get the exact public key string for signing:
```bash
ssh-add -L | head -1
```
Copy that full `ssh-ed25519 AAAA... comment` line — it becomes `signingKey` below.

- [ ] **Step 2: Write `modules/shared/git.nix`**

Create `~/Documents/playground/dotfiles/modules/shared/git.nix`. Replace `PASTE_YOUR_1PASSWORD_SSH_PUBKEY_HERE` with the line from Step 1. On macOS the signer is `/Applications/1Password.app/Contents/MacOS/op-ssh-sign`.

```nix
{ pkgs, lib, ... }:
{
  programs.git = {
    enable = true;
    userName = "Alex Bularca";
    userEmail = "alexandru.bularca@everymatrix.com";

    delta = {
      enable = true;
      options = {
        navigate = true;
        side-by-side = true;
        line-numbers = true;
        syntax-theme = "Catppuccin Mocha";
      };
    };

    lfs.enable = true;

    aliases = {
      tags = "tag -l";
      branches = "branch -a";
      remotes = "remote -v";
      co = "checkout";
      st = "status";
      br = "branch";
      ci = "commit";
      d = "diff";
      ds = "diff --staged";
      cb = "checkout -b";
      amend = "!git log -n 1 --pretty=tformat:%s%n%n%b | git commit -F - --amend";
      fixup = "commit --fixup=HEAD";
      fpush = "push --force-with-lease";
      undo = "reset --soft HEAD~1";
      wip = "!git add -A && git commit -m 'WIP'";
      l = "log -16 --color=always --all --topo-order --pretty='%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit --date=relative";
      lg = "log -10 --color=always --all --graph --topo-order --pretty='%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit --date=relative";
      dft = "!f() { GIT_EXTERNAL_DIFF=difft git diff \"$@\"; }; f";
    };

    extraConfig = {
      init.defaultBranch = "master";
      pull.rebase = true;
      merge.conflictstyle = "zdiff3";
      diff.colorMoved = "default";
      tag.forceSignAnnotated = true;
      core.excludesfile = "~/.config/git/ignore";

      # URL rewrites (SSH instead of HTTPS)
      url."git@gitlab.com:".insteadOf = "https://gitlab.com/";
      url."git@git.everymatrix.com:".insteadOf = "https://git.everymatrix.com/";

      # 1Password SSH commit signing
      gpg.format = "ssh";
      "gpg \"ssh\"".program = "/Applications/1Password.app/Contents/MacOS/op-ssh-sign";
      user.signingKey = "PASTE_YOUR_1PASSWORD_SSH_PUBKEY_HERE";
      commit.gpgSign = true;
    };

    ignores = [
      ".DS_Store" "._*" "*.swp" "*.swo" "*~"
      ".idea/" ".vscode/" ".direnv/" ".env.local"
    ];
  };
}
```

NOTE: the `op-ssh-sign` path is macOS-only. On Linux it differs — but Linux host (Task 11) does not enable commit signing, so this is fine for Phase A. If you want Linux signing later, guard it with `lib.mkIf pkgs.stdenv.isDarwin`.

- [ ] **Step 3: Verify parse**

Run: `cd ~/Documents/playground/dotfiles && nix-instantiate --parse modules/shared/git.nix >/dev/null && echo PARSE_OK`
Expected: `PARSE_OK`

- [ ] **Step 4: Commit**

```bash
cd ~/Documents/playground/dotfiles
git add modules/shared/git.nix
git commit -m "feat: native git module with 1Password SSH signing"
```

---

## Task 6: Shared dotfiles module (nvim + tmux verbatim symlinks)

**Files:**
- Create: `modules/shared/dotfiles.nix`

- [ ] **Step 1: Write `modules/shared/dotfiles.nix`**

Create `~/Documents/playground/dotfiles/modules/shared/dotfiles.nix`:

```nix
{ config, lib, ... }:
{
  # Neovim (LazyVim) — verbatim; lazy.nvim manages plugins via lazy-lock.json.
  xdg.configFile."nvim" = {
    source = ../../config/nvim;
    recursive = true;
  };

  # tmux — verbatim modular config + top-level ~/.tmux.conf.
  xdg.configFile."tmux" = {
    source = ../../config/tmux;
    recursive = true;
  };
  home.file.".tmux.conf".source = ../../config/tmux/dot-tmux.conf;
}
```

NOTE: `recursive = true` symlinks each file individually so the directory stays writable (lazy.nvim writes `lazy-lock.json` updates, tpm clones plugins). Without it, the whole dir becomes a read-only store symlink and plugin managers break.

- [ ] **Step 2: Verify parse**

Run: `cd ~/Documents/playground/dotfiles && nix-instantiate --parse modules/shared/dotfiles.nix >/dev/null && echo PARSE_OK`
Expected: `PARSE_OK`

- [ ] **Step 3: Commit**

```bash
cd ~/Documents/playground/dotfiles
git add modules/shared/dotfiles.nix
git commit -m "feat: verbatim nvim + tmux symlinks via home-manager"
```

---

## Task 7: Shared module aggregator

**Files:**
- Create: `modules/shared/default.nix`

- [ ] **Step 1: Write `modules/shared/default.nix`**

Create `~/Documents/playground/dotfiles/modules/shared/default.nix`:

```nix
{ config, pkgs, ... }:
{
  imports = [
    ./packages.nix
    ./shell.nix
    ./git.nix
    ./dotfiles.nix
  ];

  # home.username / home.homeDirectory are set per-host (differ macOS vs Linux).
  home.stateVersion = "24.11";
  programs.home-manager.enable = true;
}
```

- [ ] **Step 2: Verify parse**

Run: `cd ~/Documents/playground/dotfiles && nix-instantiate --parse modules/shared/default.nix >/dev/null && echo PARSE_OK`
Expected: `PARSE_OK`

- [ ] **Step 3: Commit**

```bash
cd ~/Documents/playground/dotfiles
git add modules/shared/default.nix
git commit -m "feat: shared module aggregator"
```

---

## Task 8: macOS system + Homebrew modules

**Files:**
- Create: `modules/darwin/system.nix`
- Create: `modules/darwin/homebrew.nix`
- Create: `modules/darwin/default.nix`

- [ ] **Step 1: Write `modules/darwin/system.nix`**

Conservative macOS defaults — safe, reversible. Create `~/Documents/playground/dotfiles/modules/darwin/system.nix`:

```nix
{ pkgs, ... }:
{
  system.stateVersion = 5;
  nixpkgs.hostPlatform = "aarch64-darwin";

  # Enable flakes + nix-command.
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # Let nix-darwin manage the zsh shell integration (PATH etc.). We keep our own .zshrc.
  programs.zsh.enable = true;

  fonts.packages = [ ];  # fonts come via Homebrew casks (nerd fonts) in homebrew.nix

  system.defaults = {
    NSGlobalDomain = {
      KeyRepeat = 2;
      InitialKeyRepeat = 15;
      ApplePressAndHoldEnabled = false;
      AppleInterfaceStyle = "Dark";
    };
    finder = {
      AppleShowAllExtensions = true;
      FXPreferredViewStyle = "Nlsv";
      ShowPathbar = true;
    };
    dock = {
      autohide = true;
      show-recents = false;
      mru-spaces = false;
    };
    trackpad.Clicking = true;
  };
}
```

- [ ] **Step 2: Write `modules/darwin/homebrew.nix`**

Create `~/Documents/playground/dotfiles/modules/darwin/homebrew.nix`. These are the core (all-Macs) casks + mas apps from the spec. `brews` are the formulae intentionally kept on Homebrew.

```nix
{ ... }:
{
  homebrew = {
    enable = true;
    onActivation = {
      autoUpdate = true;
      cleanup = "zap";   # remove anything not listed (full reproducibility)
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
      "mas"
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
      "nvidia-geforce-now"
      "hstracker"
      "viscosity"
      # Dev / virtualization kept
      "vagrant"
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

    masApps = {
      "1Password for Safari" = 1569813296;
      "Amphetamine" = 937984704;
      "AdGuard Mini" = 1440147259;
      "Consent-O-Matic" = 1606897889;
      "Numbers" = 409203825;
      "Pages" = 409201541;
      "Keynote" = 409183694;
      "WireGuard" = 1451685025;
      "iHosts" = 1102004240;
      "Windows App" = 1295203466;
      "Darkroom" = 953286746;
      "Gyroflow" = 6447994244;
      "GarageBand" = 682658836;
      "Goodnotes" = 1444383602;
      "Divvy" = 413857545;
      "FruitJuice" = 671736912;
      "Noir" = 1592917505;
      "ScreenBrush" = 1233965871;
      "Keystroke Pro" = 1572206224;
      "PPTControl Desktop" = 1627913245;
      "Microsoft To Do" = 1274495053;
      "Discovery" = 1381004916;
      "Raycast Companion" = 6738274497;
    };
  };
}
```

NOTE: `cleanup = "zap"` removes brew packages/casks NOT listed here — this is the intended end state (full reproducibility). The user has curated the keep-list above (core + the "additional keepers" block). Casks that will therefore be REMOVED on first switch include: `warp, wezterm, db-browser-for-sqlite, transmission, vnc-viewer, android-sdk, temurin, mactex-no-gui, ngrok, openscad, parsec`(if not core)`, gstreamer-runtime, paragon-ntfs, android-platform-tools, gcloud-cli`(superseded by google-cloud-sdk?)`, adobe-creative-cloud, alfred`. During execution, the dry-build (Task 9 Step 4) prints the exact removal set — the human reviews it at the live-switch pause (Task 10) before anything is applied. Do NOT change `cleanup`; if the human wants to keep a flagged item, it gets added to this list at the Task 10 pause.

- [ ] **Step 3: Write `modules/darwin/default.nix`**

Create `~/Documents/playground/dotfiles/modules/darwin/default.nix`:

```nix
{ ... }:
{
  imports = [
    ./system.nix
    ./homebrew.nix
  ];
}
```

- [ ] **Step 4: Verify parse**

Run:
```bash
cd ~/Documents/playground/dotfiles
for f in modules/darwin/*.nix; do nix-instantiate --parse "$f" >/dev/null && echo "PARSE_OK $f"; done
```
Expected: `PARSE_OK` for all three files.

- [ ] **Step 5: Commit**

```bash
cd ~/Documents/playground/dotfiles
git add modules/darwin/
git commit -m "feat: macOS system defaults + declarative Homebrew"
```

---

## Task 9: Wire macbook-work host + flake outputs, then dry-build

**Files:**
- Create: `hosts/macbook-work.nix`
- Modify: `flake.nix` (fill `darwinConfigurations`)

- [ ] **Step 1: Write `hosts/macbook-work.nix`**

Create `~/Documents/playground/dotfiles/hosts/macbook-work.nix`:

```nix
{ pkgs, inputs, ... }:
{
  imports = [ ../modules/darwin ];

  # nix-homebrew: let nix-darwin own the Homebrew installation.
  nix-homebrew = {
    enable = true;
    enableRosetta = false;     # arm64 native
    user = "arcade";
    autoMigrate = true;        # adopt the existing /opt/homebrew install
  };

  users.users.arcade.home = "/Users/arcade";

  home-manager.users.arcade = { ... }: {
    imports = [ ../modules/shared ];
    home.username = "arcade";
    home.homeDirectory = "/Users/arcade";
  };
}
```

- [ ] **Step 2: Fill in `flake.nix` outputs**

Replace the `darwinConfigurations = { };` / `homeConfigurations = { };` block in `flake.nix` with:

```nix
      darwinConfigurations.macbook-work = nix-darwin.lib.darwinSystem {
        system = darwinSystem;
        specialArgs = { inherit inputs; };
        modules = [
          home-manager.darwinModules.home-manager
          nix-homebrew.darwinModules.nix-homebrew
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.extraSpecialArgs = { inherit inputs; };
          }
          ./hosts/macbook-work.nix
        ];
      };

      homeConfigurations = { };
```

- [ ] **Step 3: Update flake.lock and evaluate the whole config**

Run:
```bash
cd ~/Documents/playground/dotfiles
nix flake check 2>&1 | tail -30
```
Expected: evaluates without error. If `nixpkgs` attribute errors appear (from Task 2), fix those names now and re-run.

- [ ] **Step 4: Dry-build (no changes applied) and REVIEW the Homebrew cleanup diff**

Run:
```bash
cd ~/Documents/playground/dotfiles
nix run nix-darwin -- build --flake .#macbook-work 2>&1 | tail -40
```
Expected: a build completes and prints a `result` store path. No system changes yet. Read the output for what would be installed/removed. Specifically confirm the Homebrew `cleanup=zap` set is acceptable (see Task 8 Step 2 note); adjust `homebrew.nix` and rebuild if needed.

- [ ] **Step 5: Commit**

```bash
cd ~/Documents/playground/dotfiles
git add flake.nix flake.lock hosts/macbook-work.nix
git commit -m "feat: wire macbook-work darwin configuration"
```

---

## Task 10: First real switch + verification

**Files:** none (applies the config built in Task 9)

- [ ] **Step 1: Back up dotfiles home-manager will take over**

home-manager refuses to overwrite existing unmanaged files. Back them up so the first switch succeeds:
```bash
for f in ~/.zshrc ~/.zshenv ~/.zprofile ~/.zpreztorc ~/.tmux.conf ~/.gitconfig ~/.iterm2_shell_integration.zsh; do
  [ -e "$f" ] && [ ! -L "$f" ] && mv "$f" "$f.before-nix" && echo "backed up $f"
done
# nvim/tmux config dirs: back up if they are real dirs (not already symlinks)
for d in ~/.config/nvim ~/.config/tmux; do
  [ -e "$d" ] && [ ! -L "$d" ] && mv "$d" "$d.before-nix" && echo "backed up $d"
done
# zprezto submodule dir (yadm-managed) -> move aside so the flake input symlink can take its place
[ -e ~/.zprezto ] && [ ! -L ~/.zprezto ] && mv ~/.zprezto ~/.zprezto.before-nix && echo "backed up ~/.zprezto"
```

- [ ] **Step 2: Apply the configuration**

Run:
```bash
cd ~/Documents/playground/dotfiles
sudo nix run nix-darwin -- switch --flake .#macbook-work
```
Expected: nix-darwin activates; home-manager creates symlinks; Homebrew reconciles casks/mas. First run is slow (downloads + brew). Re-running `darwin-rebuild switch --flake .#macbook-work` works after this (the `darwin-rebuild` command is on PATH post-activation).

- [ ] **Step 3: Verify CLI tools resolve from the Nix profile**

Run:
```bash
for c in rg fd eza bat starship atuin zoxide direnv lazygit nvim tmux delta; do
  command -v "$c" >/dev/null && echo "OK $c -> $(command -v $c)" || echo "MISSING $c"
done
```
Expected: all `OK`, paths under `/etc/profiles/per-user/arcade/bin` or `/run/current-system/sw/bin` (Nix), not `/opt/homebrew`.

- [ ] **Step 4: Verify dotfile symlinks point into the repo/store**

Run:
```bash
ls -l ~/.zshrc ~/.tmux.conf ~/.config/nvim/init.lua ~/.zprezto ~/.gitconfig | sed 's/.*-> //'
```
Expected: `~/.zshrc`, nvim, tmux point into the dotfiles repo / nix store; `~/.zprezto` points into the nix store (the pinned prezto input); `~/.gitconfig` is generated by home-manager.

- [ ] **Step 5: Verify a new interactive shell works end-to-end**

Run:
```bash
zsh -i -c 'echo "prompt OK"; command -v starship; alias ls; git config user.signingkey | cut -c1-30'
```
Expected: prints `prompt OK`, the starship path, the `eza` alias, and the first chars of your signing key. No zprezto/zinit errors. (If zinit needs to clone on first interactive launch, that is expected one-time output.)

- [ ] **Step 6: Verify git signing works**

Run:
```bash
cd /tmp && rm -rf sign-test && mkdir sign-test && cd sign-test && git init -q && \
  echo hi > a && git add a && git commit -q -m "signing test" && \
  git log --show-signature -1 2>&1 | head -5
```
Expected: commit succeeds and shows a good SSH signature (1Password may prompt for authorization the first time). If it fails, re-check the `op-ssh-sign` path and `signingKey` in `git.nix`.

- [ ] **Step 7: Commit any fixes made during verification**

```bash
cd ~/Documents/playground/dotfiles
git add -A
git commit -m "fix: adjustments from first switch verification" || echo "nothing to commit"
```

---

## Task 11: Linux + macbook-personal placeholders

**Files:**
- Create: `hosts/linux-desktop.nix`
- Create: `hosts/macbook-personal.nix`
- Modify: `flake.nix` (add `homeConfigurations.linux-desktop`, `darwinConfigurations.macbook-personal`)

- [ ] **Step 1: Write `hosts/linux-desktop.nix`**

Standalone home-manager (no nix-darwin, no Homebrew). Create `~/Documents/playground/dotfiles/hosts/linux-desktop.nix`:

```nix
{ pkgs, inputs, ... }:
{
  imports = [ ../modules/shared ];
  home.username = "arcade";
  home.homeDirectory = "/home/arcade";
  # No Homebrew/casks on Linux. git signing left disabled (op-ssh-sign is macOS path).
  programs.git.extraConfig.commit.gpgSign = pkgs.lib.mkForce false;
}
```

- [ ] **Step 2: Write `hosts/macbook-personal.nix`**

Mirror of macbook-work; personal-only casks added. Create `~/Documents/playground/dotfiles/hosts/macbook-personal.nix`:

```nix
{ pkgs, inputs, ... }:
{
  imports = [ ../modules/darwin ];

  nix-homebrew = {
    enable = true;
    enableRosetta = false;
    user = "arcade";
    autoMigrate = true;
  };

  # Personal-only casks layered on top of the core set.
  homebrew.casks = [ "telegram" "tidal" "plex" ];

  users.users.arcade.home = "/Users/arcade";

  home-manager.users.arcade = { ... }: {
    imports = [ ../modules/shared ];
    home.username = "arcade";
    home.homeDirectory = "/Users/arcade";
  };
}
```

NOTE: `homebrew.casks` is a list option; nix-darwin merges this with the core list from `modules/darwin/homebrew.nix`, so these are additive.

- [ ] **Step 3: Add the two outputs to `flake.nix`**

In `flake.nix`, add `macbook-personal` next to `macbook-work` under `darwinConfigurations`, and set `homeConfigurations`:

```nix
      darwinConfigurations.macbook-personal = nix-darwin.lib.darwinSystem {
        system = darwinSystem;
        specialArgs = { inherit inputs; };
        modules = [
          home-manager.darwinModules.home-manager
          nix-homebrew.darwinModules.nix-homebrew
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.extraSpecialArgs = { inherit inputs; };
          }
          ./hosts/macbook-personal.nix
        ];
      };

      homeConfigurations.linux-desktop = home-manager.lib.homeManagerConfiguration {
        pkgs = nixpkgs.legacyPackages."x86_64-linux";
        extraSpecialArgs = { inherit inputs; };
        modules = [ ./hosts/linux-desktop.nix ];
      };
```

- [ ] **Step 4: Verify all configs still evaluate**

Run:
```bash
cd ~/Documents/playground/dotfiles
nix flake check 2>&1 | tail -20
nix build .#homeConfigurations.linux-desktop.activationPackage 2>&1 | tail -10 && echo LINUX_BUILD_OK
```
Expected: `nix flake check` passes; the Linux home config builds (`LINUX_BUILD_OK`). This validates Linux support without a Linux machine (cross-eval; if the build needs a Linux builder it will say so — evaluation success is the minimum bar).

- [ ] **Step 5: Commit**

```bash
cd ~/Documents/playground/dotfiles
git add flake.nix hosts/linux-desktop.nix hosts/macbook-personal.nix
git commit -m "feat: add macbook-personal and linux-desktop host placeholders"
```

---

## Task 12: justfile, bootstrap script, README

**Files:**
- Create: `justfile`
- Create: `scripts/bootstrap.sh`
- Create: `README.md`

- [ ] **Step 1: Write `justfile`**

Create `~/Documents/playground/dotfiles/justfile`:

```make
host := `scutil --get LocalHostName 2>/dev/null || hostname`

# Apply the config for THIS machine (override with `just switch macbook-personal`)
switch target=("macbook-work"):
    sudo darwin-rebuild switch --flake .#{{target}}

# Apply standalone home-manager (Linux)
switch-home target=("linux-desktop"):
    home-manager switch --flake .#{{target}}

# Update all flake inputs
update:
    nix flake update

# Validate without applying
check:
    nix flake check
    nix run nix-darwin -- build --flake .#macbook-work

# Garbage-collect old generations
gc:
    sudo nix-collect-garbage -d
    nix-collect-garbage -d
```

- [ ] **Step 2: Write `scripts/bootstrap.sh`**

Create `~/Documents/playground/dotfiles/scripts/bootstrap.sh`:

```bash
#!/usr/bin/env bash
set -euo pipefail

REPO="$HOME/Documents/playground/dotfiles"
HOST="${1:-macbook-work}"

echo "==> Bootstrapping host: $HOST"

# 1. Install Nix (Determinate Systems) if missing.
if ! command -v nix >/dev/null 2>&1; then
  echo "==> Installing Nix (Determinate Systems installer)"
  curl --proto '=https' --tlsv1.2 -sSf -L \
    https://install.determinate.systems/nix | sh -s -- install --no-confirm
  . /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
fi

# 2. 1Password / op CLI must be present and signed in for secret fetch + SSH agent.
if ! command -v op >/dev/null 2>&1; then
  echo "!! 1Password CLI (op) not found. Install 1Password + enable the SSH agent,"
  echo "   then sign in: 'eval \$(op signin)'. Re-run this script."
  exit 1
fi

# 3. Fetch named secrets to disk (EDIT these to your actual op:// references).
echo "==> Fetching secrets from 1Password"
# Example (uncomment + adjust):
# op read "op://Private/SSL key log/notesPlain" > "$HOME/.ssl-key.log" || true

# 4. First switch.
cd "$REPO"
echo "==> Applying darwin configuration"
sudo nix run nix-darwin -- switch --flake ".#$HOST"

echo "==> Done. Open a new terminal."
```

Make it executable:
```bash
chmod +x ~/Documents/playground/dotfiles/scripts/bootstrap.sh
```

- [ ] **Step 3: Write `README.md`**

Create `~/Documents/playground/dotfiles/README.md`:

```markdown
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
```

- [ ] **Step 4: Verify justfile + script syntax**

Run:
```bash
cd ~/Documents/playground/dotfiles
bash -n scripts/bootstrap.sh && echo "BASH_OK"
command -v just >/dev/null && just --summary || echo "(just not installed yet — will come via nixpkgs)"
```
Expected: `BASH_OK`; `just` summary lists recipes (or the not-installed note — `just` is in the Task 2 package list, available after Task 10).

- [ ] **Step 5: Commit**

```bash
cd ~/Documents/playground/dotfiles
git add justfile scripts/bootstrap.sh README.md
git commit -m "feat: add justfile, bootstrap script, README"
```

---

## Task 13: Decommission yadm on this machine

**Files:** none (cleanup)

Only after Task 10 verification fully passes.

- [ ] **Step 1: Confirm Nix-managed files are in place (re-verify)**

Run:
```bash
ls -l ~/.zshrc ~/.gitconfig ~/.config/nvim 2>/dev/null | sed 's/.*-> //' | grep -E 'dotfiles|/nix/store' && echo "NIX_MANAGED_OK"
```
Expected: `NIX_MANAGED_OK` (symlinks resolve into the repo / nix store, not yadm's worktree).

- [ ] **Step 2: Stop yadm from tracking $HOME (do NOT delete its repo yet)**

We disable rather than destroy, so you can recover if needed:
```bash
mkdir -p ~/.yadm-retired
# yadm's bare repo lives at ~/.local/share/yadm/repo.git by default
if [ -d ~/.local/share/yadm/repo.git ]; then
  mv ~/.local/share/yadm/repo.git ~/.yadm-retired/repo.git
  echo "yadm repo moved to ~/.yadm-retired (recoverable)"
fi
```

- [ ] **Step 3: Verify yadm no longer manages anything**

Run: `yadm status 2>&1 | head -3`
Expected: an error / "not a yadm repository" — confirming yadm is decommissioned. (`yadm` itself stays installed via brew until you remove it from `homebrew.nix`.)

- [ ] **Step 4: Final commit**

```bash
cd ~/Documents/playground/dotfiles
git add -A
git commit -m "chore: decommission yadm on macbook-work" --allow-empty
```

---

## Self-Review

**Spec coverage:**
- Hybrid nix-darwin + home-manager + nix-homebrew → Tasks 1, 8, 9. ✓
- Shared base + per-host overrides (work/personal/linux) → Tasks 7, 9, 11. ✓
- Verbatim dotfiles first → Tasks 3, 4, 6. ✓
- zprezto kept, managed by Nix (pinned input) → Task 1 (input), 4 (symlink), 10 (swap). ✓
- Reconciled package list (nixpkgs vs brew) → Tasks 2, 8. ✓
- Core vs personal casks/mas split → Tasks 8 (core), 11 (personal). ✓ Resolved app decisions reflected.
- 1Password SSH agent (already in ssh config, left as-is) + git signing via op-ssh-sign → Task 5, 10 (verify). ✓
- op-fetch bootstrap step → Task 12 (bootstrap.sh, commented example to fill in). ✓
- iTerm2 core + integration verbatim → Task 3, 4, 8. ✓
- Bootstrap / error handling / atomic rollback / backups → Tasks 10 (backups), 12 (bootstrap), README. ✓
- Testing (`nix flake check`, dry build) → Tasks 9, 11; `just check` Task 12. ✓
- Phased roadmap B–E deferred → stated in header; not implemented (correct for Phase A). ✓
- Xcode manual → README (Task 12). ✓

**Placeholder scan:** One intentional, clearly-marked value: `PASTE_YOUR_1PASSWORD_SSH_PUBKEY_HERE` in Task 5 (with exact retrieval command in Step 1) and the commented `op read` example in bootstrap.sh — both are account-specific values that cannot be hardcoded and have explicit instructions. No vague "add error handling"-style placeholders.

**Type/name consistency:** Module option names (`home.file`, `xdg.configFile`, `homebrew.casks`, `homebrew.masApps`, `programs.git.extraConfig`, `nix-homebrew`, `home-manager.extraSpecialArgs`) are the real nix-darwin/home-manager/nix-homebrew option names. `inputs` is threaded via `specialArgs` (darwin) and `extraSpecialArgs` (home-manager) consistently in Tasks 8/9/11. Host attr names (`macbook-work`, `macbook-personal`, `linux-desktop`) match between `flake.nix`, `hosts/`, and the justfile.

**Known reconciliation point (flagged, not a defect):** Task 2 package attribute names may need 1-2 fixes against `nix search` at execution time (`du-dust`/`dust`, `ripgrep-all` binary name) — Task 2 Step 1 and Task 9 Step 3 explicitly handle this.
