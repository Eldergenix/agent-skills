# Operations (full procedures)

All three end with the atomic triplet: `index.md` updated if pages
changed → one `log.md` entry appended → `git add -A && git commit`.
Commit messages: `wiki: ingest <title>` / `wiki: query <question>` /
`wiki: lint <date>` / `meta: <change>`.

## Ingest — `<url | file path | pasted text>`

1. Read the vault's `AGENTS.md` and the recent log tail
   (`grep "^## \[" log.md | tail -5`). Run `git status`; reconcile a
   dirty tree before writing.
2. Get the source into `raw/`: fetch a URL and convert to markdown, copy
   a file in, or save pasted text as a dated markdown file. Never modify
   or rename anything already in `raw/`.
3. Read it fully. Briefly discuss key takeaways with the human when they
   are present; proceed autonomously in batch/background runs.
4. Write `wiki/sources/<Title>.md` — a faithful summary: what it is, key
   claims, notable data, and what it changes about the wiki's picture.
   Exception: when the source is the abstract/metadata of an artifact
   that already has an entity page, the entity page doubles as the source
   page — add `origin:` to its frontmatter and a "From the source"
   section instead of a near-duplicate page.
5. Update or create the entity/concept pages the source touches
   (typically 3–15). Cross-link BOTH directions. Flag contradictions
   visibly; mark unverifiable claims `(unverified)`.
6. Triplet + commit. Report: pages created/updated, contradictions
   flagged, follow-up sources worth pursuing.

## Query — `<question>`

1. Read `AGENTS.md`, then `index.md`. Open only the pages the index
   suggests are relevant — do NOT bulk-read `raw/`; the wiki layer exists
   so you don't have to.
2. Drill into raw sources only when the wiki lacks the needed detail.
3. Answer with citations: wikilinks to the pages used, plus raw
   filenames where it matters.
4. If the answer is durable — a comparison, an analysis, a discovered
   connection — offer to file it in `wiki/notes/`. Filed answers get the
   full triplet (log op: `query | <question>`).

## Lint — `[optional focus]`

Run when asked, or roughly every ~10 ingests. Check:

- contradictions between pages; stale claims superseded by newer sources
- orphan pages (no inbound links) and unresolved links worth creating
- `raw/` files missing from `index.md` (pending ingestion)
- index entries pointing at missing files; frontmatter drift
- concepts mentioned across ≥2 sources that lack their own page
- `(unverified)` claims that could now be checked (web search allowed)

Fix mechanical issues directly; report judgment calls to the human with
a recommendation each. Track unsettled findings in the
`[[Open Questions]]` note rather than losing them in chat history. Log
as `lint | <summary>`.

## index.md contract

Organized by category (Sources / Entities / Concepts / Notes / Guides).
One line per page: `- [[Page Name]] — one-line summary` (source lines
also carry the raw filename). The index is the retrieval layer — keep
summaries specific enough that a reader can pick the right page from the
line alone.

## log.md contract

Append-only; never rewrite history.

```markdown
## [YYYY-MM-DD HH:MM] <op> | <title>
One to three lines: what was done, pages touched.
```
