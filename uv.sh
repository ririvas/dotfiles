# install uv (if missing)
command -v uv >/dev/null || curl -LsSf https://astral.sh/uv/install.sh | sh

uv python install 3.9 --native-tls
uv tool install harlequin

uv tool install sqlit-tui --with mssql-python

uv tool install mssql-cli --python 3.9

uv tool upgrade --all
