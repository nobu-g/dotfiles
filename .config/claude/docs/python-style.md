# Python Style

- Follow project-local conventions and the `ruff` configuration in `pyproject.toml`.
- Add type hints to all public function signatures and non-obvious internal boundaries, using syntax supported by the project's minimum Python version. Prefer precise types such as `list[Path]`, and omit annotations that only repeat an obvious inferred type.
- Write Google-style docstrings for public APIs whose behavior, contract, exceptions, or assumptions are not self-evident. Omit sections that add no information.
- Use `@dataclass(frozen=True)` for plain internal data, and pydantic v2 `BaseModel` where validation or serialization matters (config, schemas, API payloads). Both can coexist in one project.
- Log through stdlib `logging` with a module-level `logger = logging.getLogger(__name__)`, not `loguru`. `print` is fine for CLI output.
- Indent multi-line strings with the surrounding code and wrap them in `textwrap.dedent(...)`, starting the text on the line after `"""\`. In prompts, write one line per bullet or paragraph instead of hard-wrapping.

## Paths and file I/O

- Use `pathlib.Path`, not `os.path`. Do not hard-code absolute local paths; prefer paths relative to the repository root or configured directories.
- Join paths with `/`. To call a method on a freshly joined path, use `.joinpath(...)` instead of parenthesizing: `output_dir.joinpath("images").mkdir(parents=True, exist_ok=True)`.
- Read and write whole files with `pathlib` instead of `with open(...)`, including JSON: `json.loads(path.read_text())` and `path.write_text(json.dumps(data, indent=2, ensure_ascii=False))`.
- Create parent directories before writing outputs. Do not overwrite existing outputs unless explicitly requested; include dates or run identifiers in the names of time-dependent ones.

## Libraries

- Use polars for DataFrame work, preferring `LazyFrame`. Use pandas only when a dependency or legacy code requires it, and convert back to polars as soon as practical.
- State the expected join cardinality with `validate`, e.g. `validate="m:1"`.
- In Streamlit, do not use the deprecated `use_container_width` when the element supports `width`. Replace `True` with `width="stretch"`, and `False` with `width="content"` if the element supports it.
