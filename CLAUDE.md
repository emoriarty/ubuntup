# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

This is an Ubuntu development environment setup automation tool. It installs system utilities, development tools, and configures dotfiles from a separate repository.

## Architecture

The codebase follows a modular bash scripting architecture:

- **run.sh**: Main entry point that orchestrates the setup process
- **packages.conf**: Configuration file defining package arrays (SYSTEM_UTILS, DEV_TOOLS, VIRTUALIZATION_TOOLS, MISE_TOOLS, MISE_LANGUAGES, EXTENDED_DEV_TOOLS)
- **utils.sh**: Utility functions library containing installation helpers
- **dotfiles.sh**: Manages dotfiles installation via stow from the emoriarty/dotfiles repository
- **fonts.sh**: Installs the MesloLGS and FiraCode Nerd Fonts (Alacritty uses FiraCode)
- **settings.sh**: Creates the PostgreSQL user and changes the keyboard and suspend settings
- **plugins.sh**: Installs the tmux and Neovim plugins that the dotfiles ask for
- **ruby.sh**: Optional, sets up rbenv and ruby-build. `run.sh` does not call it because mise also manages Ruby

### Package Installation Strategy

The scripts must be idempotent: a new run updates what is installed, finishes what is missing and changes nothing else. It must never overwrite a choice that the user made.

The system uses three distinct installation approaches:

1. **Standard packages** (via `install_package`): Uses dpkg to check if packages are installed, then installs via apt
2. **Extended packages** (via `install_extended_package`): Supports custom installation functions and path-based verification using the `::` separator syntax (e.g., `tpm::~/.tmux/plugins/tpm`)
3. **mise tools** (via `install_mise_tools` and `install_mise_languages`): MISE_TOOLS are updated on every run; MISE_LANGUAGES are installed only if there is no global version

For extended packages, the system looks for a corresponding `install_<package_name>` function (e.g., `install_docker`, `install_mise`). If the package uses path verification (contains `::`), it checks file/directory existence instead of command availability.

## Running the Setup

```bash
./run.sh
```

This will:
1. Ask for the git name and email if they are not set
2. Finish interrupted installs, then update and upgrade apt packages
3. Install the packages from the SYSTEM_UTILS, DEV_TOOLS and VIRTUALIZATION_TOOLS arrays
4. Install extended development tools from EXTENDED_DEV_TOOLS array
5. Install and update the mise tools, and install the missing languages
6. Clean up apt cache
7. Add the user to the docker, libvirt and kvm groups
8. Run fonts.sh, dotfiles.sh, settings.sh and plugins.sh

## Testing Changes

There's no formal test suite. To test changes:

1. Test individual utility functions in isolation:
   ```bash
   source utils.sh
   # Test specific functions
   is_installed "curl"
   is_extended_package_installed "docker"
   ```

2. Test package installation without running full setup:
   ```bash
   source utils.sh
   source packages.conf
   install_package "neofetch"
   ```

3. For dotfiles changes, run:
   ```bash
   ./dotfiles.sh
   ```

## Adding New Packages

### Standard APT packages
Add to appropriate array in `packages.conf`:
- `SYSTEM_UTILS`: System-level utilities
- `DEV_TOOLS`: Development tools available in apt

### Extended packages
1. Add to `EXTENDED_DEV_TOOLS` array in `packages.conf`
2. If custom installation needed, create `install_<package_name>` function in `utils.sh`
3. Use `package::path` syntax if verification should check file/directory existence

Example:
```bash
# In packages.conf
EXTENDED_DEV_TOOLS=(
  mypackage::~/.config/mypackage
)

# In utils.sh
function install_mypackage() {
  # Custom installation logic
}
```

### Documentation
README.md lists every installed tool and what `run.sh` does. Update it in the same change whenever a package is added or removed, or the setup steps change.

## Dotfiles Integration

The dotfiles.sh script uses GNU Stow to symlink configurations from https://github.com/emoriarty/dotfiles. When modifying this script:
- Maintain the STOW_PACKAGES array (nvim, tmux, editorconfig, starship, alacritty, bash_ubuntu)

## Important Notes

- All scripts use `set -e` or `set -euo pipefail` for error handling
- Path expansion: The `is_extended_package_installed` function manually expands `~` to `$HOME`
- The target system is Ubuntu 26.04 LTS; some packages (e.g. starship) are not in the apt repositories of older releases
- dotfiles.sh renames existing files that conflict with the dotfiles to `<file>.backup-<timestamp>`
