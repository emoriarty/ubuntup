#!/bin/bash
set -euo pipefail

# Installs the tmux and Neovim plugins that the dotfiles ask for

TPM_DIR="$HOME/.tmux/plugins/tpm"
MASON_PACKAGES_DIR="$HOME/.local/share/nvim/mason/packages"
MASON_PACKAGES=(stylua prettier)

echo "Installing the tmux plugins..."
git -C "$TPM_DIR" pull --ff-only --quiet
"$TPM_DIR/bin/install_plugins"
"$TPM_DIR/bin/update_plugins" all

# Installs the versions in lazy-lock.json, and does nothing if they are in place
echo "Installing the Neovim plugins..."
nvim --headless "+Lazy! restore" +qa

for package in "${MASON_PACKAGES[@]}"; do
  if [ ! -d "$MASON_PACKAGES_DIR/$package" ]; then
    # mise provides npm, which prettier needs
    mise exec -- nvim --headless "+MasonInstall $package" +qa
  fi
done
echo
