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

# 5. Claude Code + ACP bridge.
# Managed via Anthropic's installer / npm (NOT Nix or brew) so they self-update;
# nixpkgs/brew lag behind. The `claude` CLI self-updates via `claude update`.
echo "==> Installing Claude Code (Anthropic installer)"
if ! command -v claude >/dev/null 2>&1; then
  curl -fsSL https://claude.ai/install.sh | bash
else
  echo "    claude present; run 'claude update' to upgrade."
fi

# ACP bridge for avante.nvim (separate npm package; keep current with npm -g).
echo "==> Installing Claude Code ACP bridge (@zed-industries/claude-code-acp)"
if command -v npm >/dev/null 2>&1; then
  npm install -g @zed-industries/claude-code-acp
else
  echo "!! npm not found — install Node, then: npm install -g @zed-industries/claude-code-acp"
fi

echo "==> Done. Open a new terminal."
echo "==> Manual follow-ups:"
echo "    - Install Xcode from the App Store (not managed by Nix)."
echo "    - Generate the Claude subscription token: 'claude setup-token', then"
echo "      store it in 1Password at op://Personal/CLAUDE_CODE_OAUTH_TOKEN."
echo "    - Log into Setapp to restore subscription apps."
