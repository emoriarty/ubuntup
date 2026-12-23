#!/bin/bash

# Print the logo
print_logo() {
    cat << "EOF"


   __  ______  __  ___   __________  ______ 
  / / / / __ )/ / / / | / /_  __/ / / / __ \
 / / / / __  / / / /  |/ / / / / / / / /_/ /
/ /_/ / /_/ / /_/ / /|  / / / / /_/ / ____/ 
\____/_____/\____/_/ |_/ /_/  \____/_/                                                 


EOF
}

# Clear the terminal and print the logo
clear
print_logo

# Exit on any error
set -e

# Allow running the script from any directory
cd "$(dirname "${BASH_SOURCE[0]}")"

# Source the package list
if [ ! -f "utils.sh" ]; then
  echo "Error: utils.sh not found!"
  exit 1
fi

source utils.sh

# Source the package list
if [ ! -f "packages.conf" ]; then
  echo "Error: packages.conf not found!"
  exit 1
fi

source packages.conf

# Ask first, so that the rest can run unattended
configure_git_identity

# Finish package installs that a previous run left halfway
sudo dpkg --configure -a

# Update APT
echo "Updating apt..."
sudo apt update

# Upgrade packages
echo "Upgrading packages..."
sudo apt upgrade -y

# Install APT packages
echo "Installing packages..."
install_package "${SYSTEM_UTILS[@]}"
install_package "${DEV_TOOLS[@]}"
install_package "${VIRTUALIZATION_TOOLS[@]}"
install_extended_package "${EXTENDED_DEV_TOOLS[@]}"
install_mise_tools "${MISE_TOOLS[@]}"
install_mise_languages "${MISE_LANGUAGES[@]}"

# Clean up APT
sudo apt clean

add_user_to_lab_groups

bash fonts.sh
bash dotfiles.sh
bash settings.sh
bash plugins.sh

cat << "EOF"

✅ Setup finished. Remaining manual steps:
  1. Restart to apply the docker, libvirt and kvm groups
  2. Run "sudo tailscale up --ssh" to join your tailnet and allow SSH from it
  3. Run "kvm-ok" to check that virtualization is enabled in the BIOS

See "After the install" in README.md for the details and the other steps.
EOF
