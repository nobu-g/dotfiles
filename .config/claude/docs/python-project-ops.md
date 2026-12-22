# Python Project Operations

## Tooling

- Use `uv` for dependencies and environments. Never invoke `pip`, `pip3`, `python -m pip`, Poetry, Conda, Pipenv, or EasyInstall.
- Use `ruff` for linting and formatting, and `ty` for type checking.

## Dependencies

- Preserve an existing project's manifest and lockfile format unless the task requires a migration. For new projects, use `pyproject.toml` and `uv.lock`.
- In a uv-managed project, add runtime dependencies with `uv add <package>` and development ones with `uv add --group dev <package>`.
- Declare every directly imported third-party package; do not rely on transitive dependencies.
- Keep non-imported dependencies that the project uses as command-line tools, plugins, build backends, entry points, type stubs, or data packages.
- After dependency changes, sync the environment and review the manifest and lockfile diffs.

## Python version

- In an existing project, follow `requires-python`, the CI matrix, and `.python-version`.
- For a new project, choose the minimum version from its target environment and dependencies after checking the current CPython support status.
- Keep `requires-python` as a range, and pin the development interpreter with `uv python pin <version>`.

## Validation

- Follow project-specific validation commands when present. Otherwise run `uv run pytest <path>` and `pre-commit run --files <changed files>`.
- Use pre-commit as the canonical runner for linting, formatting, and type checking. If `ruff` and `ty` are development dependencies, use `uv run ruff ...` and `uv run ty ...` for ad hoc checks.
- Broaden to the full test suite or `pre-commit run --all-files` when project instructions or the change's scope and risk call for it.
