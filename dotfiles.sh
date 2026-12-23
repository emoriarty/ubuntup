#!/bin/bash
set -euo pipefail

REPO_URL="https://github.com/emoriarty/dotfiles"
REPO_DIR="$HOME/dotfiles"
STOW_PACKAGES=(nvim tmux editorconfig starship alacritty bash_ubuntu)

if [ -d "$REPO_DIR" ]; then
  echo "Repository '$REPO_DIR' already exists. Skipping clone"
else
  git clone "$REPO_URL" "$REPO_DIR"
fi

# Stow refuses to replace existing files, and Ubuntu creates ~/.bashrc for every
# user. Move those files aside, but leave the ones that already point to the repo.
backup_conflicts() {
  local package="$1" file target backup

  while IFS= read -r -d '' file; do
    target="$HOME/${file#"$REPO_DIR/$package/"}"

    if [ -e "$target" ] && [ ! "$target" -ef "$file" ]; then
      backup="$target.backup-$(date +%Y%m%d%H%M%S)"
      mv "$target" "$backup"
      echo "Moved existing $target to $backup"
    fi
  done < <(find "$REPO_DIR/$package" -type f -print0)
}

for package in "${STOW_PACKAGES[@]}"; do
  backup_conflicts "$package"
  stow --dir="$REPO_DIR" --target="$HOME" "$package"
done
