# agent-skills

Agent skills for AI coding harnesses (Claude Code and compatible agents),
installable via [skills.sh](https://skills.sh/):

```bash
npx skills add Eldergenix/agent-skills
```

## Skills

| Skill | What it does |
|-------|--------------|
| [`cross-vendor-orchestrator`](skills/cross-vendor-orchestrator/SKILL.md) | Multi-agent coding pipeline with cross-vendor adversarial review: your main session orchestrates and plans, a Claude coder implements in an isolated git tree, OpenAI Codex (GPT-5.6 Sol) adversarially reviews AND applies fix rounds, and nothing merges until an independent APPROVE plus an orchestrator merge gate that re-runs the artifact end to end. |
| [`anthropic-orchestrator`](skills/anthropic-orchestrator/SKILL.md) | Single-vendor pipeline for Claude-only environments: tiered model routing (cheap coder on crisp briefs, strong coder on hard items), adversarial review, evidence-based finding TRIAGE before anything loops, and an orchestrator acceptance gate auditing criteria-vs-evidence before merge. No Codex dependency. |
| [`llm-wiki`](skills/llm-wiki/SKILL.md) | Maintain a personal knowledge base as an LLM Wiki (the Karpathy pattern): immutable raw sources, an LLM-owned wiki layer with provenance and contradiction discipline, ingest/query/lint operations, a runnable pre-commit integrity gate, and scheduled-automation patterns — human-readable agent memory that compounds. |
| [`any-to-design`](skills/any-to-design/SKILL.md) | Route approved URLs, HTML, public Figma JSON, images, and design files through a configured any-to-design MCP; extract CSS-backed design systems, compile agent-ready web/mobile/document artifacts, and bridge owned editable scenes to or from Figma with explicit local-vs-hosted safety and fidelity gates. |

Install only `any-to-design`:

```bash
npx skills add Eldergenix/agent-skills --skill any-to-design
```

## cross-vendor-orchestrator in 30 seconds

- **Why cross-vendor:** LLM failure profiles are model-specific — a
  reviewer from a different family doesn't share the author's blind
  spots. Every round-1 diff gets uncorrelated eyes.
- **Fail-closed by design:** gates run before any review, reviews never
  fall back to weaker models (unavailable → the orchestrator's own model
  substitutes; both sides down → the item blocks instead of degrading),
  and delta reviews explicitly hunt for fixes-by-weakening.
- **The merge gate is load-bearing:** verdicts are claims. The
  orchestrator re-runs the artifact end to end before applying the patch —
  in real use this has caught a BLOCKER that both the fixer's verification
  claims and a same-model delta review approved.
- **Learns from its own history:** recurring finding classes distill into
  a learned-rules file (starts empty; violating one is an automatic MAJOR
  in later rounds) and a one-line-per-item run log makes the pipeline's
  own performance measurable.

### Prerequisites

- A git repository and a subagent-capable harness (e.g. Claude Code).
- The [OpenAI Codex CLI](https://github.com/openai/codex) installed and
  authenticated (`codex login`). Default review/fix model is
  `gpt-5.6-sol`; override with `CODEX_MODEL`.

## License

MIT
