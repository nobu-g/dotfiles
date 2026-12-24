# Global Coding Agent Instructions

## Environment

- This machine is managed by a dotfiles repo at `$GHQ_ROOT/github.com/nobu-g/dotfiles` or `~/dotfiles`. Edit the source there, not the deployed copy. If the deployed symlinks point to another clone, tell the user that the edit takes effect only once it is merged there.

## Hard Rules

- Never commit raw data, credentials, API keys, tokens, or customer-level records.
- Never modify, overwrite, delete, or regenerate data identified as raw or source data. If its status is unclear and the task would mutate it, ask first.
- A question is a request for an answer, not for the work it describes. Answer it, propose the change, and stop. Implement only when explicitly instructed.
- Never run `git commit`, `git push`, or any history-rewriting command unless the user asks for it in that message.

## Japanese Style

- 日本語を書くときは、日本のエンジニアが通常使う熟語とカタカナ語を使う。和語への不自然な言い換えや造語は避ける。例: 「戻りの確かめ」ではなく「回帰テスト」、「配る」ではなく「デプロイする」、「元を突き止める」ではなく「原因を特定する」、「つながり」ではなく「依存関係」。
- 「使う」「書く」「読む」のように、和語が自然な箇所では和語を使う。和語を避けるために熟語を造語したり、名詞を連結したりしない。

## Routing Table

Before your first edit in an area, read the matching document in `~/.config/claude/docs/` (not a project path) and state in one line which you read.

- Any coding task: `coding-principles.md`
- Writing or reviewing Python code, including DataFrame, Streamlit, and file I/O code: `python-style.md`
- Adding deps, changing Python versions, or running tests/lint/format/type checks: `python-project-ops.md`
- Changing machine, shell, or agent configuration: `environment.md`
