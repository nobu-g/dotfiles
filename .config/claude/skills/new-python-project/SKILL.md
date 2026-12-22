---
name: new-python-project
description: Scaffold a new Python data/ML project in this developer's standard form, with ready-to-use templates — repo layout, pyproject.toml/ruff/ty/pre-commit setup, config and CLI choice (Hydra vs argparse), test layout, and CLAUDE.md/README conventions. Use when starting a new Python project, setting up its toolchain or config, or aligning an existing repo to these conventions.
---

# new-python-project

Conventions for how the repo is structured and tooled. For Python style, paths, and uv/ruff/ty usage, follow the docs in `~/.config/claude/docs/`.

## Standard layout

```
<repo>/
├── src/                    # source — NO src/__init__.py (src is a dir, not a package)
├── configs/                # Hydra config groups (only if using Hydra)
├── tests/
│   ├── conftest.py         # test-case loader / fixtures
│   └── data/               # snapshot/fixture files
├── data/                   # inputs (gitignored)
├── outputs/                # run artifacts (gitignored)
├── .envrc                  # `layout uv` (direnv), gitignored
├── .gitignore              # generated via gitignore.io (+ data/ outputs/ .envrc)
├── .pre-commit-config.yaml
├── pyproject.toml          # project + ruff + ty config all live here
├── CLAUDE.md               # AGENTS.md may symlink to it
└── README.md               # + README.ja.md for shared/internal projects
```

Imports within `src/` are module-relative (`from metrics.bleu import ...`), or package-qualified when the project nests a named package under `src/` (e.g. `src/my_package/`).

## Templates

Copy these from `templates/` and adapt them; don't hand-write them.

- `pyproject.toml`: set `name`, `description`, and `dependencies`, then trim the ruff `select` list for the project.
- `.pre-commit-config.yaml`: run `pre-commit autoupdate` to replace every `rev: PLACEHOLDER` with the latest version.
- `envrc`: copy to `.envrc`, keep only the API keys and secrets the repo needs, and make sure it is gitignored.

Fetch `.gitignore` from gitignore.io and append the project-specific entries:

```bash
wget -qO .gitignore "https://www.toptal.com/developers/gitignore/api/python,macos"  # adjust `python,macos` to the project
```

## Config and CLI

- **Simple tool or library** (one transform, few options): no CLI, or a thin `argparse` `cli.py`.
- **Experiment pipeline** (many swappable components, parameter sweeps): Hydra, with config groups in `configs/`, `@hydra.main(version_base=None, config_path="../configs", config_name="default")`, and a `default.yaml` composing `base.yaml` and the group defaults. Don't use Hydra unless there are real config groups to compose.

## Tests

Favor a snapshot style: fixture files under `tests/data/` paired by stem and loaded in `conftest.py`. Don't add a `[tool.pytest]` section; the defaults are enough.

## Docs

- **CLAUDE.md** (English): Project Overview → Common Commands → Architecture → (Extension Points / Configuration for larger repos). Write only repo-specific facts: deviations, guard flags, per-entry-point extras, shared-storage symlinks, pipeline order, known traps. Don't restate the global `CLAUDE.md` or `pyproject.toml`.
- **README.md**: title and one-line subtitle → setup (`uv sync`) → quickstart → configuration. For shared or internal projects, add `README.ja.md` with cross-links (`[English](README.md) | [日本語](README.ja.md)`) and keep both in sync.
