# dotfiles

## Prerequisites

- `git`
- [`just`](https://github.com/casey/just) (`brew install just` / `sudo dnf install just` / `sudo apt install just`)

## Install

```
git clone https://github.com/NatsuCamellia/dotfiles.git ~/dotfiles
cd ~/dotfiles
just setup   # = just deps + just update + just stow
```

`just deps` installs `git`, `stow`, `tmux` and `neovim`:

- macOS: Homebrew
- Fedora: dnf
- Ubuntu/Debian: apt for `git` and `stow`; neovim from the official release tarball and tmux built from the official release source, both into `~/.local/stow/<pkg>`. Pin versions with `NVIM_VERSION=v0.11.5 TMUX_VERSION=3.5a just deps`.

`just stow` creates `~/.config` and `~/.local/{bin,lib,share,state}` first (so stow links files inside them instead of replacing the whole directory with a symlink), then:

- `just stow-dotfiles`: `stow .` from the repo into `~`
- `just stow-local`: stows every package in `~/.local/stow` into `~/.local`

## Update

```
just update   # git pull + shallow submodule update
```

## Tool-Specific Instructions

### Git

Move `.gitconfig` to `.config/git/config.local`. This allows Git to source `.config/git/config` first and then include your local config later, ensuring your sensitive config is not in the repo.

### Tmux

Press `<prefix> + I` (`Ctrl-Space` + `Shift-I`) to install tmux plugins after stowing the dotfiles. See more on [tmux-plugins/tpm](https://github.com/tmux-plugins/tpm).

