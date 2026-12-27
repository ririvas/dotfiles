#!/usr/bin/env bash

set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
DRY_RUN=false
SKIP_SYSTEM=false
SKIP_DOTFILES=false
SKIP_USER_TOOLS=false

usage() {
    cat <<'EOF'
Usage: ./install.sh [options]

Install this repository's dotfiles and development tools. Run as your normal
user; only the system stage uses sudo.

Options:
  --dry-run          Show the stages without running them
  --skip-system      Skip apt packages and sudo curl installers (no sudo)
  --skip-dotfiles    Skip dotfile links and managed shell PATH setup
  --skip-user-tools  Skip curl, ble.sh, npm, Cargo, Go, uv, .NET, Neovim, and
                     PowerShell setup
  -h, --help         Show this help

The system package stage supports Debian stable (including Crostini) and Ubuntu
LTS. Existing dotfiles that conflict with repository links are moved into
~/.dotfiles_backup_*/.
EOF
}

die() {
    printf 'install.sh: %s\n' "$*" >&2
    exit 1
}

while (($# > 0)); do
    case "$1" in
        --dry-run)
            DRY_RUN=true
            ;;
        --skip-system)
            SKIP_SYSTEM=true
            ;;
        --skip-dotfiles)
            SKIP_DOTFILES=true
            ;;
        --skip-user-tools)
            SKIP_USER_TOOLS=true
            ;;
        -h | --help)
            usage
            exit 0
            ;;
        *)
            usage >&2
            die "unknown option: $1"
            ;;
    esac
    shift
done

if ((EUID == 0)); then
    die "do not run the installer as root; run it as your user so user files keep the correct ownership"
fi

if [[ "$DRY_RUN" == false && "$SKIP_SYSTEM" == false ]] && ! command -v sudo >/dev/null 2>&1; then
    die "sudo is required for the system package stage; use --skip-system to omit it"
fi

run_system_packages() {
    local script_path="$SCRIPT_DIR/scripts/system/apt.sh"
    [[ -x "$script_path" ]] || die "missing or non-executable script: $script_path"
    printf '\n==> Installing system packages (uses sudo)\n'
    if [[ "$DRY_RUN" == true ]]; then
        printf 'DRY RUN: sudo %q\n' "$script_path"
        return
    fi

    sudo "$script_path"
}

run_sudo_curl_installers() {
    local script_path="$SCRIPT_DIR/scripts/tools/sudocurl.sh"
    [[ -x "$script_path" ]] || die "missing or non-executable script: $script_path"
    printf '\n==> Running tools/sudocurl.sh (uses sudo)\n'
    if [[ "$DRY_RUN" == true ]]; then
        printf 'DRY RUN: sudo %q\n' "$script_path"
        return
    fi

    sudo "$script_path"
}

run_user_script() {
    local script_name=$1
    local script_path="$SCRIPT_DIR/scripts/$script_name"

    [[ -x "$script_path" ]] || die "missing or non-executable script: $script_path"
    printf '\n==> Running %s as %s\n' "$script_name" "$(id -un)"
    if [[ "$DRY_RUN" == true ]]; then
        printf 'DRY RUN: %q\n' "$script_path"
        return
    fi

    (
        if [[ -s "$HOME/.nvm/nvm.sh" ]]; then
            # shellcheck disable=SC1091
            . "$HOME/.nvm/nvm.sh"
        fi
        if [[ -s "$HOME/.cargo/env" ]]; then
            # shellcheck disable=SC1091
            . "$HOME/.cargo/env"
        fi

        export PATH="$HOME/.local/bin:$HOME/.dotnet:$HOME/.dotnet/tools:$PATH"
        "$script_path"
    )
}

run_curl_installers() {
    local script_path="$SCRIPT_DIR/scripts/tools/curl.sh"

    [[ -x "$script_path" ]] || die "missing or non-executable script: $script_path"
    printf '\n==> Running curl.sh as %s\n' "$(id -un)"
    if [[ "$DRY_RUN" == true ]]; then
        printf 'DRY RUN: %q (from a temporary working directory)\n' "$script_path"
        return
    fi

    # Keep curl.sh's downloaded dotnet installer outside the repository.
    (
        local work_dir
        work_dir="$(mktemp -d "${TMPDIR:-/tmp}/dotfiles-install.XXXXXX")"
        trap 'rm -rf -- "$work_dir"' EXIT
        cd -- "$work_dir"
        "$script_path"
    )
}

if [[ "$SKIP_SYSTEM" == false ]]; then
    run_system_packages
    run_sudo_curl_installers
fi

if [[ "$SKIP_DOTFILES" == false ]]; then
    run_user_script dotfiles/install-dot-files.sh
fi

if [[ "$SKIP_USER_TOOLS" == false ]]; then
    run_curl_installers
    run_user_script tools/blesh.sh
    run_user_script tools/neovim.sh
    run_user_script tools/powershell.sh
    run_user_script tools/npm.sh
    run_user_script tools/cargo.sh
    run_user_script tools/go.sh
    run_user_script tools/uv.sh
    run_user_script tools/dotnettools.sh
fi

printf '\nSetup complete. Open a new shell to load updated profile settings.\n'
