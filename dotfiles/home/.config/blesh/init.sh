# ble.sh settings managed by this dotfiles repository.

bleopt import_path="${XDG_DATA_HOME:-$HOME/.local/share}/dotfiles/blesh/v0.4.0-devel3/local"

if command -v fzf >/dev/null 2>&1; then
    fzf_examples=/usr/share/doc/fzf/examples
    if [[ -r "$fzf_examples/key-bindings.bash" ]]; then
        _ble_contrib_fzf_base=$fzf_examples
    fi
    unset fzf_examples

    # Debian and Ubuntu package the completion script separately from the
    # key bindings. Load it after bash-completion and before ble.sh's fzf hooks.
    for fzf_completion in /usr/share/bash-completion/completions/fzf /etc/bash_completion.d/fzf; do
        if [[ -r "$fzf_completion" ]]; then
            source -- "$fzf_completion"
            break
        fi
    done
    unset fzf_completion

    ble-import -d contrib/integration/fzf-completion
    ble-import -d contrib/integration/fzf-key-bindings
fi
