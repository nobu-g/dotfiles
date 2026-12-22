# Repository Guidelines

Personal dotfiles for macOS and Linux.

## Layout

- `init/`: package installation. Platform Brewfiles live in `init/homebrew/{macos,linux}/`; `Brewfile.full` is used only with `FULL_INSTALL=1`.
- `deploy/main.sh`: symlinks `.zsh.d/` into `$ZDOTDIR` (default `~/.zsh`), `.config/*` into `~/.config`, and selected `bin/` scripts into `~/.local/bin`; sets up launch agents on macOS.
- `dockerfile/`: images for the Linux CI jobs.

## Commands

- `make install`: runs `update`, `init` (packages), and `deploy` (symlinks). `install` and `init` accept `SUDO=1`, `FULL_INSTALL=1`, and `HOMEBREW_PREFIX=/path`. `make help` lists the other targets.
- `make test`: checks installed tools, aliases, and functions.
- `pre-commit run --all-files`: run before pushing.

CI runs lint and the Linux and macOS install tests on pushes to `main` and on pull requests.

## Conventions

- Branch on `$OSTYPE`: `darwin*` and `freebsd*` mean macOS, `linux*` and `cygwin*` mean Linux.
- Name scripts in lowercase with hyphens, make them executable, and include a shebang.
- Keep commits to one concern, with a short imperative subject.
- In PRs, state what changed, why, the affected OS targets, and the commands you ran.
- Do not commit secrets, host-specific tokens, or machine-local credentials.
- Review changes to `install.sh`, `init/main.sh`, and `deploy/main.sh` carefully: they run privileged operations or affect the login shell.
