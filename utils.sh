#!/bin/bash

function is_installed() {
  # "dpkg -s" also succeeds for packages that are removed or half installed
  local package="$1"
  [ "$(dpkg-query -W -f='${db:Status-Status}' "$package" 2> /dev/null)" = "installed" ]
}


# Function to install packages if not already installed
function install_package() {
  local packages=("$@")
  local to_install=()

  for pkg in "${packages[@]}"; do
    if ! is_installed "$pkg"; then
      to_install+=("$pkg")
    fi
  done

  if [ ${#to_install[@]} -ne 0 ]; then
    echo "Installing packages: ${to_install[*]}"
    sudo apt install -y "${to_install[@]}"
  fi
}

function is_extended_package_installed() {
  local package="$1"

  if [[ "$package" == *::* ]]; then
    local path="${package##*::}"

    # Expand ~ manually
    [[ "$path" == ~* ]] && path="${path/#\~/$HOME}"

    [[ -e "$path" ]]  # Checks whether file or directory exists
    return $?
  else
    command -v "$package" &> /dev/null
    return $?
  fi
}


# Function to install packages if not already installed
function install_extended_package() {
  local packages=("$@")
  local to_install=()

  # Identify packages that are not installed
  for pkg in "${packages[@]}"; do
    if ! is_extended_package_installed "$pkg"; then
      to_install+=("$pkg")
    fi
  done

  # Install missing packages
  if [ ${#to_install[@]} -ne 0 ]; then
    echo "📦 Installing packages: ${to_install[*]}"
    for pkg in "${to_install[@]}"; do
      local name="${pkg%%::*}"
      local install_func="install_${name}"

      if declare -f "$install_func" > /dev/null; then
        echo "▶️ Running $install_func"
        "$install_func"
      else
        echo "⚠️ Function $install_func not found"
      fi
    done
  else
    echo "✅ All packages are already installed."
  fi
}


function install_tpm() {
  local tpm_path="$HOME/.tmux/plugins/tpm"

  if ! [ -d "$tpm_path" ]; then
    git clone https://github.com/tmux-plugins/tpm "$tpm_path"
  fi
}

function install_mise() {
  sudo apt update -y && sudo apt install -y gpg sudo wget curl
  sudo install -dm 755 /etc/apt/keyrings
  wget -qO - https://mise.jdx.dev/gpg-key.pub | gpg --dearmor | sudo tee /etc/apt/keyrings/mise-archive-keyring.gpg 1> /dev/null
  echo "deb [signed-by=/etc/apt/keyrings/mise-archive-keyring.gpg arch=amd64] https://mise.jdx.dev/deb stable main" | sudo tee /etc/apt/sources.list.d/mise.list
  sudo apt update
  sudo apt install -y mise
}

function install_1password() {
  sudo apt update -y && sudo apt install -y gpg sudo wget curl
  sudo install -dm 755 /usr/share/keyrings
  curl -sS https://downloads.1password.com/linux/keys/1password.asc | sudo gpg --batch --yes --dearmor --output /usr/share/keyrings/1password-archive-keyring.gpg
  echo 'deb [arch=amd64 signed-by=/usr/share/keyrings/1password-archive-keyring.gpg] https://downloads.1password.com/linux/debian/amd64 stable main' | sudo tee /etc/apt/sources.list.d/1password.list
  sudo mkdir -p /etc/debsig/policies/AC2D62742012EA22/
  curl -sS https://downloads.1password.com/linux/deb/debsig/1password.pol | sudo tee /etc/debsig/policies/AC2D62742012EA22/1password.pol
  sudo mkdir -p /usr/share/debsig/keyrings/AC2D62742012EA22
  curl -sS https://downloads.1password.com/linux/keys/1password.asc | sudo gpg --batch --yes --dearmor --output /usr/share/debsig/keyrings/AC2D62742012EA22/debsig.gpg
  sudo apt update
  sudo apt install -y 1password
}

# https://code.claude.com/docs/en/setup#install-with-linux-package-managers
function install_claude() {
  sudo install -dm 755 /etc/apt/keyrings
  sudo curl -fsSL https://downloads.claude.ai/keys/claude-code.asc -o /etc/apt/keyrings/claude-code.asc
  echo "deb [signed-by=/etc/apt/keyrings/claude-code.asc] https://downloads.claude.ai/claude-code/apt/stable stable main" | sudo tee /etc/apt/sources.list.d/claude-code.list > /dev/null
  sudo apt update
  sudo apt install -y claude-code
}

# https://code.claude.com/docs/en/desktop-linux
function install_claude-desktop() {
  sudo curl -fsSL https://downloads.claude.ai/claude-desktop/key.asc -o /usr/share/keyrings/claude-desktop-archive-keyring.asc
  echo "deb [arch=amd64,arm64 signed-by=/usr/share/keyrings/claude-desktop-archive-keyring.asc] https://downloads.claude.ai/claude-desktop/apt/stable stable main" | sudo tee /etc/apt/sources.list.d/claude-desktop.list > /dev/null
  sudo apt update
  sudo apt install -y claude-desktop
}

# Installs the tools from MISE_TOOLS that are missing and updates the others
function install_mise_tools() {
  mise use --global "$@"
  mise upgrade "$@"
}

# Installs a language only if mise has no global version of it
function install_mise_languages() {
  local language

  for language in "$@"; do
    if [ "$(mise ls --global --json "${language%%@*}")" = "[]" ]; then
      mise use --global --pin "$language"
    fi
  done

  # Finish installs that a previous run left halfway
  mise install
}

# Prints the Ubuntu release codename, also on derivatives such as Linux Mint
function ubuntu_codename() {
  (. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}")
}

# https://docs.docker.com/engine/install/ubuntu/
function install_docker() {
  sudo install -dm 755 /etc/apt/keyrings
  sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
  sudo chmod a+r /etc/apt/keyrings/docker.asc
  echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu $(ubuntu_codename) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
  sudo apt update
  sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
}

# https://pkgs.tailscale.com/stable
function install_tailscale() {
  local base_url
  base_url="https://pkgs.tailscale.com/stable/ubuntu/$(ubuntu_codename)"

  sudo install -dm 755 /usr/share/keyrings
  sudo curl -fsSL "$base_url.noarmor.gpg" -o /usr/share/keyrings/tailscale-archive-keyring.gpg
  sudo curl -fsSL "$base_url.tailscale-keyring.list" -o /etc/apt/sources.list.d/tailscale.list
  sudo apt update
  sudo apt install -y tailscale
}

# Lets the current user manage containers and VMs without sudo.
# Membership in the docker group is equivalent to root access.
function add_user_to_lab_groups() {
  local user group
  user="$(id -un)"

  for group in docker libvirt kvm; do
    if getent group "$group" > /dev/null; then
      sudo usermod -aG "$group" "$user"
    fi
  done
}

# Asks for the name and email that git writes in commits, unless they are set.
# They are not in this repository because it is public.
function configure_git_identity() {
  local key value

  for key in user.name user.email; do
    if [ -n "$(git config --global "$key")" ]; then
      continue
    fi

    if [ ! -t 0 ]; then
      echo "⚠️ git $key is not set. Run: git config --global $key \"...\""
      continue
    fi

    read -rp "Value for git $key (empty to skip): " value
    if [ -n "$value" ]; then
      git config --global "$key" "$value"
    fi
  done
}
