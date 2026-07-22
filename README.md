# Ghostty warped setup

Inspired by: https://github.com/Arakiss/ghostty-warp

What’s included:
- `config` – active Ghostty config (Catppuccin Mocha + Fira Code, keybindings).
- `themes/catppuccin-mocha.conf` – theme reference.
- `fonts/fira-code.conf` – font settings reference.
- `Brewfile` – shell tooling (fzf/fd, zsh plugins, zoxide, atuin, starship, a few CLI niceties).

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
- [colima](https://github.com/abiosoft/colima): Container runtime for macOS — runs the Docker daemon without Docker Desktop.
- [docker](https://github.com/docker/cli): Docker CLI; talks to the colima-managed daemon.
- [docker-compose](https://github.com/docker/compose): Defines and runs multi-container apps via `compose.yaml`.
- [docker-buildx](https://github.com/docker/buildx): BuildKit-based `docker buildx` builder. After install, link it as a CLI plugin: `mkdir -p ~/.docker/cli-plugins && ln -sfn $(brew --prefix)/opt/docker-buildx/bin/docker-buildx ~/.docker/cli-plugins/docker-buildx`.
- [kubernetes-cli](https://github.com/kubernetes/kubectl): `kubectl`, the Kubernetes CLI.
- [kustomize](https://github.com/kubernetes-sigs/kustomize): Template-free customization of Kubernetes manifests.
- [font-fira-code-nerd-font](https://github.com/ryanoasis/nerd-fonts): Fira Code with Nerd Font glyphs for prompt/icons.
- Quick usage? Run `tldr <tool>` for a one-page refresher.

## zsh configuration
See `zshrc-notes.md` for the small block to add to your `~/.zshrc` if you want the shell tooling enabled.

## Restore config
If `config` is ever lost, copy it back into `~/.config/ghostty` and restart Ghostty.
