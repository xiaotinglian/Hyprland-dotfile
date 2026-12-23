#!/usr/bin/env bash
set -Eeuo pipefail

if [[ ! -f /etc/fedora-release ]]; then
    printf 'This bootstrap supports Fedora only.\n' >&2
    exit 1
fi

REPO_URL="https://github.com/xiaotinglian/Hyprland-dotfile.git"
REPO_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/Hyprland-dotfile"

if [[ $EUID -eq 0 ]]; then
    DNF=(dnf)
elif command -v sudo >/dev/null 2>&1; then
    DNF=(sudo dnf)
else
    printf 'Run this as a user with sudo access, or install sudo first.\n' >&2
    exit 1
fi

if ! command -v git >/dev/null 2>&1; then
    "${DNF[@]}" install -y git
fi

if [[ -f "$REPO_DIR/install-fedora.sh" ]]; then
    printf 'Using existing dotfiles checkout at %s\n' "$REPO_DIR"
elif [[ -e "$REPO_DIR" || -L "$REPO_DIR" ]]; then
    printf 'Target path exists but is not a dotfiles checkout: %s\n' "$REPO_DIR" >&2
    exit 1
else
    install -d "$(dirname -- "$REPO_DIR")"
    git clone --branch main --depth 1 "$REPO_URL" "$REPO_DIR"
fi

exec bash "$REPO_DIR/install-fedora.sh" "$@"
