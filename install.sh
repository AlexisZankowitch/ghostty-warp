#!/usr/bin/env bash
# Bootstrap this config on a machine:
#   - symlink ~/.zshrc -> this repo's tracked zshrc (backing up any existing file)
#   - seed ~/.zshrc.local for machine-specific settings (if missing)
#   - install Brewfile tooling
#
# Safe to re-run: it detects an existing symlink and won't clobber ~/.zshrc.local.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# 1. Symlink ~/.zshrc -> repo/zshrc
target="$HOME/.zshrc"
source_file="$REPO_DIR/zshrc"

if [ -L "$target" ] && [ "$(readlink "$target")" = "$source_file" ]; then
  echo "✓ ~/.zshrc already links to the repo."
else
  if [ -e "$target" ] || [ -L "$target" ]; then
    backup="$target.backup.$(date +%Y%m%d%H%M%S)"
    echo "→ Backing up existing ~/.zshrc to $backup"
    mv "$target" "$backup"
  fi
  ln -s "$source_file" "$target"
  echo "✓ Linked ~/.zshrc -> $source_file"
fi

# 2. Seed machine-specific overrides
if [ ! -f "$HOME/.zshrc.local" ]; then
  cat > "$HOME/.zshrc.local" <<'EOF'
# Machine-specific zsh config — NOT tracked in git.
# Add PATH entries, tool hooks, and secrets specific to this machine here.
EOF
  echo "✓ Created ~/.zshrc.local (empty template)"
else
  echo "✓ ~/.zshrc.local already exists — leaving it untouched."
fi

# 3. Install Brewfile tooling
if command -v brew >/dev/null; then
  echo "→ Installing Brewfile tooling..."
  brew bundle --file="$REPO_DIR/Brewfile"
else
  echo "! Homebrew not found. Install it first: https://brew.sh"
fi

echo "Done. Start a new shell or run: source ~/.zshrc"
