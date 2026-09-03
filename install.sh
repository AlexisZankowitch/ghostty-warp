#!/usr/bin/env bash
# Bootstrap this config on a machine:
#   - symlink ~/.zshrc -> this repo's tracked zshrc (backing up any existing file)
#   - seed ~/.zshrc.local for machine-specific settings (if missing)
#   - symlink ~/.hammerspoon/init.lua -> this repo's tracked Hammerspoon config
#   - install Brewfile tooling
#   - register Homebrew's Docker CLI plugins (buildx, compose)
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

# 3. Clone zsh plugins that aren't Homebrew packages
FZF_TAB_DIR="$HOME/.zsh/plugins/fzf-tab"
if [ -d "$FZF_TAB_DIR" ]; then
  echo "✓ fzf-tab already present."
else
  echo "→ Cloning fzf-tab..."
  mkdir -p "$(dirname "$FZF_TAB_DIR")"
  git clone --depth 1 https://github.com/Aloxaf/fzf-tab "$FZF_TAB_DIR"
fi

# 4. Symlink ~/.hammerspoon/init.lua -> repo/hammerspoon/init.lua
hammerspoon_target="$HOME/.hammerspoon/init.lua"
hammerspoon_source="$REPO_DIR/hammerspoon/init.lua"

if [ -L "$hammerspoon_target" ] && [ "$(readlink "$hammerspoon_target")" = "$hammerspoon_source" ]; then
  echo "✓ ~/.hammerspoon/init.lua already links to the repo."
else
  mkdir -p "$(dirname "$hammerspoon_target")"
  if [ -e "$hammerspoon_target" ] || [ -L "$hammerspoon_target" ]; then
    backup="$hammerspoon_target.backup.$(date +%Y%m%d%H%M%S)"
    echo "→ Backing up existing ~/.hammerspoon/init.lua to $backup"
    mv "$hammerspoon_target" "$backup"
  fi
  ln -s "$hammerspoon_source" "$hammerspoon_target"
  echo "✓ Linked ~/.hammerspoon/init.lua -> $hammerspoon_source"
fi

# 5. Install Brewfile tooling
if command -v brew >/dev/null; then
  echo "→ Installing Brewfile tooling..."
  brew bundle --file="$REPO_DIR/Brewfile"
else
  echo "! Homebrew not found. Install it first: https://brew.sh"
fi

# 6. Point the Docker CLI at Homebrew's plugin directory
DOCKER_PLUGIN_DIR="$(brew --prefix 2>/dev/null)/lib/docker/cli-plugins"
DOCKER_CONFIG_FILE="$HOME/.docker/config.json"

if [ ! -d "$DOCKER_PLUGIN_DIR" ]; then
  echo "✓ No Homebrew Docker plugins to register — skipping."
elif ! command -v jq >/dev/null; then
  echo "! jq not found — add \"$DOCKER_PLUGIN_DIR\" to cliPluginsExtraDirs in $DOCKER_CONFIG_FILE by hand."
elif [ -f "$DOCKER_CONFIG_FILE" ] && jq -e --arg dir "$DOCKER_PLUGIN_DIR" \
     '(.cliPluginsExtraDirs // []) | index($dir)' "$DOCKER_CONFIG_FILE" >/dev/null; then
  echo "✓ Docker CLI already knows about $DOCKER_PLUGIN_DIR."
else
  mkdir -p "$(dirname "$DOCKER_CONFIG_FILE")"
  [ -f "$DOCKER_CONFIG_FILE" ] || echo '{}' > "$DOCKER_CONFIG_FILE"
  tmp="$(mktemp)"
  jq --arg dir "$DOCKER_PLUGIN_DIR" \
    '.cliPluginsExtraDirs = ((.cliPluginsExtraDirs // []) + [$dir])' \
    "$DOCKER_CONFIG_FILE" > "$tmp"
  mv "$tmp" "$DOCKER_CONFIG_FILE"
  echo "✓ Registered $DOCKER_PLUGIN_DIR with the Docker CLI."
fi

echo "Done. Start a new shell or run: source ~/.zshrc"
