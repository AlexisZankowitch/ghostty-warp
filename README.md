# Ghostty warped setup

Inspired by: https://github.com/Arakiss/ghostty-warp

What’s included:
- `config` – active Ghostty config (Catppuccin Mocha + Fira Code, keybindings).
- `themes/catppuccin-mocha.conf` – theme reference.
- `fonts/fira-code.conf` – font settings reference.
- `keybindings.md` – Ghostty keybinding cheat sheet.

## Setup
1) Install Ghostty: [macOS installation](https://ghostty.org/docs/install/binary#macos)
2) Clone the repo into your config: `git clone git@github.com:AlexisZankowitch/ghostty-warp.git ~/.config/ghostty`
3) Start Ghostty from your applications

Shell config (zsh, Brewfile tooling including the Fira Code Nerd Font) lives in
the separate `~/Perso/dotfiles` repo — run `~/Perso/dotfiles/install.sh` there.

## Restore config
If `config` is ever lost, copy it back into `~/.config/ghostty` and restart Ghostty.
