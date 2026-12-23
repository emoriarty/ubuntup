# ubuntup

Scripts that turn a fresh Ubuntu install into a workstation for development and for running a home lab. They install the tools, the fonts and the [dotfiles](https://github.com/emoriarty/dotfiles).

The target is **Ubuntu 26.04 LTS Desktop** on an x86-64 machine. Some packages, such as Starship, are missing from the repositories of older releases.

Server configuration is out of scope for this repository.

## Before you erase the old system

Copy these somewhere private, because this repository cannot bring them back:

- `~/.ssh`, if you want to keep your keys or the names in `~/.ssh/config`.
- The `.env` files and other secrets of your projects.
- Work that you have not pushed, and local databases.

## Usage

```bash
sudo apt install -y git
git clone https://github.com/emoriarty/ubuntup
cd ubuntup
./run.sh
```

Run it as your own user, from a terminal on the desktop and not with `sudo`. It starts by asking for the name and email that git writes in your commits. It may ask for your password more than once.

### Running it again

You can run it at any time, for example to update everything or after an error. Each run:

- **Updates** the apt packages, the tools installed with mise, the dotfiles and the tmux plugins.
- **Installs or finishes** whatever is missing or was left halfway.
- **Leaves alone** the rest: your git identity, the Node.js and Ruby versions you use, and any local change in `~/dotfiles`.

To get the latest version of these scripts first, run `git pull`.

### After the install

These steps need your accounts or a decision from you, so `run.sh` does not do them. Follow them in order.

1. **Restart.** This applies the `docker`, `libvirt` and `kvm` groups, and the new keyboard and shell settings.
2. **Check virtualization** with `kvm-ok`. If it fails, enable it in the BIOS. On AMD machines the option is usually called SVM.
3. **Join Tailscale** to reach this machine from others. See [Remote access](#remote-access).
4. **Sign in to 1Password.**
5. **Give GitHub an SSH key.** Create one for this machine, or copy your old one to `~/.ssh`:

   ```bash
   ssh-keygen -t ed25519
   cat ~/.ssh/id_ed25519.pub
   ```

   Add the line it prints to your [GitHub keys](https://github.com/settings/keys), then check it with `ssh -T git@github.com`. If you had a `~/.ssh/config`, bring back only the servers you still use, and never add it to a public repository.
6. **Open Neovim once** with `nvim` and wait: it downloads the language servers. `:Mason` shows the progress. For Ruby projects, see also the [Neovim section of the dotfiles](https://github.com/emoriarty/dotfiles#neovim).
7. **Sign in to Claude:** run `claude` and follow the link. Then see [Talk to Claude](#talk-to-claude) and [Remote access from Claude](#from-claude).
8. **Clone your projects** and put their `.env` files back.
9. **Connect the NAS:** in Files, open **Network** and enter `smb://` followed by the name or address of the NAS.
10. **Choose your keyboard layout** in **Settings > Keyboard**, if you did not do it when you installed Ubuntu.

To try herdr, run `herdr`. Alacritty opens tmux, so herdr runs inside it there.

## Remote access

SSH works through [Tailscale SSH](https://tailscale.com/docs/features/tailscale-ssh). Only devices signed in to your Tailscale network can connect, you do not open ports on the router, and there are no SSH keys to create, copy or keep in a repository.

### On this machine

1. Join your network and turn on SSH. The command prints a link where you sign in:

   ```bash
   sudo tailscale up --ssh
   ```

   If the machine already joined the network, run `sudo tailscale set --ssh` instead.

2. Note its name, which is in the first line of `tailscale status`.

`run.sh` already stops the machine from suspending by itself while it is plugged in, because a suspended machine does not answer.

If you encrypt the disk, the machine asks for the passphrase each time it starts, and you cannot connect until someone types it.

### From another computer or phone

Install [Tailscale](https://tailscale.com/download), sign in with the same account, and connect:

```bash
ssh your-user@machine-name
```

Tailscale may ask you to confirm in the browser. On a computer where you cannot install anything, open the [Tailscale machines page](https://login.tailscale.com/admin/machines) and use its [SSH console](https://tailscale.com/docs/features/tailscale-ssh/tailscale-ssh-console).

### From Claude

Claude's cloud sessions do not use SSH. They reach this machine through Remote Control, which makes only outgoing connections:

1. Open Claude Desktop and sign in.
2. In **Settings > Claude Code > Remote Control**, turn it on and add the folders that Claude may work in.

Without a desktop, run `claude remote-control` in the project folder instead. See the [Remote Control documentation](https://code.claude.com/docs/en/remote-control).

## Talk to Claude

Claude Code can turn your speech into text. You need a microphone connected to this machine, because dictation does not work over SSH.

1. Open **Settings > Sound > Input**, choose the microphone and check that the level moves when you speak.
2. Run `claude`, open `/config` and set the language to the one you speak. The default is English.
3. Type `/voice tap`. With an empty prompt, press space, speak, and press space again to send.

Anthropic's servers transcribe the audio. See the [voice dictation documentation](https://code.claude.com/docs/en/voice-dictation).

## What `run.sh` does

1. Asks for your git name and email, if they are not set.
2. Updates the system packages and installs the tools listed below.
3. Installs Node.js and Ruby with mise, if you have no global version of them.
4. Adds your user to the `docker`, `libvirt` and `kvm` groups, so that you can use containers and virtual machines without `sudo`.
5. Installs the MesloLGS and FiraCode Nerd Fonts (`fonts.sh`).
6. Clones or updates the dotfiles in `~/dotfiles` and links them with Stow (`dotfiles.sh`).
7. Creates your PostgreSQL user, uses Caps Lock as Ctrl and turns off automatic suspend while plugged in (`settings.sh`).
8. Installs the tmux and Neovim plugins (`plugins.sh`).

> **Security:** membership in the `docker` group is equivalent to root access. Ports published by a container also bypass `ufw` rules.

## What it installs

### Terminal and editing

| Tool | Purpose |
| --- | --- |
| Alacritty | Terminal emulator |
| tmux and tpm | Terminal sessions and panes, and the tmux plugin manager |
| herdr | Terminal sessions and panes for coding agents, installed with mise |
| Neovim | Text editor |
| Starship | Shell prompt |
| fzf | Fuzzy finder |
| bat | `cat` with syntax highlighting; the command is `batcat` on Ubuntu |
| ripgrep | Fast text search, used by Neovim |
| tree | Shows folders as a tree |
| wl-clipboard | Copy and paste from the terminal on Wayland |

### Development

| Tool | Purpose |
| --- | --- |
| git and lazygit | Version control, and a terminal UI for it |
| Claude Code | Claude in the terminal, from the stable channel; the command is `claude` |
| Claude Desktop | Claude as a desktop app, in beta for Linux |
| mise | Language versions, environment variables and tasks |
| Node.js and Ruby | Installed with mise: the LTS version of Node.js and the latest Ruby |
| PostgreSQL and SQLite | Databases |
| build-essential, pkg-config and `-dev` libraries | Compile programs and languages such as Ruby or Python |

### Home lab

| Tool | Purpose |
| --- | --- |
| Docker Engine, Buildx and Compose | Containers, from Docker's official repository |
| lazydocker | Terminal UI for Docker, installed with mise |
| KVM/QEMU and libvirt | Virtual machines |
| virt-manager, `virsh` and `virt-install` | Manage virtual machines from the desktop or the terminal |
| OVMF and swtpm | Virtual UEFI and TPM, required by Windows 11 guests |
| cpu-checker | Provides `kvm-ok` |
| Ansible | Configures the servers from this machine |
| Tailscale | Private network between your machines, and SSH access to this one |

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

If `~/dotfiles` already exists, the script gets the new changes from GitHub. If they conflict with changes you made there, it keeps yours and shows a warning.

## Files

| File | Contents |
| --- | --- |
| `run.sh` | Entry point |
| `packages.conf` | Package lists |
| `utils.sh` | Install functions |
| `fonts.sh` | MesloLGS and FiraCode Nerd Fonts |
| `dotfiles.sh` | Clones and links the dotfiles |
| `settings.sh` | PostgreSQL user, keyboard and suspend settings |
| `plugins.sh` | tmux and Neovim plugins |
| `ruby.sh` | Optional: installs rbenv. `run.sh` does not call it, because mise also manages Ruby |

## Adding a tool

- **Available in apt:** add it to the matching list in `packages.conf`.
- **Available in mise:** add it to `MISE_TOOLS` in `packages.conf`.
- **Needs a custom install:** add it to `EXTENDED_DEV_TOOLS` and create an `install_<name>` function in `utils.sh`. If it does not provide a command with that name, use `name::path` to say which file or folder to check.

Update the tables in this README in the same change.
