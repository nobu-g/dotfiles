---
name: refactor-codebase
description: Refactor an existing codebase or module toward the simplest design that does the job, across files and within them. Use when asked to refactor, simplify, clean up, or restructure code that has accumulated complexity, especially code written incrementally by coding agents, including Japanese requests such as "リファクタリングして", "コードを整理して", "コード全体を見直して", or "シンプルにして". Not for feature work or for cleaning only the current diff.
---

# Refactor Codebase

Judge every change by whether the result has fewer concepts, fewer code paths, and less code a reader must hold in mind. A change that only moves complexity around, or adds structure for hypothetical flexibility, is not a refactor.

## Principles

- Prefer deleting to rewriting, and rewriting to adding. Inline before you extract.
- Extract only when the pieces share a reason to change, not merely a shape.
- One concept, one implementation, one way of doing it across the repository.
- Design for the callers that exist today. Remove options, parameters, and branches none of them needs.
- Every layer must hide real complexity behind a simpler interface.

## Look for

Highest priority, typical of agent-written code:

- Special-case `if`s and flags bolted on per request where one general rule would cover all cases.
- Reimplementations of an existing helper, the standard library, or an installed dependency.
- The same problem solved differently in different places: error handling, logging, config loading, path handling, I/O.
- Leftovers: unused functions, parameters, and branches, compat shims, old implementations beside new ones, debug output, stale TODOs.
- Defensive code for states that cannot occur, swallowed exceptions, silent fallbacks.
- Speculative generality: interfaces with one implementation, factories, registries, config knobs nobody sets, parameters always passed the same value.

Across files:

- Misplaced code, circular imports, and dependencies pointing the wrong way between layers.
- Pass-through wrappers and modules whose interface is as complex as their body.
- Files or classes that mix unrelated responsibilities, and single concepts split across many tiny modules.
- Multiple libraries serving the same purpose, and unused dependencies.

Within a file:

- Functions and classes too long to read at once, or so small that following the logic means jumping between them.
- Names that are vague, inaccurate, or inconsistent with the same concept elsewhere.
- Raw dicts, tuples, or strings carrying structured data; types that allow invalid states; `Any`, casts, and type-check suppressions.
- Long parameter lists, boolean parameters that switch behavior, inconsistent return conventions (`None` versus raising).
- Hidden side effects, mutable global state, work done at import time, logic tangled with I/O.
- Deep nesting, repeated computation, magic numbers, duplicated constants.

Comments and docs are covered by `trim-comments-and-docs`, fallbacks by `no-silent-fallback`, and tests by `prune-tests`.

## Process

1. Take the user's scope if given. Otherwise cover the repository, starting from the files that change most often (`git log --format= --name-only | sort | uniq -c | sort -rn`).
2. Read the in-scope code fully, and survey how the repository already handles each recurring concern. Converge outliers to the simplest existing convention; do not invent a new one when an adequate one exists.
3. Ignore backward compatibility by default (`coding-principles.md`): change internal APIs, signatures, and module layout freely, and update every caller. Changes to user-facing behavior, such as CLI options, output formats, persisted data, or public API semantics, need approval first. Propose the ones that remove a lot of complexity together, each with the behavior that changes, who could notice, and what is removed.
4. Work in small steps and run the affected tests after each group of changes. Update tests to follow intended changes, never to make an unintended one pass silently.
5. Stop when no remaining candidate makes the code meaningfully simpler. Do not churn code for taste.

## Report

Run the full test suite and any configured lint and type checks. Report the results, what was removed, merged, and renamed, net lines changed, and the user-facing proposals with their status.
