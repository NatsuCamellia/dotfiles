set shell := ["bash", "-euo", "pipefail", "-c"]

# Packages installed from upstream releases (Ubuntu only) live in
# ~/.local/stow/<pkg> and are stowed into ~/.local.
# ~/.local/bin is already on PATH via .config/zsh/.zshenv.
prefix := env("PREFIX", home_directory() / ".local")
stow_dir := prefix / "stow"

# "latest" or a specific release, e.g. NVIM_VERSION=v0.11.5 TMUX_VERSION=3.5a
nvim_version := env("NVIM_VERSION", "latest")
tmux_version := env("TMUX_VERSION", "latest")

just := just_executable() + " --justfile " + quote(justfile())
repo := quote(justfile_directory())

# List available recipes
default:
    @{{ just }} --list

# Install dependencies, pull the repo and its submodules, then stow everything
setup: deps update stow

# Install git, stow, tmux and neovim with the system's package manager
deps:
    #!/usr/bin/env bash
    set -euo pipefail
    if [[ "$(uname -s)" == Darwin ]]; then
        {{ just }} _deps-brew
        exit
    fi
    if [[ ! -r /etc/os-release ]]; then
        echo "error: cannot detect distro (no /etc/os-release)" >&2
        exit 1
    fi
    . /etc/os-release
    case " ${ID} ${ID_LIKE:-} " in
        *" fedora "*)             {{ just }} _deps-dnf ;;
        *" ubuntu "*|*" debian "*) {{ just }} _deps-apt ;;
        *)
            echo "error: unsupported distro: ${ID}" >&2
            exit 1
            ;;
    esac

# Pull the dotfiles and shallow-update all submodules
update:
    git -C {{ repo }} pull --no-recurse-submodules
    git -C {{ repo }} submodule sync --recursive
    git -C {{ repo }} submodule update --init --recursive --depth 1

# Stow the dotfiles into ~ and ~/.local/stow packages into ~/.local
stow: stow-dotfiles stow-local

# Stow the dotfiles into ~ (`stow .` in the repo)
stow-dotfiles: _mkdirs
    cd {{ repo }} && stow --restow --target="$HOME" .

# Stow every package in ~/.local/stow (e.g. tmux, nvim) into ~/.local
stow-local: _mkdirs
    #!/usr/bin/env bash
    set -euo pipefail
    shopt -s nullglob
    pkgs=("{{ stow_dir }}"/*/)
    if (( ${#pkgs[@]} == 0 )); then
        echo "No packages in {{ stow_dir }}, skipping"
        exit
    fi
    pkgs=("${pkgs[@]%/}")
    pkgs=("${pkgs[@]##*/}")
    echo "Stowing ${pkgs[*]} into {{ prefix }}"
    stow --dir="{{ stow_dir }}" --target="{{ prefix }}" --restow "${pkgs[@]}"

# Build tools/sandbox/Dockerfile as the `agent-sbx` image, e.g. `just sandbox-build --no-cache`
sandbox-build *args:
    #!/usr/bin/env bash
    set -euo pipefail
    if ! command -v docker >/dev/null; then
        echo "error: docker not found" >&2
        exit 1
    fi
    docker build --pull -t {{ quote(sandbox_image) }} {{ args }} {{ sandbox_dir }}

# Create real directories first so stow doesn't fold them into one symlink
[private]
_mkdirs:
    mkdir -p "$HOME/.config" "{{ stow_dir }}" \
        "{{ prefix }}/bin" "{{ prefix }}/lib" "{{ prefix }}/share" \
        "{{ prefix }}/share/man/man1" "{{ prefix }}/state"

# Unstow and remove a package from ~/.local/stow before reinstalling it
[private]
_remove-local pkg:
    #!/usr/bin/env bash
    set -euo pipefail
    if [[ -d "{{ stow_dir }}/{{ pkg }}" ]]; then
        stow --dir="{{ stow_dir }}" --target="{{ prefix }}" --delete "{{ pkg }}"
        rm -rf "{{ stow_dir }}/{{ pkg }}"
    fi

[private]
_deps-brew:
    #!/usr/bin/env bash
    set -euo pipefail
    if ! command -v brew >/dev/null; then
        echo "error: Homebrew not found, install it from https://brew.sh first" >&2
        exit 1
    fi
    brew install git stow tmux neovim

[private]
_deps-dnf:
    sudo dnf install -y git stow tmux neovim

[private]
_deps-apt:
    sudo apt-get update
    sudo apt-get install -y git stow curl ca-certificates tar
    {{ just }} install-nvim
    {{ just }} install-tmux

# Install neovim from the official release tarball into ~/.local/stow/nvim
install-nvim:
    #!/usr/bin/env bash
    set -euo pipefail
    case "$(uname -m)" in
        x86_64)        arch=x86_64 ;;
        aarch64|arm64) arch=arm64 ;;
        *) echo "error: unsupported architecture: $(uname -m)" >&2; exit 1 ;;
    esac
    asset="nvim-linux-${arch}"
    if [[ "{{ nvim_version }}" == latest ]]; then
        url="https://github.com/neovim/neovim/releases/latest/download/${asset}.tar.gz"
    else
        url="https://github.com/neovim/neovim/releases/download/{{ nvim_version }}/${asset}.tar.gz"
    fi

    tmp="$(mktemp -d)"
    trap 'rm -rf "$tmp"' EXIT
    echo "Downloading ${url}"
    curl -fL --progress-bar "$url" | tar -xz -C "$tmp"

    {{ just }} _remove-local nvim
    mkdir -p "{{ stow_dir }}"
    mv "$tmp/${asset}" "{{ stow_dir }}/nvim"
    {{ just }} stow-local
    "{{ prefix }}/bin/nvim" --version | head -n1

# Build tmux from the official release source into ~/.local/stow/tmux (Ubuntu/Debian)
install-tmux:
    #!/usr/bin/env bash
    set -euo pipefail
    version="{{ tmux_version }}"
    if [[ "$version" == latest ]]; then
        # github.com/<repo>/releases/latest redirects to .../releases/tag/<version>
        version="$(curl -fsSLI -o /dev/null -w '%{url_effective}' \
            https://github.com/tmux/tmux/releases/latest)"
        version="${version##*/}"
    fi
    if [[ -x "{{ stow_dir }}/tmux/bin/tmux" && "$("{{ stow_dir }}/tmux/bin/tmux" -V)" == "tmux ${version}" ]]; then
        echo "tmux ${version} is already installed"
        exit
    fi

    # tmux doesn't publish prebuilt binaries, only release source tarballs
    sudo apt-get install -y build-essential pkg-config bison libevent-dev libncurses-dev

    tmp="$(mktemp -d)"
    trap 'rm -rf "$tmp"' EXIT
    url="https://github.com/tmux/tmux/releases/download/${version}/tmux-${version}.tar.gz"
    echo "Downloading ${url}"
    curl -fL --progress-bar "$url" | tar -xz -C "$tmp"

    cd "$tmp/tmux-${version}"
    ./configure --prefix="{{ stow_dir }}/tmux"
    make -j"$(nproc)"
    {{ just }} _remove-local tmux
    make install
    {{ just }} stow-local
    "{{ prefix }}/bin/tmux" -V
