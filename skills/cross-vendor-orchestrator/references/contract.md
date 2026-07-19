# Pipeline contract (shared by every role)

Every agent in the pipeline reads this file (or receives it inline) plus
the project's learned-rules file if one exists.

## Severity ladder

- **BLOCKER** — wrong behavior, data loss, security hole, crash, or the
  implementation silently diverges from the assigned task.
- **MAJOR** — unhandled edge case or error path, missing/broken test for
  changed behavior, meaningful perf regression, violation of the repo's
  agent instructions (CLAUDE.md/AGENTS.md) or a learned rule.
- **MINOR** — misleading naming, dead code, needless complexity.
- **NIT** — style preference. Never blocks.

## Verdicts

- `VERDICT: APPROVE` — no findings above NIT.
- `VERDICT: APPROVE-WITH-NITS` — only MINOR/NIT. Item is done; nits are
  reported upward, not looped.
- `VERDICT: REVISE` — at least one BLOCKER or MAJOR. Only these loop.
- `VERDICT: ERROR` — the review itself failed to run; never invent
  findings.
- `VERDICT: UNAVAILABLE` — the reviewer's model could not run (quota,
  outage, auth). Not a judgment on the code.

## Fallback matrix (no silent degradation, ever)

- Codex/Sol reviewer UNAVAILABLE → a subagent on the ORCHESTRATOR'S model
  substitutes for the round (same severity bar; its verdict decides).
- Orchestrator-model reviewer leg unavailable (usage limit, safety
  refusal — it must return `VERDICT: UNAVAILABLE` + a one-line reason
  rather than a partial or hedged review; or its dispatch fails) → refill
  that slot with ONE fresh, independent Sol session (ultra on high-risk).
  A high-risk dual then runs as two independent Sol sessions — note the
  same-model degradation in the final report.
- Fixer unavailable → route the fix round to the original implementer.
- Reviews and fixes NEVER fall back to a weaker model in either family.
- Both review sources down the same round: an item with no completed
  review is BLOCKED; an item already holding one completed independent
  review proceeds on that verdict alone, degradation noted.

## Quality checklist (what "good" means, in priority order)

1. Correct for the stated task, including edge cases and error paths.
2. Matches the repo: obeys its agent instructions, mirrors local idiom,
   reuses existing helpers (search before writing).
3. **Structurally coherent**: every import, config key, env var, route,
   schema field, and dependency the diff references must resolve in THIS
   repo — verify bindings by search, never by plausibility.
   Locally-valid-but-unanchored structure evades type checks and tests
   almost entirely (97%/100% evasion measured in arXiv:2607.08981) and
   concentrates in cross-cutting multi-file work.
4. Minimal diff: no drive-by refactors, no new dependencies unless the
   task requires one, no dead code or debug leftovers.
5. Tests: behavior changes come with updated/new tests when a harness
   exists; verification actually ran, not just claimed.
6. Efficient: no quadratic loops on unbounded data, no repeated
   IO/renders, work batched where the platform expects it.
7. Secure: no secrets in code, inputs validated at trust boundaries, no
   injection via string-built queries/commands/HTML.
8. No violations of the project's learned-rules file.

## Gates before review

Before ANY reviewer round, the repo's cheap gates (typecheck/lint on
touched files — never full suites) must pass in the item's tree. Gate
failures bounce straight back for free; reviewer time is never spent on
code that does not compile.

## Isolation & merge

- Parallel items ALWAYS run in isolated git worktrees. A single item may
  use the main checkout only if `git status` there is clean.
- If verification needs `node_modules`/`.env*` in a worktree, symlink them
  from the main checkout; repo-documented worktree setup wins.
- The merge vehicle is a patch, not the worktree: after each round the
  implementer/fixer stages everything and writes
  `git add -A && git diff --cached --binary > <item-dir>/tree.patch`.
  On approval the orchestrator runs, from the MAIN checkout root:
  `git apply --3way <item-dir>/tree.patch`, then removes the worktree.
- The item directory always lives in the MAIN checkout
  (`<repo>/.claude/pipeline/<item-slug>/`, git-excluded) so artifacts
  survive worktree cleanup.

## Handoff files (filesystem message bus)

- `00-status.md` — orchestrator-owned resume state: `phase:` (planned|
  implementing|gates|review|revising|merged|blocked), `round:`, `tree:`,
  `verdicts so far:`, `fixer:` (sol|implementer), `next action:`.
- `01-task.md` — task, acceptance criteria, risk tier, relevant paths.
- `02-report.md` — implementer report. NEVER overwritten by the fixer.
- `03-review-r<N>.md` — reviewer output per round;
  `03b-review-r<N>.md` — second/substitute reviewer.
- `04-revision-r<N>.md` — delta report per fix round.
- `tree.patch` — current staged diff (merge vehicle).
- `codex-session.txt` — the FIXER's Codex session id. Reviewers must
  never resume or read it (independence).
- `sol-run-r<N>.log` / `sol-last-r<N>.txt` / `sol-fix-r<N>.log` /
  `sol-fix-last-r<N>.txt` — raw Codex transcripts; diagnostic only, never
  quoted wholesale into orchestrator context.

## Report formats

Implementer / fixer report (delta reports list only the round's changes):

```
TREE: /absolute/path/to/working/tree
FILES CHANGED:
- path/to/file — one-phrase reason
VERIFICATION:
- command run → result (or why nothing was runnable)
ASSUMPTIONS/RISKS:
- anything the reviewer should probe (or "none")
```

Reviewer finding, then a single VERDICT line last:

```
[SEVERITY] file.ts:123 — one-sentence defect + concrete failure scenario
```

## Delta reviews (rounds >1)

Verify the previous round's numbered fixes landed + review only the
revision's touched files + keep an UNSCOPED `git status` check. Never
re-litigate already-approved code. Delta rounds also confirm no fix
reached green by WEAKENING — deleted/loosened assertions, skipped tests,
widened types are BLOCKERs. Default effort drops one tier (ultra stays
for high-risk).

## Merge gate (orchestrator, after APPROVE on items with fix rounds)

Verdicts are claims. Before applying the patch: skim the fix delta's
test/contract hunks for weakening, and RE-RUN the artifact or tests end
to end yourself. Exit codes alone lie — a script can abort mid-walk with
an exit code that masquerades as the correct result. If the run output
contradicts the claims, that is your own BLOCKER: back to REVISE.

## Run log (telemetry)

At each item's close append ONE line to the project- or user-level
`run-log.md`:
`YYYY-MM-DD | repo | cast | item-slug | risk | rounds | unstick 0/1 | sub 0/1 | verdict`.
Cast comparison and learned-rule pruning argue from this file. Grep the
slice you need; never quote it wholesale.

## Learned rules

Keep an append-only `learned-rules.md` beside your skills or in the repo:
one imperative line per lesson (date + origin), distilled from finding
classes that recurred. Every role reads it; violating a rule is an
automatic MAJOR. Prune stale rules on the same pass. Start empty — it
fills from your own pipeline's history, not from anyone else's.
