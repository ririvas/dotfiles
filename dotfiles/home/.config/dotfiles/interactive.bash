# Interactive Bash helpers managed by this dotfiles repository.

if [[ $- != *i* ]]; then
    return 0
fi

# Keep OpenCode local history and tool data from automatic pruning.
export OPENCODE_DISABLE_PRUNE=true

# Prefer user-installed commands in both login and non-login shells.
path_prepend_unique() {
    local requested_path=$1
    local entry
    local -a path_entries=()
    local new_path=$requested_path

    IFS=: read -r -a path_entries <<<"${PATH:-}"
    for entry in "${path_entries[@]}"; do
        [[ "$entry" == "$requested_path" ]] && continue
        new_path+=":$entry"
    done

    PATH=$new_path
}

path_prepend_unique "$HOME/.cargo/bin"
path_prepend_unique "$HOME/.local/bin"
unset -f path_prepend_unique
export PATH

# Load programmable completions before fzf's completion integration.
if [[ ! ${BASH_COMPLETION_VERSINFO+x} ]]; then
    for bash_completion in /usr/share/bash-completion/bash_completion /etc/profile.d/bash_completion.sh; do
        if [[ -r "$bash_completion" ]]; then
            # shellcheck disable=SC1090
            source "$bash_completion"
            break
        fi
    done
fi
unset bash_completion

# ble.sh replaces Readline for interactive editing. The prebuilt release and
# its fzf integration are installed by scripts/tools/blesh.sh.
blesh_version=v0.4.0-devel3
blesh_dir="${XDG_DATA_HOME:-$HOME/.local/share}/dotfiles/blesh/$blesh_version"
if [[ -r "$blesh_dir/ble.sh" ]]; then
    source -- "$blesh_dir/ble.sh" --attach=none
fi

# Debian and Ubuntu package bat as batcat to avoid a command-name conflict.
if ! command -v bat >/dev/null 2>&1 && command -v batcat >/dev/null 2>&1; then
    alias bat=batcat
fi

if command -v fzf >/dev/null 2>&1; then
    if [[ ! ${BLE_VERSION-} ]]; then
        if [[ -r /usr/share/doc/fzf/examples/key-bindings.bash ]]; then
            # shellcheck disable=SC1091
            source /usr/share/doc/fzf/examples/key-bindings.bash
        fi
        if [[ -r /usr/share/doc/fzf/examples/completion.bash ]]; then
            # shellcheck disable=SC1091
            source /usr/share/doc/fzf/examples/completion.bash
        fi
    fi
fi

if [[ ${BLE_VERSION-} ]] && ! shopt -q login_shell; then
    ble-attach
fi

unset blesh_dir blesh_version
