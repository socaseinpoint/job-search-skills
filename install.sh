#!/usr/bin/env bash
set -e

SKILLS_DIR="$HOME/.claude/skills"
TRACKING="$HOME/.claude/job_search.md"

echo "Installing job-search-skills..."

mkdir -p "$SKILLS_DIR/job-find"
mkdir -p "$SKILLS_DIR/job-apply"
mkdir -p "$SKILLS_DIR/job-cv/history"

cp skills/job-find/SKILL.md  "$SKILLS_DIR/job-find/SKILL.md"
cp skills/job-apply/SKILL.md "$SKILLS_DIR/job-apply/SKILL.md"
cp skills/job-cv/SKILL.md    "$SKILLS_DIR/job-cv/SKILL.md"

if [ ! -f "$TRACKING" ]; then
  cp job_search_template.md "$TRACKING"
  echo "  Created $TRACKING"
else
  echo "  $TRACKING already exists — skipped"
fi

echo ""
echo "Done. Skills installed to $SKILLS_DIR"
echo ""
echo "Next steps:"
echo "  1. Edit $SKILLS_DIR/job-cv/SKILL.md  — fill in 'Who You Are'"
echo "  2. Edit $SKILLS_DIR/job-find/SKILL.md — add your source IDs"
echo "  3. Drop your CV HTML into $SKILLS_DIR/job-cv/history/YYYY-MM-DD_base.html"
echo "  4. In Claude Code: /job:find"
