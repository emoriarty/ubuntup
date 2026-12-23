#!/bin/bash
set -euo pipefail

FONTS_DIR="$HOME/.local/share/fonts"
NERD_FONTS_URL="https://github.com/ryanoasis/nerd-fonts/releases/latest/download"

# Downloads a Nerd Font unless the given file from its archive is already there
install_nerd_font() {
  local archive="$1" font_dir="$FONTS_DIR/$2" check_file="$3"

  if [ -f "$font_dir/$check_file" ]; then
    echo "$archive Nerd Font already installed. Skipping..."
    return
  fi

  echo "Installing $archive Nerd Font..."
  mkdir -p "$font_dir"
  wget -q --show-progress "$NERD_FONTS_URL/$archive.zip" -O "$font_dir/$archive.zip"
  unzip -oq "$font_dir/$archive.zip" -d "$font_dir"
  rm "$font_dir/$archive.zip"
  fc-cache -f
  echo "$archive Nerd Font installed successfully."
}

install_nerd_font Meslo MesloLGS MesloLGSNerdFont-Regular.ttf
# Used by the Alacritty configuration in the dotfiles
install_nerd_font FiraCode FiraCode FiraCodeNerdFontMono-Retina.ttf
