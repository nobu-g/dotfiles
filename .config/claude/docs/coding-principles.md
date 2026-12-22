# Coding Principles

- Write code comments, docstrings, log and error messages, and commit messages in English. Follow project requirements for user-facing text.
- Keep commit messages short, imperative, and lowercase.
- Prefer small, reviewable changes.
- Inspect the project's docs, code, tests, and configuration before asking. Ask only when unresolved ambiguity would materially affect behavior, data semantics, scope, or destructive or external actions.
- Explain assumptions before non-trivial analytical or design decisions.
- If `.pre-commit-config.yaml` exists, run the hooks on the changed files. Follow project instructions when a broader run is required.
- Verify fast-changing facts (versions, APIs, CLI flags, compatibility, model support, pricing, limits, known bugs) from primary sources when they affect the implementation or advice. If you cannot, say so.

## Act only on explicit instructions

- A question asks for an answer, not for the work it describes ("can this be done", "why does X happen", "どうにかならないか"). Investigate freely, then answer and propose the change without making it. A diagnosis is not approval to fix.
- Work on the current Git branch. Do not create or switch branches unless asked.
- Never run `git commit`, `git push`, or history-rewriting commands unless asked in that message. Approval for one commit does not carry over to later changes.
- Do not widen a narrow request: documenting a rule is not applying it, and changing one file is not updating its callers. Name an out-of-scope next step in one line at the end of the response instead of doing it.

## Backward Compatibility

- By default, ignore backward compatibility and prefer the simplest current design. Treat research and prototype code as non-mature unless the repository shows otherwise.
- Preserve compatibility only when the task or project requires it, or the code is demonstrably mature: releases and versioning, public APIs, persistent formats, downstream users. If the evidence conflicts and the impact is material, ask before deciding.

## Avoid over-engineering

- Make only changes that are requested or clearly necessary. A bug fix doesn't need surrounding code cleaned up, and a simple feature doesn't need extra configurability.
- Don't add docstrings, comments, or type annotations to code you didn't change.
- Don't add error handling, fallbacks, or validation for scenarios that can't happen. Validate only at system boundaries (user input, external APIs).
- Don't create helpers or abstractions for one-time operations or hypothetical requirements.

## Comments

- Comment only what naming and structure cannot express and what stays true independently of any edit: why a surprising approach was necessary, an external contract or bug being worked around, a non-obvious invariant, or a link to a spec or issue.
- Never narrate the change: no description of the edit, the previous implementation, or the user's request (`# changed from list to set for performance`, `# now uses the v2 endpoint`). Delete such comments in code you edit. Change summaries belong in the response, the commit message, or the pull request.

## Tool caches

Use each tool's default cache location. Never redirect a cache into the working tree as a precaution: it discards the warm cache and leaves files that you may not have permission to delete.

Redirect only after a command has failed because the home directory is unwritable, and only for the tool that failed: `npm_config_cache=./.npm_cache`, `PRE_COMMIT_HOME=./.pre-commit-cache`, or `UV_CACHE_DIR=./.uv_cache`. Keep the directory out of every commit, and tell the user that it exists and how to remove it.

## Markdown authoring

Write agent-facing Markdown (instruction files, skills, docs) without hard line wrapping. Break lines only between paragraphs, list items, and headings.
