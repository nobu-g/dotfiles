---
name: no-silent-fallback
description: Remove silent fallbacks and default values so that a missing value fails loudly — `dict.get(key, default)`, `or`/`??` defaults, default arguments, `${VAR:-x}`, swallowed exceptions. Use when asked to remove fallbacks or defaults, to make arguments, flags, or config keys required, to audit a codebase for silent defaulting (「フォールバックを消して」「デフォルト値をやめたい」「引数を必須にしたい」「守備的な実装をやめたい」), or when deciding whether a new parameter deserves a default.
---

# no-silent-fallback

The goal is not zero defaults. It is **zero defaults that can only be reached by a mistake**.

Don't sweep for fallbacks as a side task inside an unrelated change.

## Decision test

A default **hides a bug** if any of these hold:

1. **Reachable only by mistake.** Every production call site already passes the value.
2. **Layered or duplicated.** The same value gets a default in more than one place. If the layers disagree, the effective value depends on the entry point.
3. **It decides what the output means.** Data source, format, mode, page, sandbox, working directory, model. The run no longer records how it was produced.
4. **It fabricates data from absence.** A synthesized id (`region_id or f"crop-{i:03d}"`), a coordinate (`bbox.get("l", 0.0)`), a size, or a metric (`0 tokens, 0 USD`). Corrupted output that passes validation is worse than a crash.
5. **It is unreachable.** An upstream check guarantees the value. Delete the branch instead of converting it into a raise.

A default is **legitimate** if any of these hold:

- It is the specification, such as a protocol's documented default.
- It is a tuning constant or threshold that is part of the documented contract.
- Absence has a documented meaning: an omitted `--output` means in-place.
- A read-only or display layer tolerates older or partial records.
- The degradation is labeled in the output, so a reader can tell it happened.
- It passes through whatever exists, such as env vars that may be unset.
- It is a test seam (`now: datetime | None = None`), though injecting explicitly is better.

If the case is unclear, ask: *if this default fires in production, will anyone ever find out?* If not, it hides a bug.

## Move the failure earlier

- **Encode the requirement in the signature or schema**, not in a runtime guard: required argument or field, `required=True`, `${VAR:?…}`.
- **Fail once, at the boundary that owns the value** (CLI, config loader, external input), then trust it downstream. Don't replace four defaults with four raises.
- **Never leave a path that yields an invalid value.** `${VAR:-}` still gives an empty string, and an unchecked `T | None = None` fails far from its cause.
- **Name the missing thing and how to supply it**: `HOST_UID is not set: export it via direnv or run through the Makefile`.
- **Raise, don't `assert`**, for anything a caller can get wrong; assertions vanish under `-O`.
- **Delete the parameter** and inline the constant when only one value is ever valid.

## Update every caller in the same change

- call sites, tests, and fixtures;
- wrappers, entrypoints, and containers (compose env, Dockerfile, Makefile targets);
- the config schema and every committed config file;
- example commands in README, CLAUDE.md, and docs;
- hand-maintained parallel ports, such as a Python↔TypeScript mirror or duplicated validators.

Removing a default from a published library's public API is a breaking change: see `Backward Compatibility` in `coding-principles.md`. For internal, research, or prototype code, take the clean signature.

## Less obvious patterns

| Construct | Fail-loud form |
| --- | --- |
| `d.get("k") or v`, `a \|\| b`: also swallow a valid `0`, `""`, `[]` | `d["k"]`; a required field in the type |
| pydantic `Field(default=...)` or loader defaults on a run-defining key: the dumped config hides the effective value | required field + `ConfigDict(extra="forbid")`, so typos fail too |
| `getattr(obj, "attr", v)`: hides renames | plain attribute access |
| `except …: return None` | catch the one expected exception, or let it propagate |
| `if not path.exists(): return` for a guaranteed artifact: reports a bug as success | raise |
| `zoom = max(dpi, 300) / 72`: silently rewrites the caller's value | validate the range and reject, or drop the parameter |
| `field?: T` in an input interface: every consumer grows its own `??` | `field: T` |
| `table[key] ?? []` after `key` was validated: dead fallback | index directly |

## Audit

When the request is to list the places first, produce a report and stop.

1. Read the real entry points first (CLI, config loader, orchestration, container entrypoint) to learn what production always passes.
2. Sweep mechanically. These patterns over-report; classification is the work.

   ```bash
   rg -n --type py '\.get\([^)]+,'                          # dict.get with a default
   rg -n --type py '\bor\s+(0|0\.0|""|\[\]|\{\}|False)'      # falsy-swallowing `or`
   rg -n --type py '=\s*(None|0|""|False|\[\]|\{\})\s*[,)]'  # default arguments
   rg -n --type py 'getattr\([^,]+,[^,]+,'                   # getattr with a default
   rg -n --type py 'default=|default_factory='               # argparse / pydantic
   rg -n --type py -U 'except[^:]*:\s*(pass|return)'         # swallowed exceptions
   rg -n --type py 'environ\.get\(|getenv\('                 # env defaults
   rg -n --type ts '\?\?|\|\|'                               # nullish / falsy fallbacks
   rg -n --type ts '^\s*\w+\?:'                              # optional interface fields
   rg -n --glob '*.{sh,zsh,yml,yaml}' '\$\{[A-Za-z_][A-Za-z0-9_]*:-'
   ```

3. Classify every hit with the decision test, and record the caller evidence: the `file:line` that already passes the value.
4. Write the report from `references/audit-report-template.md`, in the user's language. Always include the *no change needed* section with reasons, so the next sweep does not re-flag the same lines.
5. Order by blast radius: values that decide what the output means → fabrications from missing data → dead fallbacks → cosmetic. Group items that follow from one decision.

## Fix

1. Take one decision at a time, and run the project's tests and build after each.
2. **Prove the new failure is loud.** Run with the value missing and read the message, e.g. `env -u HOST_UID docker compose config`.
3. Report what became required, what was deleted as dead code, what was kept and why (including any deviation from the plan), how each new failure was verified, and which callers, configs, or docs changed.
