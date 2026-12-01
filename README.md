# Ghostty warped setup

Inspired by: https://github.com/Arakiss/ghostty-warp

What’s included:
- `config` – active Ghostty config (Catppuccin Mocha + Fira Code, keybindings).
- `themes/catppuccin-mocha.conf` – theme reference.
- `fonts/fira-code.conf` – font settings reference.
- `Brewfile` – shell tooling (fzf/fd, zsh plugins, zoxide, atuin, starship, a few CLI niceties).
- `hammerspoon/init.lua` – Hammerspoon config (display-switch hotkeys + window/Safari-tab switcher); symlinked to `~/.hammerspoon/init.lua` by `install.sh`.

## Setup
1) install ghostty [macos installation](https://ghostty.org/docs/install/binary#macos)
2) clone the repo into your config `git clone git@github.com:AlexisZankowitch/ghostty-warp.git ~/.config/ghostty`
3) Run the bootstrap script (symlinks `~/.zshrc`, seeds `~/.zshrc.local`, installs Brewfile tooling):  
   `~/.config/ghostty/install.sh`
4) Start Ghostty from your application

The bootstrap is safe to re-run and backs up any existing `~/.zshrc` before linking.

## Brewfile contents
- [zsh-autosuggestions](https://github.com/zsh-users/zsh-autosuggestions): Fish-like autosuggestions in zsh as you type.
- [zsh-syntax-highlighting](https://github.com/zsh-users/zsh-syntax-highlighting): Colors zsh commands to catch mistakes early.
- [fzf](https://github.com/junegunn/fzf): Fast fuzzy finder for files, history, and more.
- [fd](https://github.com/sharkdp/fd): Faster, simpler `find` used by fzf bindings.
- [zoxide](https://github.com/ajeetdsouza/zoxide): Smart directory jumper powered by frecency.
- [atuin](https://github.com/ellie/atuin): Syncable, searchable shell history.
- [starship](https://github.com/starship/starship): Cross-shell prompt that shows git/status info quickly.
- [ripgrep](https://github.com/BurntSushi/ripgrep): Fast recursive search with sane defaults.
- [bat](https://github.com/sharkdp/bat): `cat` with syntax highlighting and paging.
- [eza](https://github.com/eza-community/eza): Modern `ls` with git/status, icons, and tree views.
- [tldr](https://github.com/tldr-pages/tldr): Concise community-maintained cheatsheets for commands.
- [jq](https://github.com/jqlang/jq): CLI JSON processor for querying and shaping data.
- [direnv](https://github.com/direnv/direnv): Loads/unloads environment variables per directory via `.envrc`.
- [tree-sitter-cli](https://github.com/tree-sitter/tree-sitter): Tree-sitter CLI, needed by nvim-treesitter to compile parsers.
- [fzf-tab](https://github.com/Aloxaf/fzf-tab): Replaces zsh's Tab-completion menu with an fzf picker (navigable, highlighted). Not a Homebrew package — `install.sh` clones it into `~/.zsh/plugins/`.
- [container](https://github.com/apple/container): Apple's container tool — builds/runs OCI containers in lightweight VMs on Apple silicon.
- [colima](https://github.com/abiosoft/colima): Container runtime for macOS — runs the Docker daemon without Docker Desktop.
- [docker](https://github.com/docker/cli): Docker CLI; talks to the colima-managed daemon.
- [docker-compose](https://github.com/docker/compose): Defines and runs multi-container apps via `compose.yaml`.
- [kubernetes-cli](https://github.com/kubernetes/kubectl): `kubectl`, the Kubernetes CLI.
- [kustomize](https://github.com/kubernetes-sigs/kustomize): Template-free customization of Kubernetes manifests.
- [k9s](https://github.com/derailed/k9s): Terminal UI to browse and manage Kubernetes clusters.
- [font-fira-code-nerd-font](https://github.com/ryanoasis/nerd-fonts): Fira Code with Nerd Font glyphs for prompt/icons.
- [hammerspoon](https://github.com/Hammerspoon/hammerspoon): Lua-scriptable macOS automation; drives the multi-display focus hotkeys and the window/tab switcher in `hammerspoon/init.lua`.
- Quick usage? Run `tldr <tool>` for a one-page refresher.

## Hammerspoon

`hammerspoon/init.lua` is symlinked to `~/.hammerspoon/init.lua` by `install.sh`.

### Display switching

- `Ctrl+Alt+Cmd+→` → focus the next display
- `Ctrl+Alt+Cmd+←` → focus the previous display

Each one focuses the frontmost standard window on the target display and parks the pointer in that window's centre, falling back to the centre of the display when it has no windows. With two displays either key just toggles between them.

### Window switcher

- `Ctrl+Alt+Cmd+Space` → open a Spotlight-style picker over every open window, plus every Safari tab

Type to filter, `↑`/`↓` to move, `Enter` to jump, `Esc` to dismiss. Pressing the hotkey again while the picker is open closes it.

Matching is word-oriented rather than fuzzy, the same way [Swhostter](https://github.com/AlexisZankowitch/swhostter) does it: the query is split on whitespace and every term must appear as a contiguous run in the window title, the app name, or the display name — but the terms may land in different fields, so `ghostty local` finds the Ghostty window titled *Local testing* and `grafana dash` finds the Grafana dashboard tab. Matches are ranked, favouring hits that start a word.

Windows come from `hs.window.filter`, which keeps an event-driven cache, so the list spans all displays, all Mission Control Spaces, all Stage Manager sets, and minimized windows (selecting one un-minimizes it). Safari tabs are enumerated over AppleScript on each invocation (~100 ms); when that succeeds, Safari's windows are dropped from the window list so tabs aren't listed twice. If Safari isn't running the tab section is simply empty — the picker never launches it.

Selecting a window activates its app, focuses the window, and moves the pointer to its centre; selecting a tab makes it the current tab, raises its window, and activates Safari. In both cases macOS follows along to the right Space or Stage Manager set.

It also replaces the idea of cycling within the current Stage Manager set, which is not implementable: set membership lives in private WindowServer state with no public API, and off-stage windows report ordinary on-screen frames, so they can't be told apart geometrically either.

### Notes

The config watches the repo directory and reloads itself when a `.lua` file changes, and loads `hs.ipc` so Hammerspoon can be driven from the shell (`hs -c 'hs.reload()'`).

One-time manual steps:
- **Accessibility** permission (System Settings → Privacy & Security → Accessibility → enable Hammerspoon), then click the menu-bar icon → Reload Config. Without it the hotkeys register but cannot enumerate windows, focus them, or move the pointer — the config warns on load when it's missing.
- **Automation** permission for Safari, which macOS prompts for the first time the picker lists tabs.

To change a hotkey, edit the `hs.hotkey.bind` calls at the bottom of each section; `hotkeyModifiers` at the top of the file is shared by all of them.

## zsh configuration
See `zshrc-notes.md` for the small block to add to your `~/.zshrc` if you want the shell tooling enabled.

## Restore config
If `config` is ever lost, copy it back into `~/.config/ghostty` and restart Ghostty.
