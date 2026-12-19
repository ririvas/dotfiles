# Dotfiles

Personal shell, Neovim, and development-tool setup for Linux.

## Install

Run the installer as your normal user from a clone of this repository:

```bash
./install.sh
```

The installer runs the setup scripts in order. It uses `sudo` only for `apt.sh`;
dotfile linking and all language/tool installers run as your user. The apt stage
supports Debian 12 and Ubuntu. Review the scripts before running the full setup:
the tool setup scripts use their upstream installers and package managers.

Existing files that conflict with dotfile links are moved, with their relative
paths preserved, to a directory such as `~/.dotfiles_backup_YYYYMMDD_HHMMSS_*`.
Rerunning the installer leaves already-correct links and the Bash profile loader
alone.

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

- `install-dot-files.sh` — link configuration into `$HOME`, backing up conflicts.
- `apt.sh` — install system packages on Debian 12 or Ubuntu.
- `curl.sh`, `npm.sh`, `cargo.sh`, `go.sh`, `uv.sh`, `dotnettools.sh` — install user tools.
