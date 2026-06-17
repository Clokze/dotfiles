#!/usr/bin/env bash
set -euo pipefail

REPO="$HOME/Documents/playground/dotfiles"
HOST="${1:-macbook-work}"

echo "==> Bootstrapping host: $HOST"

# 0. Xcode Command Line Tools — a factory-clean Mac has no `git`/compiler, which
#    are needed to clone this repo and for Homebrew. Install if missing.
if ! xcode-select -p >/dev/null 2>&1; then
  echo "==> Installing Xcode Command Line Tools (GUI prompt; re-run this script after it finishes)"
  xcode-select --install || true
  echo "!! Waiting on the CLT installer. Once it completes, re-run: $0 $HOST"
  exit 1
fi

# 1. Install Nix (Determinate Systems) if missing.
if ! command -v nix >/dev/null 2>&1; then
  echo "==> Installing Nix (Determinate Systems installer)"
  curl --proto '=https' --tlsv1.2 -sSf -L \
    https://install.determinate.systems/nix | sh -s -- install --no-confirm
  . /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
fi

# 2. First switch. Installs Homebrew (nix-homebrew bootstraps it), all casks/
#    brews/mas apps, Nix CLI tools, dotfiles, fonts, and macOS settings.
#    NOTE: the 1Password app/cask is installed BY this switch, so `op` need not
#    exist beforehand. Git SSH/commit-signing use 1Password's SSH agent at *use*
#    time — sign into the 1Password app + enable the SSH agent afterwards.
cd "$REPO"
echo "==> Applying darwin configuration for $HOST (installs Homebrew + everything)"
sudo nix run nix-darwin -- switch --flake ".#$HOST"

# 3. Claude Code + ACP bridge.
# Managed via Anthropic's installer / npm (NOT Nix or brew) so they self-update;
# nixpkgs/brew lag behind. The `claude` CLI self-updates via `claude update`.
echo "==> Installing Claude Code (Anthropic installer)"
if ! command -v claude >/dev/null 2>&1; then
  curl -fsSL https://claude.ai/install.sh | bash
else
  echo "    claude present; run 'claude update' to upgrade."
fi

echo "==> Done. Open a new terminal."
echo "==> Manual follow-ups:"
echo "    - 1Password (installed by the switch): open it, sign in, and enable"
echo "      Settings > Developer > 'Integrate with 1Password CLI' + Touch ID, and"
echo "      the SSH agent — needed for git SSH + commit signing."
echo "    - Sign into the App Store, then install Xcode + other App Store apps"
echo "      (mas can't install them unauthenticated; see modules/darwin/homebrew.nix)."
echo "    - Log into Claude: 'claude' / 'claude login' (nvim's claude-code.nvim drives this CLI)."
echo "    - Log into Setapp to restore subscription apps."
