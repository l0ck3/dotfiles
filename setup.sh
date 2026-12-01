#!/bin/bash
# Sets up a new Mac from nothing:
#
#   bash -c "$(curl -fsSL https://raw.githubusercontent.com/l0ck3/dotfiles/main/setup.sh)"
#
# Safe to run again: every step skips what is already done.
set -euo pipefail

# Pulling goes over HTTPS: the repo is public, so `chezmoi update` works on any
# machine, with or without an SSH key. Only pushing uses SSH (1Password agent).
REPO="https://github.com/l0ck3/dotfiles.git"
REPO_SSH="git@github.com:l0ck3/dotfiles.git"

# Homebrew and chezmoi ask questions (sudo password, machine type). Read the
# answers from the terminal even when this script itself arrives through a pipe.
exec </dev/tty

echo "==> Installing Homebrew..."
if ! command -v brew &>/dev/null && [[ ! -x /opt/homebrew/bin/brew ]]; then
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
else
  echo "    Homebrew already installed"
fi
eval "$(/opt/homebrew/bin/brew shellenv)"

echo "==> Installing chezmoi..."
brew install chezmoi

echo "==> Applying dotfiles..."
chezmoi init --apply "$REPO"
chezmoi git -- remote set-url --push origin "$REPO_SSH"

# Not fatal: Mac App Store apps fail until you are signed in to the App Store.
echo "==> Installing Homebrew packages..."
"$(chezmoi source-path)/brew-bundle.sh" install ||
  echo "    Some packages failed. Fix the cause, then run: $(chezmoi source-path)/brew-bundle.sh"

echo "==> Installing mise runtimes..."
mise install || echo "    Some runtimes failed. Run: mise install"

# Native installer, not the Homebrew cask: it lives in ~/.local/bin and updates itself.
echo "==> Installing Claude Code..."
if ! command -v claude &>/dev/null && [[ ! -x "$HOME/.local/bin/claude" ]]; then
  curl -fsSL https://claude.ai/install.sh | bash
else
  echo "    Claude Code already installed"
fi

cat <<'DONE'

==> Done. Two things only you can do:
    1. Sign in to 1Password and enable its SSH agent (Settings > Developer).
    2. Open a new Ghostty window.
DONE
