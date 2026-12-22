---
name: prune-tests
description: Prune low-value tests and consolidate duplicated ones across a test suite while holding coverage. Use when asked to clean up, slim down, deduplicate, or audit an existing test suite, including Japanese requests such as "テストを整理して", "不要なテストを削って", "重複したテストをまとめて", or "テストが多すぎる". Not for writing tests for untested code.
---

# Prune Tests

A test earns its place only by catching a credible regression that no other test catches.

## Judge each test

Each contract should have one primary test at the strongest boundary that can observe it, usually the public entry point. Another layer deserves its own test only for a distinct risk the primary test cannot reach.

Delete or merge tests that match these patterns unless you can name the contract they alone guard:

- No meaningful assertion, or only "does not raise" on a path that cannot raise.
- Expected values produced by the code under test, self-comparisons, or snapshots of data the test itself defines.
- Greps of source text, imports, or export lists.
- Assertions on private helpers or call shapes (`assert_called_with` on an internal) already covered at a real boundary.
- Mocks that implement the behavior being asserted.
- The same contract exercised again with trivially different inputs, or replayed per caller of a shared helper.
- Negative tests that pass for an unrelated reason, such as a rejection from a different guard.
- Names that promise more than the assertions check; judge by the assertions.
- Tests that exist only to keep a test-only export, flag, or wrapper alive. Delete that production seam too when nothing else uses it.

Merge near-duplicates into one parametrized test and share setup through fixtures. Do not delete cases that cover genuinely different behavior.

## Set a target

Without a target, a cleanup stalls after the obvious deletions. Use the user's target if given; otherwise propose one and proceed, e.g. "remove the least valuable 20% of tests in `<scope>`, keeping line and branch coverage within 2 points of the baseline." The target never permits cutting a test that guards a named contract. Stop short of it only when you can state, for each remaining candidate, the contract it guards.

## Report

Measure coverage with the project's tooling before and after, and run the full affected suite after the changes. Report both coverage figures, the number of tests removed and merged, the patterns behind them, and any test you kept despite matching a pattern, with the contract it guards.
