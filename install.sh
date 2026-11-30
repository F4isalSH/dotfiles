#!/usr/bin/env bash

# Stop the script immediately if any command fails, if an undefined variable
# is used, or if a command in a pipeline fails.
set -euo pipefail

# Figure out the full path to where this script lives (i.e. your dotfiles folder).
DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"

# The first argument you pass is where symlinks will be created.
# If you don't pass anything, it defaults to ~/.config
# Usage: ./install.sh           -> links to ~/.config
#        ./install.sh ~/mydir   -> links to ~/mydir
TARGET_DIR="${1:-$HOME/.config}"

# Create a symlink at $2 pointing to $1.
link() {
    local source="$1" target="$2"

    # If a symlink already exists at that location, remove it so we can
    # create a fresh one pointing to the current dotfiles.
    if [ -L "$target" ]; then
        echo "removing old symlink: $target"
        rm "$target"

    # If a real folder/file (not a symlink) exists, rename it to a
    # timestamped .bak so nothing is lost. The timestamp keeps an existing
    # backup from being overwritten (or, for folders, nested inside).
    elif [ -e "$target" ]; then
        backup="${target}.bak.$(date +%Y%m%d-%H%M%S)"
        echo "backing up existing $target -> $backup"
        mv "$target" "$backup"
    fi

    # Make sure the folder the link goes in exists.
    mkdir -p "$(dirname "$target")"

    # Create a symbolic link: target -> dotfiles. Programs looking at e.g.
    # ~/.config/nvim will actually read from your dotfiles repo.
    ln -s "$source" "$target"
    echo "linked: $target -> $source"
}

# Every folder inside the dotfiles directory (nvim, ghostty, etc.) becomes a
# symlink in the target, e.g. ~/.config/nvim -> dotfiles/nvim.
for dir in "$DOTFILES_DIR"/*/; do
    link "$dir" "$TARGET_DIR/$(basename "$dir")"
done

# On macOS, lazygit ignores ~/.config and reads its config from
# ~/Library/Application Support instead, so link the file there too.
# Only config.yml is linked, so lazygit's own state.yml stays where it is.
if [ "$(uname)" = "Darwin" ]; then
    link "$DOTFILES_DIR/lazygit/config.yml" "$HOME/Library/Application Support/lazygit/config.yml"
fi

echo "done! all configs linked"
