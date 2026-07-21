# ~/.zshrc — tracked in ~/.config/ghostty, symlinked into place by install.sh.
# Machine-specific settings (extra PATHs, tool hooks, secrets) go in
# ~/.zshrc.local, which is NOT tracked. It is sourced at the end of this file.

# Path to Oh My Zsh installation.
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="robbyrussell"

# Oh My Zsh plugins (direnv is wired via the hook below, not as a plugin).
plugins=(git)

source $ZSH/oh-my-zsh.sh

# --- User configuration -------------------------------------------------

# Ensure the completion system is loaded (needed by zoxide, fzf, etc.).
autoload -U compinit && compinit

# interactive menu completion (tab/arrow through candidates)
zstyle ':completion:*' menu select

# fzf completion and keybindings
[ -f /opt/homebrew/opt/fzf/shell/completion.zsh ] && source /opt/homebrew/opt/fzf/shell/completion.zsh
[ -f /opt/homebrew/opt/fzf/shell/key-bindings.zsh ] && source /opt/homebrew/opt/fzf/shell/key-bindings.zsh

# zsh plugins
[ -f /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh ] && source /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh
[ -f /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ] && source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# navigation / history / prompt
command -v zoxide   >/dev/null && eval "$(zoxide init zsh)"
command -v atuin    >/dev/null && eval "$(atuin init zsh)"
command -v starship >/dev/null && eval "$(starship init zsh)"

# per-directory environment (loads .envrc on cd)
command -v direnv >/dev/null && eval "$(direnv hook zsh)"

# local bin on PATH
export PATH="$HOME/.local/bin:$PATH"

# Machine-specific overrides (not tracked in git).
[ -f "$HOME/.zshrc.local" ] && source "$HOME/.zshrc.local"
