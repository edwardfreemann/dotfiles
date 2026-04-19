# dotfiles

Terminal setup: Ghostty + tmux + starship + zsh, Catppuccin Mocha, JetBrains Mono.

## What's here

| File                          | Symlinked to                          |
| ----------------------------- | ------------------------------------- |
| `zshrc`                       | `~/.zshrc`                            |
| `tmux.conf`                   | `~/.tmux.conf`                        |
| `config/ghostty/config`       | `~/.config/ghostty/config`            |
| `config/starship.toml`        | `~/.config/starship.toml`             |

## Install on a new Mac

```sh
# 1. dependencies
brew install --cask ghostty font-jetbrains-mono
brew install tmux starship zoxide fzf atuin carapace eza

# 2. clone this repo
git clone <repo-url> ~/dotfiles

# 3. symlink
ln -s ~/dotfiles/zshrc ~/.zshrc
ln -s ~/dotfiles/tmux.conf ~/.tmux.conf
mkdir -p ~/.config/ghostty
ln -s ~/dotfiles/config/ghostty/config ~/.config/ghostty/config
ln -s ~/dotfiles/config/starship.toml ~/.config/starship.toml

# 4. tmux plugin manager + plugins
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
~/.tmux/plugins/tpm/bin/install_plugins
```

## Workflow

Edits to `~/.zshrc` etc. are edits to this repo (they're symlinks). Commit and
push when you like what you see.
