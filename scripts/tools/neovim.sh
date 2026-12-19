#!/usr/bin/env bash

set -Eeuo pipefail

die() {
    printf 'neovim.sh: %s\n' "$*" >&2
    exit 1
}

for command_name in curl tar uname; do
    command -v "$command_name" >/dev/null 2>&1 || die "required command is missing: $command_name"
done

[[ "$(uname -s)" == Linux ]] || die "the official Neovim archive installer supports Linux only"

machine_arch="$(uname -m)"
case "$machine_arch" in
    x86_64)
        arch=x86_64
        ;;
    aarch64 | arm64)
        arch=arm64
        ;;
    *)
        die "unsupported Linux architecture: $machine_arch"
        ;;
esac

local_dir="$HOME/.local"
bin_dir="$local_dir/bin"
opt_dir="$local_dir/opt"
install_dir="$opt_dir/nvim"
releases_dir="$install_dir/releases"
current_link="$install_dir/current"
command_link="$bin_dir/nvim"
command_target="../opt/nvim/current/bin/nvim"
install_marker="$install_dir/.dotfiles-neovim-managed"
marker_value='official-stable-archive-v1'
version_marker='.dotfiles-version'
root_stage=
release_stage=
current_stage=
command_stage=

cleanup() {
    if [[ -n "$root_stage" && -d "$root_stage" ]]; then
        rm -rf -- "$root_stage"
    fi
    if [[ -n "$release_stage" && -d "$release_stage" ]]; then
        rm -rf -- "$release_stage"
    fi
    if [[ -n "$current_stage" ]] && [[ -e "$current_stage" || -L "$current_stage" ]]; then
        rm -f -- "$current_stage"
    fi
    if [[ -n "$command_stage" ]] && [[ -e "$command_stage" || -L "$command_stage" ]]; then
        rm -f -- "$command_stage"
    fi
}
trap cleanup EXIT

if [[ -e "$bin_dir" && ! -d "$bin_dir" ]]; then
    die "expected a directory at $bin_dir"
fi
if [[ -L "$bin_dir" ]]; then
    die "refusing to install through a symlinked directory: $bin_dir"
fi

if [[ -e "$command_link" || -L "$command_link" ]]; then
    if [[ ! -L "$command_link" ]] || [[ "$(readlink -- "$command_link")" != "$command_target" ]]; then
        die "refusing to replace existing unmanaged command: $command_link"
    fi
fi

if [[ -L "$install_dir" || (-e "$install_dir" && ! -d "$install_dir") ]]; then
    die "refusing to use existing non-directory or symlink: $install_dir"
fi

if [[ -e "$install_dir" ]]; then
    if [[ -L "$install_marker" || ! -f "$install_marker" ]] || [[ "$(<"$install_marker")" != "$marker_value" ]]; then
        die "refusing to use unmanaged Neovim directory: $install_dir"
    fi
    if [[ -L "$releases_dir" || ! -d "$releases_dir" ]]; then
        die "managed Neovim directory has no valid releases directory: $releases_dir"
    fi
else
    mkdir -p -- "$opt_dir"
    root_stage="$(mktemp -d "$opt_dir/.nvim-install.XXXXXX")"
    mkdir -- "$root_stage/releases"
    printf '%s\n' "$marker_value" >"$root_stage/.dotfiles-neovim-managed"
    if ! mv -T -- "$root_stage" "$install_dir"; then
        die "could not create managed install directory: $install_dir"
    fi
    root_stage=
fi

if [[ -e "$current_link" || -L "$current_link" ]]; then
    if [[ ! -L "$current_link" ]]; then
        die "refusing to replace unmanaged current path: $current_link"
    fi

    current_target="$(readlink -- "$current_link")"
    current_release="$install_dir/$current_target"
    if [[ ! "$current_target" =~ ^releases/[A-Za-z0-9._+-]+$ ]] || [[ -L "$current_release" || ! -d "$current_release" ]]; then
        die "managed current link points outside the Neovim releases directory: $current_link"
    fi
    if [[ ! -f "$current_release/$version_marker" ]]; then
        die "managed current link points to an incomplete release: $current_link"
    fi
fi

mkdir -p -- "$bin_dir"
release_stage="$(mktemp -d "$releases_dir/.staging.XXXXXX")"
archive="$release_stage/neovim.tar.gz"
extracted_dir="$release_stage/extracted"
mkdir -- "$extracted_dir"

archive_url="https://github.com/neovim/neovim/releases/latest/download/nvim-linux-$arch.tar.gz"
curl --fail --location --retry 3 --silent --show-error --output "$archive" "$archive_url"
tar -xzf "$archive" --directory "$extracted_dir" --strip-components=1

nvim_binary="$extracted_dir/bin/nvim"
if [[ ! -x "$nvim_binary" || ! -d "$extracted_dir/share/nvim/runtime" ]]; then
    die "downloaded archive is missing the Neovim binary or runtime files"
fi

version_output="$("$nvim_binary" --version)" || die "downloaded Neovim binary failed its version check"
version_line="${version_output%%$'\n'*}"
if [[ ! "$version_line" =~ ^NVIM\ v([0-9]+(\.[0-9]+){1,2}([+-][A-Za-z0-9.-]+)?)$ ]]; then
    die "could not determine a valid stable version from: $version_line"
fi
version="${BASH_REMATCH[1]}"
release_name="v$version-linux-$arch"
release_dir="$releases_dir/$release_name"

printf '%s\n' "$version" >"$extracted_dir/$version_marker"

if [[ -e "$release_dir" || -L "$release_dir" ]]; then
    if [[ -L "$release_dir" || ! -d "$release_dir" ]]; then
        die "refusing to replace existing release path: $release_dir"
    fi
    if [[ ! -f "$release_dir/$version_marker" ]] || [[ "$(<"$release_dir/$version_marker")" != "$version" ]] || [[ ! -x "$release_dir/bin/nvim" ]]; then
        die "existing release directory is incomplete or unmanaged: $release_dir"
    fi
    printf 'Neovim %s is already staged.\n' "$version"
else
    if ! mv -T -- "$extracted_dir" "$release_dir"; then
        die "could not publish Neovim release: $release_dir"
    fi
    printf 'Staged Neovim %s for %s.\n' "$version" "$arch"
fi

desired_current="releases/$release_name"
if [[ ! -L "$current_link" ]] || [[ "$(readlink -- "$current_link")" != "$desired_current" ]]; then
    current_stage="$(mktemp "$install_dir/.current.XXXXXX")"
    rm -- "$current_stage"
    ln -s -- "$desired_current" "$current_stage"
    mv -Tf -- "$current_stage" "$current_link"
    current_stage=
fi

if [[ ! -L "$command_link" ]]; then
    command_stage="$(mktemp "$bin_dir/.nvim.XXXXXX")"
    rm -- "$command_stage"
    ln -s -- "$command_target" "$command_stage"
    mv -T -- "$command_stage" "$command_link"
    command_stage=
fi

printf 'Neovim %s is active at %s\n' "$version" "$command_link"
