# Profiles

The installer has two profiles. Both install the same shell setup and developer tools. Desktop adds GUI apps.

| | Desktop | Server |
| :--- | :-: | :-: |
| zsh config, starship prompt, git config | yes | yes |
| Dev utilities: fzf, ripgrep, fd, bat, eza, zoxide, btop, tmux, tree, jq, lazygit, delta | yes | yes |
| Node (nvm), Bun, Go, Rust (rustup), Python (uv) | yes | yes |
| gh, Claude Code, herdr TUI | yes | yes |
| [Kiri](https://runkiri.com) with docker, Compose and buildx; lazydocker, kubectl, k9s, kubectx and kubens | yes | yes (Kiri's engine without its window) |
| NetBird | GUI | CLI |
| Zed (AI disabled), Ghostty, Herdr app, JetBrainsMono Nerd Font | yes | no |

## macOS

Everything comes from Homebrew, apart from what has its own installer on [both systems](#on-both-systems): Node, Bun, Rust, Python (through uv), Claude Code and NetBird.

Formulae, for both profiles: git, curl, wget, jq, starship, zsh-autosuggestions, zsh-syntax-highlighting, fzf, ripgrep, fd, bat, eza, zoxide, btop, tmux, tree, lazygit, git-delta, go, uv, gh, herdr (the TUI), lazydocker, kubernetes-cli, k9s and kubectx.

Kiri, for both profiles, is a cask from its own tap (`libracoder/kiri/kiri`).

Casks, desktop only: Ghostty, Zed, the Herdr app (`herdr-app`, Apple silicon only) and the JetBrainsMono Nerd Font. A cask is skipped if the app or font is already installed by hand (an app counts in `/Applications` or `~/Applications`). If a cask fails to install, the installer warns and continues.

Containers run on Kiri; see [Containers (Kiri)](#containers-kiri).

## Linux (Debian and Ubuntu)

- **apt:** zsh, git, curl, wget, unzip, ca-certificates, gnupg, build-essential, vim, jq, ripgrep, fd-find, bat, tree, tmux, btop, zsh-autosuggestions and zsh-syntax-highlighting. eza and git-delta come from apt when your release has them.
- **Desktop only, apt:** fontconfig, fonts-noto-cjk and python3.
- **GitHub releases**, installed to `~/.local/bin` when not already on your `PATH`: starship, fzf, eza, delta, lazygit, lazydocker, k9s, kubectx and kubens. zoxide comes from its own install script and kubectl from dl.k8s.io. gh comes from GitHub’s apt repository.
- `fd` and `bat` are linked into `~/.local/bin`, because Debian names them `fdfind` and `batcat`.
- **Go** is installed from the official tarball to `/usr/local/go`.
- **Kiri**, from its install script; see [Containers (Kiri)](#containers-kiri).
- **Desktop apps:** Zed (its install script), Ghostty (the `ghostty-ubuntu` .deb build), the Herdr app (its install script: the app in `~/.local/share/herdr-app` with a launcher entry, `herdr-app` and herdr-core's `hc` in `~/.local/bin`; it updates itself) and the JetBrainsMono Nerd Font (into `~/.local/share/fonts`).
- zsh is set as your login shell. Where that is not possible (accounts managed by a directory service), `~/.bashrc` hands interactive shells to zsh instead, with a line marked `# dotfiles-managed`. Non-interactive bash sessions (scp, rsync, remote commands) are not affected.

## On both systems

- **Node** through nvm, with the latest LTS as the default.
- **Bun**, **Rust** through rustup, and **Python** through uv (`uv python install --default`, which puts `python` and `python3` in `~/.local/bin`).
- **Claude Code**, the **herdr** TUI and **NetBird**, each from its official installer (on macOS herdr is a formula). The Herdr app, the GUI, is desktop only; it's a separate program from the TUI, with its own server (herdr-core), so agents started in one don't show in the other. The server profile installs NetBird without its GUI.
- **zsh completions** for gh, kubectl, docker, uv, rustup and cargo, generated once at install into `~/.local/share/zsh/site-functions`.

## Containers (Kiri)

Containers run on [Kiri](https://runkiri.com), a small, fast engine that speaks the Docker API: `docker`, `docker compose`, `docker buildx`, Dockerfiles and images work as they do with Docker, and the `kiri` command adds Kiri's own (`kiri share`, `kiri k8s`, …). Kiri is in beta, so if it fails to install the run warns and carries on.

- **macOS, both profiles:** Kiri.app, from Kiri's Homebrew tap, runs the engine in one small Linux VM and brings its own docker CLI, Compose and buildx. The installer runs `kiri setup --use --no-domains`: the `kiri` docker context, made current; the `docker` and `kiri` commands in `~/.kiri/bin`; the engine at login. Kiri updates itself. Open Kiri from Applications for its window and menu bar, and to turn on `*.kiri.local` names (they need your password).
- **Linux, desktop:** the `kiri` package, the engine as the systemd service `kiri.service` on the machine's own kernel (no VM), with its docker CLI, Compose and buildx, and on x86-64 its window (`kiri ui`).
- **Linux, server:** `kiri-lite`, the engine alone, so no GUI libraries, with Docker's CLI, Compose and buildx (`docker-ce-cli`, `docker-buildx-plugin`, `docker-compose-plugin`) from Docker's apt repository, without Docker's engine. A machine keeps the Kiri package it already has, so changing its profile doesn't swap `kiri` and `kiri-lite`.
- **Linux, both:** `kiri host-access` adds you to the `kiri` group, which owns Kiri's socket (`/run/kiri/docker.sock`), and starts the service at boot. The group is root-equivalent, like the `docker` group. The final shell starts with it active, so you don't need to log out. docker gets a `kiri` context, made current unless you chose another. Kiri needs systemd: without it, the installer warns and skips containers. There's no apt repository for Kiri yet, so the installer doesn't upgrade it; when a newer version is out it says so, with the command (upgrading restarts the engine, which stops its containers).

**Coming from Docker.** A machine set up before Kiri keeps Colima or Docker Engine, and its images and volumes, until you remove them (on macOS, Colima's login service is stopped so it doesn't take docker back at every login): the installer switches docker to the `kiri` context and prints the commands to remove the old engine once Kiri works for you. On Linux, Docker's CLI stays and talks to Kiri. While Docker Engine runs it keeps `/var/run/docker.sock`, which tools that ignore docker contexts (Testcontainers, docker-py, IDE plugins) use; Kiri links that path to itself when nothing else has it. On a Mac, `kiri import desktop-linux` copies Docker Desktop's images and volumes over (Colima's aren't supported).

The language installers are told not to edit your shell rc files. Their `PATH` setup lives in the zsh config instead; see [Shell](shell.md). The exception is Kiri on macOS: its setup adds `~/.kiri/bin` to `PATH` with one marked line in `~/.zprofile` and `~/.zshrc`, and can't be told not to.
