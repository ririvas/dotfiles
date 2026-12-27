#!/usr/bin/env bash

set -Eeuo pipefail

install_or_update_global_tool() {
    local package_id=$1
    shift
    local action=install
    local installed_tools

    installed_tools="$(dotnet tool list --global)"
    if awk -v package_id="$package_id" '$1 == package_id { found = 1 } END { exit !found }' <<<"$installed_tools"; then
        action=update
    fi

    dotnet tool "$action" --global "$package_id" "$@"
}

install_or_update_global_tool roslyn-language-server \
    --prerelease \
    --source https://pkgs.dev.azure.com/azure-public/vside/_packaging/vs-impl/nuget/v3/index.json
install_or_update_global_tool csharpier
install_or_update_global_tool dotnet-counters
install_or_update_global_tool dotnet-dump
install_or_update_global_tool dotnet-trace
install_or_update_global_tool dotnet-stack
install_or_update_global_tool dotnet-outdated-tool
if awk -F. '$1 >= 11 { found = 1 } END { exit !found }' <<<"$(dotnet --list-sdks)"; then
    install_or_update_global_tool csharprepl
else
    install_or_update_global_tool csharprepl --version 0.9.2
fi
install_or_update_global_tool dotnet-ef
install_or_update_global_tool dotnet-gcdump
install_or_update_global_tool dotnet-heapview
install_or_update_global_tool dotnet-symbol
install_or_update_global_tool dotnet-trx
install_or_update_global_tool ilspycmd
install_or_update_global_tool linux-dev-certs
install_or_update_global_tool microsoft.openapi.kiota
install_or_update_global_tool microsoft.sqlpackage
install_or_update_global_tool microsoft.web.librarymanager.cli
install_or_update_global_tool roslynator.dotnet.cli
install_or_update_global_tool swashbuckle.aspnetcore.cli

NETCOREDBG_WORK_DIR=
NETCOREDBG_STAGE_DIR=

cleanup_netcoredbg() {
    if [[ -n "$NETCOREDBG_WORK_DIR" && -d "$NETCOREDBG_WORK_DIR" ]]; then
        rm -rf -- "$NETCOREDBG_WORK_DIR"
    fi
    if [[ -n "$NETCOREDBG_STAGE_DIR" && -d "$NETCOREDBG_STAGE_DIR" ]]; then
        rm -rf -- "$NETCOREDBG_STAGE_DIR"
    fi
}
trap cleanup_netcoredbg EXIT

install_netcoredbg() {
    local version=3.2.0-1092
    local arch
    local checksum
    local install_dir="$HOME/.local/share/netcoredbg"
    local archive
    local archive_url
    local extract_dir
    local candidate
    local source_dir
    local command_name

    if [[ -x "$install_dir/netcoredbg" ]]; then
        printf 'netcoredbg is already installed at %s; leaving it unchanged.\n' "$install_dir/netcoredbg"
        return
    fi

    if [[ -e "$install_dir" ]]; then
        printf 'Refusing to overwrite existing netcoredbg path: %s\n' "$install_dir" >&2
        return 1
    fi

    case "$(uname -m)" in
        x86_64)
            arch=amd64
            checksum=080eb3b2d2152465f599d3b33d1ee6e747794e11cc0a3773ec689f5e5f2c5afa
            ;;
        aarch64 | arm64)
            arch=arm64
            checksum=065ff49badec8a695dbea2de6ab6a330c774a191e426a217ab8cc05250627ccb
            ;;
        *)
            printf 'Unsupported architecture for netcoredbg: %s\n' "$(uname -m)" >&2
            return 1
            ;;
    esac

    for command_name in curl sha256sum tar find; do
        if ! command -v "$command_name" >/dev/null 2>&1; then
            printf 'Required command is missing for netcoredbg installation: %s\n' "$command_name" >&2
            return 1
        fi
    done

    mkdir -p -- "$(dirname -- "$install_dir")"
    NETCOREDBG_WORK_DIR="$(mktemp -d "${TMPDIR:-/tmp}/netcoredbg.XXXXXX")"
    NETCOREDBG_STAGE_DIR="$(mktemp -d "$HOME/.local/share/.netcoredbg.XXXXXX")"

    archive="$NETCOREDBG_WORK_DIR/netcoredbg-linux-$arch.tar.gz"
    archive_url="https://github.com/Samsung/netcoredbg/releases/download/$version/netcoredbg-linux-$arch.tar.gz"
    extract_dir="$NETCOREDBG_WORK_DIR/extracted"

    curl --fail --location --retry 3 --silent --show-error --output "$archive" "$archive_url"
    if ! printf '%s  %s\n' "$checksum" "$archive" | sha256sum --check --status; then
        printf 'Checksum verification failed for netcoredbg %s (%s).\n' "$version" "$arch" >&2
        return 1
    fi

    mkdir -p -- "$extract_dir"
    tar -xzf "$archive" -C "$extract_dir"
    candidate="$(find "$extract_dir" -type f -name netcoredbg -print -quit)"
    if [[ -z "$candidate" ]]; then
        printf 'netcoredbg executable was not found in the downloaded archive.\n' >&2
        return 1
    fi

    source_dir="$(dirname -- "$candidate")"
    cp -a -- "$source_dir/." "$NETCOREDBG_STAGE_DIR/"
    chmod u+x -- "$NETCOREDBG_STAGE_DIR/netcoredbg"
    printf '%s\n' "$version" >"$NETCOREDBG_STAGE_DIR/.dotfiles-version"

    if [[ -e "$install_dir" || -L "$install_dir" ]]; then
        printf 'Refusing to overwrite existing netcoredbg path: %s\n' "$install_dir" >&2
        return 1
    fi
    mv -T -- "$NETCOREDBG_STAGE_DIR" "$install_dir"
    NETCOREDBG_STAGE_DIR=

    printf 'Installed netcoredbg %s at %s\n' "$version" "$install_dir/netcoredbg"
}

install_netcoredbg
