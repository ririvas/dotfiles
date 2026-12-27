# Dotfiles

Personal shell, Neovim, and development-tool setup for Linux.

## Install

Run the installer as your normal user from a clone of this repository:

```bash
./install.sh
```

The installer runs the setup scripts in order. It uses `sudo` only for
`scripts/system/apt.sh` and `scripts/tools/sudocurl.sh`; dotfile linking and all
user-level tool installers run as your user. The apt stage supports Debian
stable (including Crostini) and Ubuntu LTS. Review the scripts before running
the full setup: tool setup uses upstream installers and package managers.

Existing files that conflict with dotfile links are moved, with their relative
paths preserved, to a directory such as `~/.dotfiles_backup_YYYYMMDD_HHMMSS_*`.
Rerunning the installer leaves already-correct links and the Bash profile loader
and interactive helper block alone.

## Options

```text
./install.sh --dry-run          # Show stages without running them
./install.sh --skip-system      # Skip apt packages and sudo curl installers (no sudo required)
./install.sh --skip-dotfiles    # Skip dotfile links and shell PATH setup
./install.sh --skip-user-tools  # Skip user tools, including Neovim and PowerShell
./install.sh --help
```

Run `--skip-system --skip-user-tools` to install only the dotfiles. Do not run
`install.sh` with `sudo`; it intentionally rejects root execution to prevent
user files and tools from being installed with root ownership.

If you use `--skip-dotfiles`, Neovim and any PowerShell installed by this
repository are exposed under `~/.local/bin`, but your shell must already
include it in `PATH`.

## Agent history retention

The dotfiles installer links user-level settings that retain local coding-agent
history for at least six months: Claude Code transcript cleanup is set to 365
days, Codex history persistence is enabled without a size cap, Gemini CLI
sessions are retained for 365 days without a count cap, and Antigravity CLI
prompt history is unlimited. Antigravity App conversation history is unlimited
by default; keep conversation history enabled in Antigravity IDE settings.

OpenCode session data is local. `OPENCODE_DISABLE_PRUNE=true` is set for
interactive shells and systemd user services to disable pruning of old data. An
already-running shared OpenCode service does not inherit later environment
changes; after active sessions finish, apply the service environment with
`opencode service set env OPENCODE_DISABLE_PRUNE true`, then start the service
again. This intentionally restarts the shared service.

These are user-level defaults; project or managed settings may override them.
Review workspace-level settings on each machine. The settings retain data on the
machine; they are not backups or cross-machine sync. Agent transcripts can
contain prompts, file contents, and tool output, so protect both the live data
and any backups. The installer moves conflicting agent settings into a
`~/.dotfiles_backup_*/` directory before linking these minimal settings. Merge
any custom settings you need from those backups. This repository's installer
supports Linux; deploy equivalent settings manually on other operating systems.

## Individual setup scripts

The focused scripts can also be run separately as your user, except
`scripts/system/apt.sh` and `scripts/tools/sudocurl.sh`, which must be run with
`sudo`:

- `scripts/dotfiles/install-dot-files.sh` — link configuration into `$HOME`,
  back up conflicts, and add idempotent Bash startup hooks.
- `scripts/system/apt.sh` — install system packages on Debian stable or Ubuntu
  LTS, including `bash-completion`, `bat`, `fzf`, `jq`, `strace`, `lsof`, and
  `sysstat` (`pidstat` and `iostat`).
- `scripts/tools/sudocurl.sh` — install system-wide tools via `curl` (Starship).
- `scripts/tools/neovim.sh` — install or update Neovim from the official stable
  Linux archive. Versioned releases live under `~/.local/opt/nvim`; the active
  version is exposed as `~/.local/bin/nvim`, and old releases are retained.
- `scripts/tools/powershell.sh` — reuse an existing `pwsh`, or install a pinned,
  checksum-verified PowerShell LTS archive for Linux x86-64 or ARM64 under
  `~/.local/opt`, with `~/.local/bin/pwsh` as the entry point. Existing
  PowerShell installations are not upgraded or replaced. Run it with `--dry-run`
  to preview the action.
- `scripts/tools/blesh.sh` — install a pinned prebuilt `ble.sh` release and its
  fzf integration under `~/.local/share/dotfiles/blesh/`. It does not require
  build tools or `sudo`.
- Other scripts in `scripts/tools/` install `curl`, `npm`, Cargo, Go, `uv`, and
  .NET tools. Cargo installs `git-delta`; Go tools install to `~/.local/bin`,
  including Mike Farah's `yq`. The .NET setup installs `netcoredbg` for
  Neovim's debugger, `dotnet-counters`, `dotnet-dump`, `dotnet-trace`,
  `dotnet-stack`, and `dotnet-outdated-tool` (`dotnet outdated`).

Run `./tests/powershell-installer.sh` to check PowerShell installer dry-runs in
an isolated temporary home without downloading or installing PowerShell.

Dotfiles are stored under `dotfiles/home/` and linked into `$HOME` by the
dotfiles installer. Third-party .NET install scripts live under
`scripts/vendor/`.

Interactive Bash loads `bash-completion` before fzf completion. When `ble.sh` is
installed, its fzf-specific integration replaces the standard fzf Bash scripts
to preserve fzf keybindings and completion (Ctrl-R history search and Ctrl-T
file selection) without conflicting with ble.sh. Without ble.sh, the standard
fzf scripts are used. Debian's `batcat` command is exposed as `bat`.
