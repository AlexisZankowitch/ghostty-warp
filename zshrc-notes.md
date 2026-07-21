# zsh configuration

The zsh config is now tracked in this repo and symlinked into place, so it
syncs across machines automatically.

## How it works
- `zshrc` (in this repo) is the **portable** config — history/completion setup,
  fzf, fzf-tab, zsh plugins, zoxide/atuin/starship/direnv, `~/.local/bin`. It is
  symlinked to `~/.zshrc`. No framework (no oh-my-zsh): starship handles the
  prompt, fzf-tab completion, atuin history.
- `~/.zshrc.local` holds **machine-specific** settings (extra PATHs, tool
  hooks, secrets). It is sourced at the end of `zshrc` and is **not tracked**
  (see `.gitignore`).

## New machine
Run the bootstrap script — it symlinks `~/.zshrc`, seeds `~/.zshrc.local`, and
installs the Brewfile tooling:

```zsh
~/.config/ghostty/install.sh
```

It backs up any existing `~/.zshrc` first and is safe to re-run.

## Adding tools
- Shared/portable → edit `zshrc` in this repo (and add the package to `Brewfile`).
- Only-on-this-machine → edit `~/.zshrc.local`.

## Tab completion (fzf-tab)
Tab completion uses [fzf-tab](https://github.com/Aloxaf/fzf-tab): plain `<TAB>`
opens an fzf picker of candidates you can navigate/highlight (Shift-Tab to go
back). It requires `zstyle ':completion:*' menu no` and must load after
`compinit` but before the widget-wrapping plugins — the ordering is baked into
`zshrc`. It's cloned into `~/.zsh/plugins/` by `install.sh` (not a Homebrew
package), and it replaces fzf's own `completion.zsh` (`**<TAB>`), which is why
that file is not sourced.
