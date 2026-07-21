# zsh configuration

The zsh config is now tracked in this repo and symlinked into place, so it
syncs across machines automatically.

## How it works
- `zshrc` (in this repo) is the **portable** config — oh-my-zsh, completions,
  fzf, zsh plugins, zoxide/atuin/starship/direnv, `~/.local/bin`. It is
  symlinked to `~/.zshrc`.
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
