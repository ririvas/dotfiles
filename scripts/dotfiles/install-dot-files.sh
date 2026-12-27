#!/usr/bin/env bash

set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
REPO_DIR="$(cd -- "$SCRIPT_DIR/../.." && pwd -P)"
DOTFILES_HOME="$REPO_DIR/dotfiles/home"
BASH_PROFILE="$HOME/.bash_profile"
BASHRC="$HOME/.bashrc"
BACKUP_DIR=

files_to_link=(
    ".default_bash_profile"
    ".screenrc"
    ".git-completion.bash"
    ".git-prompt.sh"
    ".prompt-colors.sh"
    ".config/nvim/init.lua"
    ".config/nvim/lazy-lock.json"
    ".config/nvim/lazyvim.json"
    ".config/nvim/lua"
    ".config/starship.toml"
    ".config/opencode/cli.json"
    ".config/environment.d/80-agent-history.conf"
    ".claude/settings.json"
    ".codex/config.toml"
    ".gemini/settings.json"
    ".gemini/antigravity-cli/settings.json"
    ".config/tmux/tmux.conf"
    ".config/blesh/init.sh"
    ".config/dotfiles/interactive.bash"
)

backup_target() {
    local relative_path=$1
    local target_path=$2
    local backup_path

    if [[ -z "$BACKUP_DIR" ]]; then
        BACKUP_DIR="$(mktemp -d "$HOME/.dotfiles_backup_$(date +%Y%m%d_%H%M%S)_XXXXXX")"
        printf 'Created backup directory: %s\n' "$BACKUP_DIR"
    fi

    backup_path="$BACKUP_DIR/$relative_path"
    mkdir -p -- "$(dirname -- "$backup_path")"
    mv -- "$target_path" "$backup_path"
    printf 'Backed up %s to %s\n' "$target_path" "$backup_path"
}

for file in "${files_to_link[@]}"; do
    source_path="$DOTFILES_HOME/$file"
    target_path="$HOME/$file"

    if [[ ! -e "$source_path" && ! -L "$source_path" ]]; then
        printf 'Warning: source not found, skipping: %s\n' "$source_path" >&2
        continue
    fi

    mkdir -p -- "$(dirname -- "$target_path")"

    if [[ -L "$target_path" ]] && [[ "$(readlink -- "$target_path")" == "$source_path" ]]; then
        printf 'Already linked: %s\n' "$target_path"
        continue
    fi

    if [[ -e "$target_path" || -L "$target_path" ]]; then
        backup_target "$file" "$target_path"
    fi

    ln -s -- "$source_path" "$target_path"
    printf 'Linked %s -> %s\n' "$target_path" "$source_path"
done

if [[ ! -e "$BASH_PROFILE" ]]; then
    touch -- "$BASH_PROFILE"
    printf 'Created %s\n' "$BASH_PROFILE"
fi

profile_marker='# Managed by dotfiles install-dot-files.sh'
if ! grep -Fq -- "$profile_marker" "$BASH_PROFILE"; then
    {
        printf '\n%s\n' "$profile_marker"
        printf 'if [ -f "$HOME/.default_bash_profile" ]; then\n'
        printf '    source "$HOME/.default_bash_profile"\n'
        printf 'fi\n'
    } >>"$BASH_PROFILE"
    printf 'Added default profile loader to %s\n' "$BASH_PROFILE"
else
    printf '%s already contains the default profile loader\n' "$BASH_PROFILE"
fi

if [[ ! -e "$BASHRC" ]]; then
    touch -- "$BASHRC"
    printf 'Created %s\n' "$BASHRC"
fi

bashrc_marker='# Managed by dotfiles install-dot-files.sh: interactive Bash helpers'
if ! grep -Fq -- "$bashrc_marker" "$BASHRC"; then
    {
        printf '\n%s\n' "$bashrc_marker"
        printf 'if [[ $- == *i* && -r "$HOME/.config/dotfiles/interactive.bash" ]]; then\n'
        printf '    source "$HOME/.config/dotfiles/interactive.bash"\n'
        printf 'fi\n'
    } >>"$BASHRC"
    printf 'Added interactive Bash helpers to %s\n' "$BASHRC"
else
    printf '%s already contains the interactive Bash helper loader\n' "$BASHRC"
fi
