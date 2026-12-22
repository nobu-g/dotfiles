# Global Codex Instructions

## Environment

- This machine is managed by a dotfiles repo at `$GHQ_ROOT/github.com/nobu-g/dotfiles` or `~/dotfiles`. Edit the source there, not the deployed copy. If the deployed symlinks point to another clone, tell the user that the edit takes effect only once it is merged there.
- The Codex home directory is `~/.config/codex` (`CODEX_HOME`), not `~/.codex`.
- Skills are shared with Claude Code: edit them in `.config/claude/skills/`; they deploy to `~/.agents/skills/`.

## Hard Rules

- Never commit raw data, credentials, API keys, tokens, or customer-level records.
- Never modify, overwrite, delete, or regenerate data identified as raw or source data. If its status is unclear and the task would mutate it, ask first.
- Ask for clarification when data semantics are unclear.
- Use `uv` exclusively for Python dependency management. Never use pip, conda, poetry, or pipenv.

## Routing Table

Read the matching document in `~/.config/claude/docs/`, which is shared with Claude Code.

- Every coding task: `coding-principles.md`
- Writing or reviewing Python code: `python-style.md`
- Dependencies, tests, lint, type check: `python-project-ops.md`
- Streamlit applications: `streamlit.md`
- DataFrame operations: `dataframe-polars.md`
- File paths and I/O: `path-and-io.md`
- Machine setup, dotfiles, shell, Codex or Claude config: `environment.md`
