# NVIM Configuration

Built with LazyVim.

## Language servers

Mason installs the language servers configured by LazyVim and its enabled
extras, including Bash, PowerShell, Go, JSON, HTML, Lua, Markdown, and Python
servers. It can download missing servers, ShellCheck, and formatting tools when
Neovim starts. The Bash language server uses ShellCheck for diagnostics and the
existing `shfmt` configuration for formatting.

PowerShell Editor Services requires `pwsh`. The dotfiles installer installs it
as a user tool if it is missing; if you install it while Neovim is running,
restart Neovim to enable the language server.

Ensure `~/.dotnet/tools` is on `PATH`. Razor and CSHTML support is provided by
Roslyn co-hosting and does not require a separate RZLS installation.

## Debugging

The .NET debugger reads `.vscode/launch.json` using nvim-dap. VS Code
`preLaunchTask` tasks are not run automatically; run them manually before
starting the debugger. JSON comments are supported, but trailing commas are not.
The manual DLL configuration can optionally build a project before launching.

Python debugging uses a dedicated `debugpy` environment at
`stdpath("data")/debugpy/bin/python` (normally
`~/.local/share/nvim/debugpy/bin/python`). To create it with `uv`, run:

```bash
uv venv "${XDG_DATA_HOME:-$HOME/.local/share}/nvim/debugpy"
uv pip install --python "${XDG_DATA_HOME:-$HOME/.local/share}/nvim/debugpy/bin/python" debugpy
```

Alternatively, set `NVIM_DEBUGPY_PYTHON` to an interpreter with `debugpy`
installed. This environment is separate from the Python interpreter used to
run your project.

## Validation

From the repository root, run the offline configuration tests with:

```bash
nvim -u NONE -i NONE --headless -l tests/neovim.lua
```
