# Agent Instructions

## Repository purpose

This repository contains user dotfiles and scripts for setting up a Linux
development environment. The main package bootstrap script supports Debian
stable (including Crostini) and Ubuntu LTS; user-level tools are installed by
the focused scripts in the repository. Go-installed tools use
`$HOME/.local/bin`. Focused scripts live under `scripts/`, and home-directory
sources live under `dotfiles/home/`.

## Safety and ownership

- Run `install.sh` as the normal user. It must reject root execution.
- Only the system stage may use `sudo`, and it must invoke
  `scripts/system/apt.sh` and `scripts/tools/sudocurl.sh` specifically. Dotfile
  and user-tool scripts must run as the invoking user.
- Never delete or overwrite existing home-directory files during dotfile installation. Move conflicts to a clearly named backup directory and preserve their relative paths.
- Do not run installers, network downloads, or privileged commands as part of routine validation. Prefer syntax checks and the installer's `--dry-run` option.
- Treat existing user changes as intentional. Inspect diffs before editing files that already have local modifications.

## Shell scripts

- Write Bash scripts with quoted expansions, arrays for argument lists, and clear error messages.
- Keep setup tasks in their existing focused scripts; `install.sh` is the user-facing orchestrator.
- Keep installation repeatable: rerunning it should not duplicate profile configuration or back up an already-correct symlink.
- Do not silently change the set of third-party tools installed by the focused scripts.

## Validation

- Check edited Bash files with `bash -n`.
- Check formatting with `shfmt -i 4 -ci -d` when available.
- Verify safe behavior with `./install.sh --help`, `./install.sh --dry-run`, and isolated temporary-home tests. Do not run the full installer as a test.
