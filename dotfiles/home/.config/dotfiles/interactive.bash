# Interactive Bash helpers managed by this dotfiles repository.

if [[ $- != *i* ]]; then
    return 0
fi

# Keep user-installed commands available in both login and non-login shells.
for user_bin in "$HOME/.local/bin" "$HOME/.cargo/bin"; do
    case ":$PATH:" in
        *":$user_bin:"*) ;;
        *) PATH="$user_bin:$PATH" ;;
    esac
done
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
