# shellcheck shell=bash
# macOS: Homebrew packages and Kiri, the container engine.

BREW_FORMULAE=(
    # core
    git curl wget jq starship zsh-autosuggestions zsh-syntax-highlighting
    # dev utilities
    fzf ripgrep fd bat eza zoxide btop tmux tree lazygit git-delta
    # languages (node, bun, rust come from their own installers)
    go uv
    # cli tools
    gh herdr
    # containers (Kiri, from its own tap, brings the docker CLI, Compose and buildx)
    lazydocker kubernetes-cli k9s kubectx
)

# cask|path that means it's already installed (e.g. installed by hand, outside Homebrew;
# see app_present). herdr-app is the Herdr GUI; the herdr TUI formula is in both profiles.
BREW_CASKS_DESKTOP=(
    "ghostty|/Applications/Ghostty.app"
    "zed|/Applications/Zed.app"
    "herdr-app|/Applications/Herdr.app"
    "font-jetbrains-mono-nerd-font|$HOME/Library/Fonts/JetBrainsMonoNerdFont-Regular.ttf"
)

# True if the app or file is there; an /Applications path also counts in ~/Applications.
app_present() {
    [ -e "$1" ] && return 0
    case "$1" in
        /Applications/*) [ -e "$HOME$1" ] ;;
        *) return 1 ;;
    esac
}

ensure_brew_on_path() {
    local brew_bin
    for brew_bin in /opt/homebrew/bin/brew /usr/local/bin/brew; do
        if [ -x "$brew_bin" ]; then
            eval "$("$brew_bin" shellenv)"
            return 0
        fi
    done
    return 1
}

install_homebrew() {
    if ensure_brew_on_path; then
        skip "Homebrew already installed"
        return 0
    fi
    info "Installing Homebrew"
    NONINTERACTIVE=1 run_remote https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh bash
    ensure_brew_on_path || die "Homebrew installed but brew is not on PATH"
}

macos_install_packages() {
    local profile="$1" installed missing=() formula entry cask path

    section "Homebrew packages"
    install_homebrew

    installed=" $(brew list --formula -1 | tr '\n' ' ') "
    for formula in "${BREW_FORMULAE[@]}"; do
        case "$installed" in
            *" $formula "*) ;;
            *) missing+=("$formula") ;;
        esac
    done

    if [ ${#missing[@]} -gt 0 ]; then
        info "Installing: ${missing[*]}"
        brew install --quiet "${missing[@]}"
    fi
    ok "Formulae ready (${#BREW_FORMULAE[@]})"

    [ "$profile" = desktop ] || return 0

    installed=" $(brew list --cask -1 | tr '\n' ' ') "
    for entry in "${BREW_CASKS_DESKTOP[@]}"; do
        IFS='|' read -r cask path <<<"$entry"
        case "$installed" in *" $cask "*) continue ;; esac
        if app_present "$path"; then
            skip "$cask already installed"
            continue
        fi
        info "Installing $cask"
        brew install --quiet --cask "$cask" || note "Could not install $cask; install it yourself and re-run"
    done
    ok "Desktop apps ready"
}

# Kiri (https://runkiri.com): Docker's API in one small Linux VM, with its own docker CLI, Compose
# and buildx, from its Homebrew tap. Kiri updates itself. Its `kiri setup` adds ~/.kiri/bin to PATH
# with one marked line in ~/.zprofile and ~/.zshrc; it has no flag to skip that, so this is the one
# installer that edits rc files. Kiri is in beta, so a failure here is a note, not the end of the run.
macos_setup_kiri() {
    section "Containers (Kiri)"
    local app="" dir kiri="$HOME/.kiri/bin/kiri"

    for dir in /Applications "$HOME/Applications"; do
        if [ -d "$dir/Kiri.app" ]; then app="$dir/Kiri.app"; fi
    done
    if [ -n "$app" ]; then
        skip "Kiri already installed"
    else
        info "Installing Kiri (libracoder/kiri tap)"
        if ! brew install --quiet --cask libracoder/kiri/kiri; then
            note "Kiri install failed; see https://docs.runkiri.com/install/"
            return 0
        fi
        app=/Applications/Kiri.app
    fi

    # What opening the app the first time does, done here so docker works right away: the kiri
    # context (made current, with --use, over Colima's or Docker Desktop's), the docker and kiri
    # commands, the kiri-build builder and the login item. --no-domains skips the password prompt
    # for *.kiri.local names; the window offers them later.
    if [ -x "$kiri" ]; then
        skip "Kiri already set up"
        # Set up by opening the app, which keeps another engine's context: Colima's is replaced.
        if [ "$("$HOME/.kiri/bin/docker" context show 2>/dev/null)" = colima ]; then
            "$HOME/.kiri/bin/docker" context use kiri >/dev/null 2>&1 ||
                note "Couldn't switch docker to Kiri; run 'docker context use kiri'"
        fi
    elif ! "$app/Contents/MacOS/kiri" setup --use --no-domains >/dev/null; then
        note "Kiri's setup failed; open Kiri from Applications to finish it"
        return 0
    fi

    # The first start boots the VM.
    for _ in $(seq 1 60); do
        "$kiri" ps >/dev/null 2>&1 && break
        sleep 2
    done
    if "$kiri" ps >/dev/null 2>&1; then
        ok "Kiri is ready (docker context: kiri)"
    else
        note "Kiri's engine isn't answering yet; open Kiri from Applications, or see ~/.kiri/daemon.log"
    fi

    # Machines set up before Kiri ran Docker in Colima, as a login service. Left running, it would
    # boot a second VM at every login and take the docker context back (its autoActivate), so the
    # service is stopped; its VM, images and volumes stay until the user removes them.
    if has colima; then
        if brew services info colima --json 2>/dev/null | jq -e '.[0].running' >/dev/null 2>&1; then
            info "Stopping Colima's login service (its VM and data stay)"
            brew services stop colima >/dev/null 2>&1 || note "Couldn't stop Colima's login service: brew services stop colima"
        fi
        note "Colima is no longer used: docker now runs on Kiri, and Colima no longer starts at login. Once Kiri works for you, remove it and Homebrew's docker tools (Kiri brings its own): colima delete; brew uninstall colima docker docker-compose docker-buildx"
    fi
    if [ -d /Applications/Docker.app ]; then
        note "Docker Desktop is still installed. Kiri can copy its images and volumes over (kiri import desktop-linux --list); then remove it with: brew uninstall --cask docker-desktop (or drag Docker.app to the Trash)"
    fi
}
