# Dotfiles

Personal shell, Neovim, and development-tool setup for Linux.

## Install

Run the installer as your normal user from a clone of this repository:

```bash
./install.sh
```

The installer runs the setup scripts in order. It uses `sudo` only for `apt.sh`;
dotfile linking and all language/tool installers run as your user. The apt stage
supports Debian stable (including Crostini) and Ubuntu LTS. Review the scripts
before running the full setup:
the tool setup scripts use their upstream installers and package managers.

Existing files that conflict with dotfile links are moved, with their relative
paths preserved, to a directory such as `~/.dotfiles_backup_YYYYMMDD_HHMMSS_*`.
Rerunning the installer leaves already-correct links and the Bash profile loader
and interactive helper block alone.

## Options

```text
./install.sh --dry-run          # Show stages without running them
./install.sh --skip-system      # Skip apt packages (no sudo required)
./install.sh --skip-dotfiles    # Skip home-directory links
./install.sh --skip-user-tools  # Skip curl, npm, Cargo, Go, uv, and .NET setup
./install.sh --help
```

Run `--skip-system --skip-user-tools` to install only the dotfiles. Do not run
`install.sh` with `sudo`; it intentionally rejects root execution to prevent
user files and tools from being installed with root ownership.

## Individual setup scripts

The focused scripts can also be run separately as your user, except `apt.sh`,
which must be run with `sudo`:

- `install-dot-files.sh` — link configuration into `$HOME`, back up conflicts,
  and add idempotent Bash startup hooks.
- `apt.sh` — install system packages on Debian stable or Ubuntu LTS, including
  `bat`, `fzf`, and `jq`.
- `curl.sh`, `npm.sh`, `cargo.sh`, `go.sh`, `uv.sh`, `dotnettools.sh` — install
  user tools. Cargo installs `git-delta`; Go tools install to `~/.local/bin`,
  including Mike Farah's `yq`; .NET setup installs `netcoredbg` for Neovim's
  .NET debugger, plus `dotnet-counters`, `dotnet-dump`, and `dotnet-trace` for
  runtime diagnostics, and `dotnet-outdated-tool` (the `dotnet outdated`
  command) for checking outdated NuGet packages.

Interactive Bash enables fzf keybindings and completion (Ctrl-R history search
and Ctrl-T file selection). Debian's `batcat` command is exposed as `bat`.
