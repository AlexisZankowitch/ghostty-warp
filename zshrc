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

# fzf-tab renders completion in an fzf picker, so disable zsh's native menu
# (including the one oh-my-zsh sets) — this lets fzf-tab capture the prefix.
zstyle ':completion:*' menu no
zstyle -d ':completion:*:*:*:*:*' menu 2>/dev/null

# fzf keybindings (Ctrl-T, Ctrl-R, Alt-C).
# Note: fzf-tab supersedes fzf's own completion.zsh (the **<TAB> trigger),
# so we deliberately do NOT source completion.zsh anymore.
[ -f /opt/homebrew/opt/fzf/shell/key-bindings.zsh ] && source /opt/homebrew/opt/fzf/shell/key-bindings.zsh

# fzf-tab: MUST load after compinit, before the widget-wrapping plugins below,
# and be the last thing to bind Tab. Cloned by install.sh (not a brew package).
[ -f "${ZSH_CUSTOM:-$ZSH/custom}/plugins/fzf-tab/fzf-tab.plugin.zsh" ] && source "${ZSH_CUSTOM:-$ZSH/custom}/plugins/fzf-tab/fzf-tab.plugin.zsh"

# zsh plugins (must come AFTER fzf-tab, since they wrap ZLE widgets)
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
