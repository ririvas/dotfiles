#!/usr/bin/env bash

set -Eeuo pipefail

if (( EUID != 0 )); then
    echo "Run this script as root (for example: sudo ./apt.sh)." >&2
    exit 1
fi

if [[ ! -r /etc/os-release ]]; then
    echo "Cannot identify this operating system: /etc/os-release is missing." >&2
    exit 1
fi

# shellcheck disable=SC1091
. /etc/os-release

case "${ID:-}:${VERSION_ID:-}" in
    ubuntu:*)
        distro=ubuntu
        ;;
    debian:12*)
        distro=debian
        ;;
    *)
        echo "Unsupported operating system: ${PRETTY_NAME:-${ID:-unknown}}. Supported targets are Debian 12 and Ubuntu." >&2
        exit 1
        ;;
esac

apt-get update

if [[ "$distro" == ubuntu ]]; then
    apt-get install -y software-properties-common
    add-apt-repository -y ppa:longsleep/golang-backports
else
    backports_file=/etc/apt/sources.list.d/dotfiles-bookworm-backports.list
    backports_source='deb https://deb.debian.org/debian bookworm-backports main'

    if [[ -e "$backports_file" ]]; then
        if ! grep -Fxq "$backports_source" "$backports_file"; then
            echo "$backports_file exists but does not contain the expected Bookworm backports entry; refusing to overwrite it." >&2
            exit 1
        fi
    else
        printf '%s\n' "$backports_source" >"$backports_file"
    fi
fi

apt-get update

packages=(
    gnome-keyring
    python3-minimal
    python-is-python3
    lazygit
    fd-find
    fzf
    libclang-dev
    clang
    texlive
    dvipng
    btop
    build-essential
    gh
)
apt-get install -y "${packages[@]}"

if [[ "$distro" == debian ]]; then
    apt-get install -y -t bookworm-backports golang-go
else
    apt-get install -y golang-go
fi
