# Pipeline contract (single-vendor lane)

## Severity ladder

- **BLOCKER** — wrong behavior, data loss, security hole, crash, or
  silent divergence from the assigned task.
- **MAJOR** — unhandled edge case or error path, missing/broken test for
  changed behavior, meaningful perf regression, violation of the repo's
  agent instructions, a KNOWLEDGE constraint, or a learned rule.
- **MINOR** — misleading naming, dead code, needless complexity.
- **NIT** — style preference. Never blocks.

## Verdicts

`APPROVE` · `APPROVE-WITH-NITS` (only MINOR/NIT — done; nits reported
upward, not looped) · `REVISE` (≥1 BLOCKER/MAJOR — only these loop) ·
`ERROR` (review failed to run; never invent findings) · `PENDING
(reviewer unavailable)` (no independent reviewer existed — the item
stays unmerged unless the user explicitly accepts unreviewed code).

Fallbacks: strong-reviewer tier unavailable → a subagent on the
orchestrator's own model reviews at the same severity bar. Reviews never
fall to a cheaper tier, and the orchestrator NEVER self-approves —
the acceptance gate is a conformance audit, not a review.

## Quality checklist (priority order)

1. Correct for the stated task, including edge cases and error paths.
2. Matches the repo: obeys its agent instructions, mirrors local idiom,
   reuses existing helpers (search before writing).
3. **Structurally coherent**: every import, config key, env var, route,
   schema field, and dependency the diff references must resolve in THIS
   repo — verify bindings by search, never by plausibility (this defect
   class evades type checks and tests almost entirely and concentrates
   in cross-cutting multi-file work).
4. Minimal diff: no drive-by refactors, no new dependencies unless
   required, no dead code or debug leftovers.
5. Tests: behavior changes come with updated/new tests when a harness
   exists; verification actually ran, not just claimed.
6. Efficient: no quadratic loops on unbounded data, no repeated
   IO/renders.
7. Secure: no secrets in code, inputs validated at trust boundaries, no
   injection via string-built queries/commands/HTML.
8. No violations of the project's learned-rules file.

## Gates before review

The repo's cheap gates (typecheck/lint on touched files — never full
suites) must pass in the item's tree before ANY reviewer round; failures
bounce back to the implementer for free.

## Isolation & merge

Parallel items always run in isolated git worktrees; a single item may
use the main checkout only when `git status` is clean. Symlink
`node_modules`/`.env*` into worktrees if verification needs them. Merge
vehicle is a patch: after each round the implementer stages everything
and writes `git add -A && git diff --cached --binary >
<item-dir>/tree.patch`; on ACCEPTED the orchestrator applies it from the
MAIN checkout root with `git apply --3way` and removes the worktree. The
item directory lives in the MAIN checkout
(`<repo>/.claude/pipeline/<item-slug>/`, git-excluded).

## Handoff files

`00-status.md` (orchestrator-owned resume state: phase, round, tree,
tier, risk, verdicts, triage, acceptance, next action) · `01-task.md`
(brief) · `02-report.md` (implementer report) · `03-review-r<N>.md`
(primary review) · `03b-review-r<N>.md` (second review, high-risk) ·
`04-revision-r<N>.md` (delta report per revision) · `05-triage-r<N>.md`
(evidence table) · `06-acceptance.md` (acceptance audit) · `tree.patch`.

## Report & finding formats

Implementer (delta reports list only the round's changes):

```
TREE: /absolute/path
FILES CHANGED:
- path — one-phrase reason
VERIFICATION:
- command run → result (or why nothing was runnable)
ASSUMPTIONS/RISKS:
- anything the reviewer should probe (or "none")
```

Reviewer: `[SEVERITY] file:line — defect + concrete failure scenario`,
findings list, then exactly one `VERDICT:` line last (REVISE lists
required fixes, numbered).

## Delta reviews (rounds >1)

Verify the previous round's numbered fixes landed + review only the
revision's touched files + keep an UNSCOPED `git status` check. Never
re-litigate approved code. Also confirm no fix reached green by
WEAKENING — deleted/loosened assertions, skipped tests, widened types
are BLOCKERs.

## Run log & learned rules

One line per item at close-out to a `run-log.md`
(`YYYY-MM-DD | repo | cast | item | risk | rounds | escalated 0/1 |
refuted-findings N | verdict`) — the pipeline's quantitative memory.
Learned rules: append-only imperative lines (date + origin) distilled
from recurring finding classes; every role reads them; violating one is
an automatic MAJOR; start empty and prune stale rules.
