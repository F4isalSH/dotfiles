# dotfiles

My dotfiles.

## Prerequisites

macOS ([Homebrew](https://brew.sh)):

```bash
brew install neovim lazygit ripgrep node && brew install --cask ghostty font-hack-nerd-font
```

Linux Mint:

```bash
sudo apt install build-essential git curl unzip ripgrep npm python3-venv xclip
```

## Install

```bash
git clone https://github.com/F4isalSH/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh
```

This symlinks each folder into `~/.config`.
