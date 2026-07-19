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
