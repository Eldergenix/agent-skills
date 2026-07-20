#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
SKILL_FILE="$SKILL_DIR/SKILL.md"

test -s "$SKILL_FILE"
grep -Fqx 'name: any-to-design' "$SKILL_FILE"
grep -Fqx 'license: MIT' "$SKILL_FILE"
grep -Fq 'compatibility: >-' "$SKILL_FILE"
grep -Fq 'version: "1.0.0"' "$SKILL_FILE"
grep -Fq 'effects: external-network, credit-spend, local-file-write' "$SKILL_FILE"
grep -Fq '`design_api_status`' "$SKILL_FILE"
grep -Fq '`design_convert_file`' "$SKILL_FILE"
grep -Fq '`design_get_job`' "$SKILL_FILE"
grep -Fq '`design_html_to_scene`' "$SKILL_FILE"
grep -Fq '`design_extract_system`' "$SKILL_FILE"
grep -Fq '`design_capture_matrix`' "$SKILL_FILE"
grep -Fq '`design_compile_target`' "$SKILL_FILE"
grep -Fq '`design_convert_local`' "$SKILL_FILE"
grep -Fq '`design_get_local_job`' "$SKILL_FILE"
grep -Fq '`design_figma_json_to_html`' "$SKILL_FILE"
grep -Fq 'any-to-design.scene.v1' "$SKILL_FILE"
grep -Fq 'Do not use this skill to reverse engineer proprietary algorithms' "$SKILL_FILE"

if command -v rg >/dev/null 2>&1; then
  if rg -n 'TODO|TBD|PLACEHOLDER' "$SKILL_FILE"; then
    echo "skill validation failed: unfinished marker found" >&2
    exit 1
  fi
elif grep -En 'TODO|TBD|PLACEHOLDER' "$SKILL_FILE"; then
  echo "skill validation failed: unfinished marker found" >&2
  exit 1
fi

echo "any-to-design skill validation passed"
