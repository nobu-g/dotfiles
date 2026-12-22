# Environment

- A dotfiles repo manages this machine's shell config, packages (Homebrew, uv, cargo), and application configs. It is at `$GHQ_ROOT/github.com/nobu-g/dotfiles` or `~/dotfiles`.
- `make deploy` symlinks its files into place, and `make init` installs packages. Edit the source in the repo, not the deployed files.
- The Claude Code config directory is `~/.config/claude` (`CLAUDE_CONFIG_DIR`), **not** `~/.claude`. Its source is `.config/claude/` in the repo. In scripts and settings, refer to it as `${CLAUDE_CONFIG_DIR:-$HOME/.config/claude}`.
- The login shell is zsh with `ZDOTDIR=~/.zsh`. The config is split into modules under `.zsh.d/.zshrc.d/` in the repo (aliases, completion, keybindings, etc.).
