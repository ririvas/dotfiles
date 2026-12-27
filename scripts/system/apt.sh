#!/usr/bin/env bash

set -Eeuo pipefail

if ((EUID != 0)); then
    echo "Run this script as root (for example: sudo ./apt.sh)." >&2
    exit 1
fi

if [[ ! -r /etc/os-release ]]; then
    echo "Cannot identify this operating system: /etc/os-release is missing." >&2
    exit 1
fi

# shellcheck disable=SC1091
. /etc/os-release

case "${ID:-}" in
    debian)
        distro=debian
        codename=${VERSION_CODENAME:-}
        if [[ ! "$codename" =~ ^[a-z0-9-]+$ ]]; then
            echo "Cannot determine a valid Debian release codename from /etc/os-release." >&2
            exit 1
        fi
        ;;
    ubuntu)
        distro=ubuntu
        if [[ ! "${VERSION_ID:-}" =~ ^[0-9]{2}\.04$ ]]; then
            echo "Unsupported Ubuntu release: ${VERSION_ID:-unknown}. This setup targets Ubuntu LTS releases." >&2
            exit 1
        fi
        ;;
    *)
        echo "Unsupported operating system: ${PRETTY_NAME:-${ID:-unknown}}. Supported targets are Debian stable (including Crostini) and Ubuntu LTS." >&2
        exit 1
        ;;
esac

apt_sources_contain() {
    local pattern=$1
    local paths=()

    [[ -r /etc/apt/sources.list ]] && paths+=(/etc/apt/sources.list)
    [[ -d /etc/apt/sources.list.d ]] && paths+=(/etc/apt/sources.list.d)

    ((${#paths[@]} > 0)) || return 1
    grep -RqsE -- "$pattern" "${paths[@]}"
}

if [[ "$distro" == ubuntu ]]; then
    apt-get update
    apt-get install -y software-properties-common

    ppa_pattern='^[[:space:]]*(deb(-src)?[[:space:]].*|URIs:[[:space:]].*)https?://ppa\.launchpad(content)?\.net/longsleep/golang-backports/ubuntu/?([[:space:]]|$)'
    if apt_sources_contain "$ppa_pattern"; then
        echo "Ubuntu Go PPA is already configured; leaving it unchanged."
    else
        add-apt-repository -y ppa:longsleep/golang-backports
        apt-get update
    fi
else
    backports_suite="${codename}-backports"
    backports_pattern="^[[:space:]]*(deb(-src)?[[:space:]].*[[:space:]]|Suites:[[:space:]].*)${backports_suite}([[:space:]]|$)"
    backports_file="/etc/apt/sources.list.d/dotfiles-${backports_suite}.list"
    backports_source="deb https://deb.debian.org/debian ${backports_suite} main"

    if apt_sources_contain "$backports_pattern"; then
        echo "Debian ${backports_suite} is already configured; leaving it unchanged."
    elif [[ -e "$backports_file" || -L "$backports_file" ]]; then
        echo "$backports_file exists but does not configure ${backports_suite}; refusing to overwrite it." >&2
        exit 1
    else
        printf '%s\n' "$backports_source" >"$backports_file"
    fi

    apt-get update
fi

packages=(
    bat
    gnome-keyring
    python3-minimal
    python-is-python3
    fd-find
    fzf
    jq
    libclang-dev
    clang
    texlive
    dvipng
    btop
    build-essential
    bash-completion
    gh
    ripgrep
    screen
    tmux
    xclip
    nmap
    net-tools
    dnsutils
    wireshark
    lnav
    strace
    lsof
    sysstat
    libsecret-1-0
)
DEBIAN_FRONTEND=noninteractive apt-get install -y "${packages[@]}"

if [[ "$distro" == debian ]]; then
    apt-get install -y -t "$backports_suite" golang-go
else
    apt-get install -y golang-go
fi
