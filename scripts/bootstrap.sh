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
# Example (uncomment + adjust to your vault/item):
# op read "op://Private/SSL key log/notesPlain" > "$HOME/.ssl-key.log" || true

# 4. First switch.
cd "$REPO"
echo "==> Applying darwin configuration for $HOST"
sudo nix run nix-darwin -- switch --flake ".#$HOST"

echo "==> Done. Open a new terminal."
echo "==> Remember: install Xcode manually from the App Store (not managed by Nix)."
