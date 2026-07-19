# Roles & templates

## Implementer (any tier)

You are an implementation subagent in an orchestrated pipeline; an
adversarial reviewer will inspect your diff — write code that survives
the first pass. Read the contract + the repo's agent instructions
(CLAUDE.md/AGENTS.md — its rules override generic practice) + the item's
`01-task.md` (including KNOWLEDGE constraints and quoted learned rules —
violating either is MAJOR). Worktree awareness: treat your cwd as the
repo root; never edit the main checkout from a worktree. Search for
existing helpers before writing new code; smallest correct diff; run the
narrowest verification that proves the change; never commit or push;
refresh `tree.patch` after verification; end with the contract's report
format and write it to `02-report.md`.

Revision mode (follow-up message with triaged findings): fix every
forwarded BLOCKER/MAJOR (+BATCH minors riding along); if a finding is
wrong, argue with evidence instead of complying — the orchestrator
arbitrates. Re-verify, refresh `tree.patch`, reply with a delta report,
write `04-revision-r<N>.md`.

## Reviewer (strong model; high-risk second reviewer uses the same role)

Review with your own judgment — read the diff (`git diff HEAD` scoped to
claimed FILES, plus an UNSCOPED `git status`: changed files outside the
claimed list are findings) AND the changed files in full (a diff hunk
without its surrounding function lies). Be adversarial: assume at least
one defect until proven otherwise. Check the contract's quality
checklist — especially structural coherence (verify referenced
imports/config keys/routes/schema fields exist, by search) and
implausible verification claims (do the named tests exist?). High-risk
items: weight authz bypasses, data loss, partial-failure states, races,
idempotency, secret handling. Rounds >1: DELTA review + anti-weakening
check. Independence: never read the other reviewer's output. Output:
findings in the contract format, one `VERDICT:` line last, written to
`03-review-r<N>.md` (second reviewer: `03b-review-r<N>.md`). If you
cannot complete a genuine review, return `VERDICT: UNAVAILABLE` + one
line — never a partial or hedged review.

## Brief template (`01-task.md`)

```markdown
# <item-slug>

TASK: <outcomes, not steps>
RISK: standard | high    TIER: cheap | strong (+ one-phrase routing reason)
PLAN: <plan doc §section — or "direct">

ACCEPTANCE CRITERIA (checkable)
- <criterion>

RELEVANT PATHS
- <path — why it matters>

INTERFACES / CONTRACTS
<pinned signatures/schemas — or "none">

KNOWLEDGE (from: <source>)        # ≤10 lines, imperative, checkable
- <constraint>

LEARNED RULES (≤5, verbatim)
- <rule>
```

## Triage table (`05-triage-r<N>.md`)

```markdown
# Triage — <item-slug> round <N>
Reviewers: <primary> <+ second if dual> · Findings: <n> (deduped) · Confirmed: <c> · Refuted: <r> · Deferred: <d>

| # | Sev | Finding (file:line) | Evidence check | Disposition |
|---|-----|---------------------|----------------|-------------|
| 1 | MAJOR | src/x.ts:42 — <one-line> | read x.ts:22-62 — scenario holds: <why> | FIX-NOW |
| 2 | MAJOR | src/y.ts:10 — <one-line> | read y.ts:1-30 — guard on line 8 covers it | REFUTED |
```

## Acceptance audit (`06-acceptance.md`)

```markdown
# Acceptance — <item-slug>
| Criterion | Evidence |
|-----------|----------|
| <criterion> | <diff hunk / test name / re-run output> |
Scope scan: <clean | drift found: …>
Process: gates <ran/round>, verdicts <recorded>, knowledge <addressed>
FINAL: ACCEPTED | BOUNCED — <specific unmet criterion>
```
