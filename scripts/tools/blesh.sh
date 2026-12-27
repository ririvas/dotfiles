#!/usr/bin/env bash

set -Eeuo pipefail

BLESH_VERSION=v0.4.0-devel3
BLESH_CONTRIB_COMMIT=d2109203480a7dfe1dead5f5f8f9f15a9146c90d
DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
INSTALL_DIR="$DATA_HOME/dotfiles/blesh/$BLESH_VERSION"
PARENT_DIR="$(dirname -- "$INSTALL_DIR")"
TMP_DIR=
STAGE_DIR=

die() {
    printf 'blesh.sh: %s\n' "$*" >&2
    exit 1
}

if ((EUID == 0)); then
    die "run this script as your normal user, not as root"
fi

cleanup() {
    if [[ -n "$TMP_DIR" && -d "$TMP_DIR" ]]; then
        rm -rf -- "$TMP_DIR"
    fi
    if [[ -n "$STAGE_DIR" && -d "$STAGE_DIR" ]]; then
        rm -rf -- "$STAGE_DIR"
    fi
}
trap cleanup EXIT

if [[ -r "$INSTALL_DIR/ble.sh" && -r "$INSTALL_DIR/.dotfiles-install" ]]; then
    printf 'ble.sh %s is already installed at %s\n' "$BLESH_VERSION" "$INSTALL_DIR"
    exit 0
fi

if [[ -e "$INSTALL_DIR" || -L "$INSTALL_DIR" ]]; then
    die "refusing to overwrite existing path: $INSTALL_DIR"
fi

for command_name in tar xz; do
    command -v "$command_name" >/dev/null 2>&1 || die "required command not found: $command_name"
done

if command -v curl >/dev/null 2>&1; then
    download() {
        curl --fail --location --retry 3 --output "$2" "$1"
    }
elif command -v wget >/dev/null 2>&1; then
    download() {
        wget --quiet --output-document="$2" "$1"
    }
else
    die "curl or wget is required to download ble.sh"
fi

TMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/dotfiles-blesh.XXXXXX")"
BLESH_ARCHIVE="$TMP_DIR/ble.sh.tar.xz"
CONTRIB_ARCHIVE="$TMP_DIR/blesh-contrib.tar.gz"
BLESH_URL="https://github.com/akinomyoga/ble.sh/releases/download/$BLESH_VERSION/ble-0.4.0-devel3-2.tar.xz"
CONTRIB_URL="https://github.com/akinomyoga/blesh-contrib/archive/$BLESH_CONTRIB_COMMIT.tar.gz"

printf 'Downloading ble.sh %s\n' "$BLESH_VERSION"
download "$BLESH_URL" "$BLESH_ARCHIVE"
printf 'Downloading ble.sh fzf integration at %s\n' "$BLESH_CONTRIB_COMMIT"
download "$CONTRIB_URL" "$CONTRIB_ARCHIVE"

mkdir -p -- "$PARENT_DIR"
STAGE_DIR="$(mktemp -d "$PARENT_DIR/.${BLESH_VERSION}.XXXXXX")"
mkdir -p -- "$STAGE_DIR/local/contrib"

tar -xJf "$BLESH_ARCHIVE" --strip-components=1 -C "$STAGE_DIR"
tar -xzf "$CONTRIB_ARCHIVE" --strip-components=1 -C "$STAGE_DIR/local/contrib"

[[ -r "$STAGE_DIR/ble.sh" ]] || die "ble.sh archive did not contain ble.sh"
[[ -r "$STAGE_DIR/local/contrib/integration/fzf-completion.bash" ]] || die "fzf completion integration is missing"
[[ -r "$STAGE_DIR/local/contrib/integration/fzf-key-bindings.bash" ]] || die "fzf key-bindings integration is missing"

printf 'ble.sh=%s\nblesh-contrib=%s\n' "$BLESH_VERSION" "$BLESH_CONTRIB_COMMIT" >"$STAGE_DIR/.dotfiles-install"
mv -- "$STAGE_DIR" "$INSTALL_DIR"
STAGE_DIR=

printf 'Installed ble.sh %s to %s\n' "$BLESH_VERSION" "$INSTALL_DIR"
