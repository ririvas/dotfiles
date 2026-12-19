# install uv (if missing)
command -v uv >/dev/null || curl -LsSf https://astral.sh/uv/install.sh | sh

uv python install 3.9 --system-certs
uv tool install harlequin

uv tool install sqlit-tui --with mssql-python

case "$(uname -m)" in
    aarch64 | arm64)
        printf 'Skipping mssql-cli: no compatible Linux wheel is available for ARM64.\n' >&2
        ;;
    *)
        uv tool install mssql-cli --python 3.9
        ;;
esac

uv tool upgrade --all
