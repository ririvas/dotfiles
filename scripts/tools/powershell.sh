#!/usr/bin/env bash

set -Eeuo pipefail

die() {
    printf 'powershell.sh: %s\n' "$*" >&2
    exit 1
}

usage() {
    printf 'Usage: %s [--dry-run]\n' "${0##*/}"
}

dry_run=false
case "${1:-}" in
    '') ;;
    --dry-run) dry_run=true ;;
    -h | --help)
        usage
        exit 0
        ;;
    *)
        usage >&2
        die "unknown option: $1"
        ;;
esac
(($# <= 1)) || die 'expected at most one option'
((EUID != 0)) || die 'run this user-level installer as a normal user, not root'
[[ -n "${HOME:-}" && "$HOME" == /* ]] || die 'HOME must be an absolute path'

bin_dir="$HOME/.local/bin"
opt_dir="$HOME/.local/opt"
command_link="$bin_dir/pwsh"

if existing_pwsh="$(type -P pwsh)"; then
    printf 'PowerShell is already available at %s; leaving it unchanged.\n' "$existing_pwsh"
    exit 0
fi

if [[ -f "$command_link" && -x "$command_link" ]]; then
    printf 'PowerShell is already installed at %s; add %s to PATH if needed.\n' "$command_link" "$bin_dir"
    exit 0
fi

if [[ -e "$command_link" || -L "$command_link" ]]; then
    die "refusing to replace existing command path: $command_link"
fi

command -v uname >/dev/null 2>&1 || die 'required command is missing: uname'
[[ "$(uname -s)" == Linux ]] || die 'the PowerShell archive installer supports Linux only'

# Microsoft PowerShell 7.6 LTS release archive checksums.
version=7.6.10
case "$(uname -m)" in
    x86_64)
        arch=x64
        checksum=e261cabc91c78a9afe8d1e5f24731ab0d38204735ab2ec94b0af55102652e10d
        ;;
    aarch64 | arm64)
        arch=arm64
        checksum=439432cdecf4418413b9a8f547e3ab4d9b40e8e4258913ec3d15fc92c67a9235
        ;;
    *) die "unsupported Linux architecture: $(uname -m)" ;;
esac

release_name="pwsh-$version-linux-$arch"
release_dir="$opt_dir/$release_name"
command_target="../opt/$release_name/pwsh"
marker="$release_dir/.dotfiles-powershell-managed"
marker_value="$version-linux-$arch"
archive_url="https://github.com/PowerShell/PowerShell/releases/download/v$version/powershell-$version-linux-$arch.tar.gz"

for dir in "$bin_dir" "$opt_dir"; do
    if [[ -L "$dir" || (-e "$dir" && ! -d "$dir") ]]; then
        die "refusing to use a symlink or non-directory: $dir"
    fi
done

if [[ -e "$release_dir" || -L "$release_dir" ]]; then
    if [[ -L "$release_dir" || ! -d "$release_dir" || -L "$marker" || ! -f "$marker" ]] ||
        [[ "$(<"$marker")" != "$marker_value" || ! -f "$release_dir/pwsh" || ! -x "$release_dir/pwsh" ]]; then
        die "refusing to use an unmanaged or incomplete PowerShell release: $release_dir"
    fi
    release_exists=true
else
    release_exists=false
fi

if [[ "$dry_run" == true ]]; then
    if [[ "$release_exists" == false ]]; then
        printf 'DRY RUN: download PowerShell %s for %s from %s\n' "$version" "$arch" "$archive_url"
        printf 'DRY RUN: verify SHA-256 %s and stage under %s\n' "$checksum" "$release_dir"
    else
        printf 'DRY RUN: reuse managed release %s\n' "$release_dir"
    fi
    printf 'DRY RUN: link %s -> %s\n' "$command_link" "$command_target"
    exit 0
fi

if [[ "$release_exists" == false ]]; then
    for command_name in curl tar sha256sum; do
        command -v "$command_name" >/dev/null 2>&1 || die "required command is missing: $command_name"
    done
fi

verify_pwsh() {
    local binary=$1
    local version_output
    version_output="$("$binary" -NoLogo -NoProfile -NonInteractive -Command '$PSVersionTable.PSVersion.ToString()')" ||
        die "PowerShell executable failed its version check: $binary"
    [[ "$version_output" == "$version" ]] || die "unexpected PowerShell version: $version_output"
}

mkdir -p -- "$bin_dir" "$opt_dir"
stage_dir=
cleanup() {
    if [[ -n "$stage_dir" && -d "$stage_dir" ]]; then
        rm -rf -- "$stage_dir"
    fi
}
trap cleanup EXIT

if [[ "$release_exists" == false ]]; then
    stage_dir="$(mktemp -d "$opt_dir/.powershell-install.XXXXXX")"
    archive="$stage_dir/powershell.tar.gz"
    payload="$stage_dir/extracted"
    mkdir -- "$payload"

    curl --fail --location --retry 3 --silent --show-error --output "$archive" "$archive_url"
    if ! printf '%s  %s\n' "$checksum" "$archive" | sha256sum --check --status; then
        die "checksum verification failed for PowerShell $version ($arch)"
    fi
    tar -xzf "$archive" --directory "$payload"
    [[ -f "$payload/pwsh" && ! -L "$payload/pwsh" ]] || die 'downloaded archive is missing the PowerShell executable'
    chmod u+x -- "$payload/pwsh"

    verify_pwsh "$payload/pwsh"
    printf '%s\n' "$marker_value" >"$payload/.dotfiles-powershell-managed"

    if ! mv -T -n -- "$payload" "$release_dir" || [[ -e "$payload" ]]; then
        die "could not publish PowerShell release without replacing an existing path: $release_dir"
    fi
    printf 'Staged PowerShell %s for %s.\n' "$version" "$arch"
else
    verify_pwsh "$release_dir/pwsh"
fi

ln -s -- "$command_target" "$command_link" || die "could not create command link: $command_link"
printf 'PowerShell %s is available at %s\n' "$version" "$command_link"
