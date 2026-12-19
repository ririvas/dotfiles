# Interactive Bash helpers managed by this dotfiles repository.

if [[ $- != *i* ]]; then
    return 0
fi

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

# Debian and Ubuntu package bat as batcat to avoid a command-name conflict.
if ! command -v bat >/dev/null 2>&1 && command -v batcat >/dev/null 2>&1; then
    alias bat=batcat
fi

if command -v fzf >/dev/null 2>&1; then
    if [[ -r /usr/share/doc/fzf/examples/key-bindings.bash ]]; then
        # shellcheck disable=SC1091
        source /usr/share/doc/fzf/examples/key-bindings.bash
    fi
    if [[ -r /usr/share/doc/fzf/examples/completion.bash ]]; then
        # shellcheck disable=SC1091
        source /usr/share/doc/fzf/examples/completion.bash
    fi
fi
