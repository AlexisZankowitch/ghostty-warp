# ~/.zshrc — tracked in ~/.config/ghostty, symlinked into place by install.sh.
# Machine-specific settings (extra PATHs, tool hooks, secrets) go in
# ~/.zshrc.local, which is NOT tracked. It is sourced at the end of this file.
#
# No framework (oh-my-zsh, etc.): starship draws the prompt, fzf-tab handles
# completion, atuin handles history search. This keeps the config self-contained.

# --- Shell behaviour ----------------------------------------------------
bindkey -e                       # emacs keybindings

# Word boundaries for M-backspace / M-f / M-b: stop at / and . so paths are
# killed segment by segment, but keep - and _ so "mega-budget" is one word.
WORDCHARS='_-'

# History
HISTFILE="$HOME/.zsh_history"
HISTSIZE=50000
SAVEHIST=50000
setopt SHARE_HISTORY HIST_IGNORE_DUPS HIST_IGNORE_SPACE HIST_REDUCE_BLANKS

# --- Completion ---------------------------------------------------------
autoload -U compinit && compinit

# fzf-tab renders completion in an fzf picker, so disable zsh's native menu —
# this lets fzf-tab capture the unambiguous prefix.
zstyle ':completion:*' menu no
# case-insensitive matching
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'

# fzf keybindings (Ctrl-T, Ctrl-R, Alt-C).
# Note: fzf-tab supersedes fzf's own completion.zsh (the **<TAB> trigger),
# so we deliberately do NOT source completion.zsh.
[ -f /opt/homebrew/opt/fzf/shell/key-bindings.zsh ] && source /opt/homebrew/opt/fzf/shell/key-bindings.zsh

# fzf-tab: MUST load after compinit, before the widget-wrapping plugins below,
# and be the last thing to bind Tab. Cloned by install.sh (not a brew package).
[ -f "$HOME/.zsh/plugins/fzf-tab/fzf-tab.plugin.zsh" ] && source "$HOME/.zsh/plugins/fzf-tab/fzf-tab.plugin.zsh"

# zsh plugins (must come AFTER fzf-tab, since they wrap ZLE widgets)
[ -f /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh ] && source /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh
[ -f /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ] && source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# --- Tools --------------------------------------------------------------
# navigation / history / prompt (atuin after fzf so it owns Ctrl-R)
command -v zoxide   >/dev/null && eval "$(zoxide init zsh)"
command -v atuin    >/dev/null && eval "$(atuin init zsh)"
command -v starship >/dev/null && eval "$(starship init zsh)"

# per-directory environment (loads .envrc on cd)
command -v direnv >/dev/null && eval "$(direnv hook zsh)"

# local bin on PATH
export PATH="$HOME/.local/bin:$PATH"

# Machine-specific overrides (not tracked in git).
[ -f "$HOME/.zshrc.local" ] && source "$HOME/.zshrc.local"

# AsyncAPI CLI Autocomplete

ASYNCAPI_AC_ZSH_SETUP_PATH=/Users/a.zankowitch/Library/Caches/@asyncapi/cli/autocomplete/zsh_setup && test -f $ASYNCAPI_AC_ZSH_SETUP_PATH && source $ASYNCAPI_AC_ZSH_SETUP_PATH; # asyncapi autocomplete setup


