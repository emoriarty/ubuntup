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

These steps need your accounts or a decision from you, so `run.sh` does not do them. Follow them in order.

1. **Restart.** This applies the `docker`, `libvirt` and `kvm` groups.
2. **Check virtualization** with `kvm-ok`. If it fails, enable it in the BIOS. On AMD machines the option is usually called SVM.
3. **Set up SSH access.** See [Remote access](#remote-access).
4. **Sign in to 1Password.**
5. **Tell git who you are:**

   ```bash
   git config --global user.name "Your Name"
   git config --global user.email "you@example.com"
   ```

6. **Install the tmux plugins:** open tmux and press `Ctrl+s`, then `I`.
7. **Prepare Neovim:** follow the [Neovim steps in the dotfiles](https://github.com/emoriarty/dotfiles#neovim).
8. **Sign in to Claude:** run `claude` and follow the link. Then see [Talk to Claude](#talk-to-claude) and [Remote access from Claude](#from-claude).
9. **Try herdr:** run `herdr` in a new terminal. Alacritty opens tmux, so herdr runs inside it there.

## Remote access

SSH works through [Tailscale SSH](https://tailscale.com/docs/features/tailscale-ssh). Only devices signed in to your Tailscale network can connect, you do not open ports on the router, and there are no SSH keys to create, copy or keep in a repository.

### On this machine

1. Join your network and turn on SSH. The command prints a link where you sign in:

   ```bash
   sudo tailscale up --ssh
   ```

   If the machine already joined the network, run `sudo tailscale set --ssh` instead.

2. Stop the machine from suspending when nobody is using it, because a suspended machine does not answer:

   ```bash
   gsettings set org.gnome.settings-daemon.plugins.power sleep-inactive-ac-type nothing
   ```

3. Note its name, which is in the first line of `tailscale status`.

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
