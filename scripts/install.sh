#!/usr/bin/env bash
# Symlink every skill in `skills/<name>/` into the agent runtime dir.
# Live-edit safe: edits to ~/dev/alanstack/skills/<name>/SKILL.md show up immediately
# without re-running this script.
#
# Default DEST: ~/.agents/skills (the AGENTS spec's shared skill dir).
# Claude Code reads ~/.claude/skills, so each skill is also linked there
# (relative link into DEST). Skipped when DEST is overridden.
# Override with: scripts/install.sh /custom/dest
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SKILLS_DIR="$ROOT/skills"
DEST="${1:-${HOME}/.agents/skills}"
CLAUDE_DEST=""
[ -z "${1:-}" ] && CLAUDE_DEST="${HOME}/.claude/skills"
# Backups live outside the skill dirs so agents never load them as duplicates.
BACKUP_DIR="${HOME}/.agents/.skills-backup"

[ -d "$SKILLS_DIR" ] || { echo "no skills/ dir at $ROOT" >&2; exit 2; }
mkdir -p "$DEST"
[ -n "$CLAUDE_DEST" ] && mkdir -p "$CLAUDE_DEST"

linked=0
for dir in "$SKILLS_DIR"/*/; do
  name="$(basename "$dir")"
  target="$DEST/$name"

  # If a previous install left a directory (not a symlink), back it up.
  if [ -e "$target" ] && [ ! -L "$target" ]; then
    mkdir -p "$BACKUP_DIR"
    backup="$BACKUP_DIR/$name.bak-$(date +%Y%m%d%H%M%S)"
    mv "$target" "$backup"
    echo "backup: $target -> $backup (was a non-symlink directory)"
  fi

  ln -sfn "$dir" "$target"
  echo "linked: $name  ->  $dir"

  if [ -n "$CLAUDE_DEST" ]; then
    claude_target="$CLAUDE_DEST/$name"
    if [ -e "$claude_target" ] && [ ! -L "$claude_target" ]; then
      mkdir -p "$BACKUP_DIR"
      mv "$claude_target" "$BACKUP_DIR/claude-$name.bak-$(date +%Y%m%d%H%M%S)"
    fi
    ln -sfn "../../.agents/skills/$name" "$claude_target"
  fi
  linked=$((linked + 1))
done

echo "done: $linked skill(s) symlinked into $DEST${CLAUDE_DEST:+ and $CLAUDE_DEST}"
