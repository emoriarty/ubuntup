# ubuntup

Scripts that turn a fresh Ubuntu install into a workstation for development and for running a home lab. They install the tools, the fonts and the [dotfiles](https://github.com/emoriarty/dotfiles).

The target is **Ubuntu 26.04 LTS Desktop** on an x86-64 machine. Some packages, such as Starship, are missing from the repositories of older releases.

Server configuration is out of scope for this repository.

## Usage

```bash
sudo apt install -y git
git clone https://github.com/emoriarty/ubuntup
cd ubuntup
./run.sh
```

Run it as your own user, not with `sudo`: the script asks for your password when it needs it. You can run it again at any time, because it skips whatever is already installed.

### After the install

1. Log out and back in, so that the `docker`, `libvirt` and `kvm` groups apply.
2. Run `sudo tailscale up` to join your Tailscale network.
3. Run `kvm-ok` to check that virtualization is enabled in the BIOS. On AMD machines the option is usually called SVM.
4. Open tmux and press `Ctrl+s`, then `I`, to install its plugins.

## What `run.sh` does

1. Updates and upgrades the system packages.
2. Installs the tools listed below.
3. Adds your user to the `docker`, `libvirt` and `kvm` groups, so that you can use containers and virtual machines without `sudo`.
4. Installs the MesloLGS and FiraCode Nerd Fonts (`fonts.sh`).
5. Clones the dotfiles into `~/dotfiles` and links them with Stow (`dotfiles.sh`).

> **Security:** membership in the `docker` group is equivalent to root access. Ports published by a container also bypass `ufw` rules.

## What it installs

### Terminal and editing

| Tool | Purpose |
| --- | --- |
| Alacritty | Terminal emulator |
| tmux and tpm | Terminal sessions and panes, and the tmux plugin manager |
| Neovim | Text editor |
| Starship | Shell prompt |
| fzf | Fuzzy finder |
| bat | `cat` with syntax highlighting; the command is `batcat` on Ubuntu |
| tree | Shows folders as a tree |
| wl-clipboard | Copy and paste from the terminal on Wayland |

### Development

| Tool | Purpose |
| --- | --- |
| git and lazygit | Version control, and a terminal UI for it |
| mise | Language versions, environment variables and tasks |
| PostgreSQL and SQLite | Databases |
| build-essential, pkg-config and `-dev` libraries | Compile programs and languages such as Ruby or Python |

### Home lab

| Tool | Purpose |
| --- | --- |
| Docker Engine, Buildx and Compose | Containers, from Docker's official repository |
| lazydocker | Terminal UI for Docker |
| KVM/QEMU and libvirt | Virtual machines |
| virt-manager, `virsh` and `virt-install` | Manage virtual machines from the desktop or the terminal |
| OVMF and swtpm | Virtual UEFI and TPM, required by Windows 11 guests |
| cpu-checker | Provides `kvm-ok` |
| Ansible | Configures the servers from this machine |
| Tailscale | Private network between your machines |

### Utilities

| Tool | Purpose |
| --- | --- |
| 1Password | Password manager |
| htop and btop | System monitors |
| ffmpeg | Audio and video conversion |
| curl, wget and unzip | Download and extract files |
| Stow | Links the dotfiles |
| fontconfig | Registers the installed fonts |

## Dotfiles

`dotfiles.sh` links the configuration for Neovim, tmux, EditorConfig, Starship, Alacritty and Bash. If a file with the same name already exists, such as the `~/.bashrc` that Ubuntu creates, it is renamed to `<file>.backup-<timestamp>` first.

If `~/dotfiles` already exists, the script does not update it. Run `git pull` there to get new changes.

## Files

| File | Contents |
| --- | --- |
| `run.sh` | Entry point |
| `packages.conf` | Package lists |
| `utils.sh` | Install functions |
| `fonts.sh` | MesloLGS and FiraCode Nerd Fonts |
| `dotfiles.sh` | Clones and links the dotfiles |
| `ruby.sh` | Optional: installs rbenv. `run.sh` does not call it, because mise also manages Ruby |

## Adding a tool

- **Available in apt:** add it to the matching list in `packages.conf`.
- **Needs a custom install:** add it to `EXTENDED_DEV_TOOLS` and create an `install_<name>` function in `utils.sh`. If it does not provide a command with that name, use `name::path` to say which file or folder to check.

Update the tables in this README in the same change.
