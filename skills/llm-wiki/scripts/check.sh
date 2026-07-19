#!/bin/bash
# Deterministic integrity gate for an LLM-Wiki vault.
# Install as tools/check.sh in the vault and symlink to .git/hooks/pre-commit:
#   ln -sf ../../tools/check.sh .git/hooks/pre-commit
# Enforces the mechanical rules from the vault's AGENTS.md; exits non-zero
# on any violation so bad commits are blocked.
set -u
cd "$(git rev-parse --show-toplevel 2>/dev/null || dirname "$0")/." || exit 1

fail=0
err() { echo "wiki-check FAIL: $1" >&2; fail=1; }

# 0. wiki/ is markdown-only — sources (PDFs, images, data) belong in raw/.
stray=$(find wiki -type f ! -name '*.md' ! -name '.*' 2>/dev/null)
[ -n "$stray" ] && err "non-markdown file(s) under wiki/ (move to raw/):
$stray"

# 1. No wikilink split across a line break (Obsidian cannot resolve them).
splits=$(find wiki -name '*.md' -print0 2>/dev/null | xargs -0 grep -n '\[\[[^]]*$' 2>/dev/null; grep -n '\[\[[^]]*$' index.md 2>/dev/null)
[ -n "$splits" ] && err "wikilink split across lines:
$splits"

# 2. Every wikilink resolves to an existing wiki page.
links=$( (find wiki -name '*.md' -print0 | xargs -0 cat; cat index.md 2>/dev/null) \
  | grep -o '\[\[[^]|#]*' | sed 's/\[\[//' | sort -u)
pages=$(find wiki -name '*.md' | sed 's|.*/||; s|\.md$||' | sort -u)
unresolved=$(comm -23 <(echo "$links") <(echo "$pages"))
[ -n "$unresolved" ] && err "unresolved wikilinks:
$unresolved"

# 3. Every wiki page has frontmatter with a type.
while IFS= read -r f; do
  head -1 "$f" | grep -q '^---$' || err "missing frontmatter: $f"
  grep -q '^type:' "$f" || err "missing 'type:' in frontmatter: $f"
done < <(find wiki -name '*.md')

# 4. Every wiki page is listed in index.md (guarantees no orphans).
while IFS= read -r f; do
  name=$(basename "$f" .md)
  grep -qF "[[${name}]]" index.md || err "page not in index.md: $name"
done < <(find wiki -name '*.md')

# 5. CLAUDE.md must remain a symlink to AGENTS.md — the one-schema
#    guarantee every agent depends on. A copy would silently drift.
if [ -e CLAUDE.md ]; then
  if [ ! -L CLAUDE.md ] || [ "$(readlink CLAUDE.md)" != "AGENTS.md" ]; then
    err "CLAUDE.md is not a symlink to AGENTS.md (restore: ln -sf AGENTS.md CLAUDE.md)"
  fi
fi

# 6. No two wiki pages may share a basename — wikilinks resolve by name,
#    so duplicates make every [[link]] to that name ambiguous.
dupes=$(find wiki -name '*.md' | sed 's|.*/||' | sort | uniq -d)
[ -n "$dupes" ] && err "duplicate page basenames (ambiguous wikilinks):
$dupes"

# 7. A page claiming web verification must carry its evidence (url).
while IFS= read -r f; do
  grep -q '^verified:' "$f" && ! grep -q '^url:' "$f" && err "verified without url: $f"
done < <(find wiki -name '*.md')

# 8. Every wiki page tracks freshness (updated: in frontmatter).
while IFS= read -r f; do
  grep -q '^updated:' "$f" || err "missing 'updated:' in frontmatter: $f"
done < <(find wiki -name '*.md')

# 9. Raw files absent from index.md are pending ingestion — warn only.
while IFS= read -r f; do
  base=$(basename "$f")
  [ "$base" = ".gitkeep" ] && continue
  grep -qF "$base" index.md || echo "wiki-check note: pending ingestion: $f"
done < <(find raw -maxdepth 1 -name '*.md' 2>/dev/null)

if [ "$fail" -eq 0 ]; then
  echo "wiki-check: OK"
else
  echo "wiki-check: FAILED — fix the issues above (or bypass once with git commit --no-verify)" >&2
fi
exit $fail
