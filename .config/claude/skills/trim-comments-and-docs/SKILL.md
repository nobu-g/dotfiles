---
name: trim-comments-and-docs
description: Prune redundant comments and repository documentation, consolidate knowledge, and reduce always-loaded agent context. Use when asked to simplify or reorganize existing comments, docs, or agent instructions, including Japanese requests such as "冗長なコメントを削減して", "ドキュメントの重複を整理して", or "READMEやCLAUDE.mdをスリム化して".
---

# Trim Comments and Docs

Minimize what readers must read and maintain while preserving what they need to use or change the project correctly. Prefer deletion and consolidation over rephrasing or relocation.

## Decide what earns its place

Read the relevant code and documents before editing. For each passage, ask what decision it helps a future reader make.

- Delete explanations evident from the code, obsolete instructions, task narration, and conversational residue. Do not turn each past incident into a permanent rule.
- Keep contracts, constraints, and rationale that the reader would otherwise lack. Public documentation should let callers use an interface without inspecting its implementation.
- Preserve the conditions under which a claim holds, and distinguish current requirements from observations and historical decisions.

For example, delete `# Sort records by timestamp` above `records.sort(key=lambda r: r.timestamp)`, but keep `# The provider requires this header even for empty requests`. Remove a completed migration's notes from agent instructions; move them to an upgrade guide only if supported users still need them.

## Choose one home

- **Code comments:** non-obvious reasons or invariants needed to change the adjacent logic safely.
- **User or API documentation:** contracts, usage, configuration, and operational guidance.
- **Agent entrypoints:** current conclusions and instructions needed across routine tasks.
- **On-demand documents:** specialized context, supporting evidence, and history worth retaining. State when to consult them.

Keep each fact in one authoritative location; code and configuration are authoritative for what they define. Deduplicate meaning, not wording: an overview may summarize supporting detail but should not repeat its specific values. Prefer existing documents, and keep each explanation whole rather than scattered across files.

A shorter entrypoint is not an improvement if the same clutter survives in new files or unconditional imports.

## Verify the reduction

Preserve behavior, machine-consumed directives, required notices, and active project constraints. Check retained claims against the evidence, and surface uncertainty instead of silently resolving it. Review affected links and run the relevant checks.

Report the meaningful deletions and relocations briefly in the response, not in a new document.
