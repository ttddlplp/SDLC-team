#!/usr/bin/env bash
# Iteration Loop installer.
# Copies the iteration-loop skill, agents, and supporting docs into a target project.
#
# Usage:
#   ./install.sh [TARGET_DIR]
#
# TARGET_DIR defaults to the current working directory. The installer will:
#   - copy the skill into <TARGET>/.claude/skills/iteration-loop/
#   - copy the agents into <TARGET>/.claude/agents/
#   - copy the agent-guide docs into <TARGET>/docs/agent-guide/
#   - create empty <TARGET>/docs/iterations/{active,completed}/ directories
#   - copy the design context template into <TARGET>/docs/templates/ (if missing)
#
# Existing files are NOT overwritten unless --force is passed.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET="${1:-$(pwd)}"
FORCE="false"

for arg in "$@"; do
  if [[ "$arg" == "--force" || "$arg" == "-f" ]]; then
    FORCE="true"
  fi
done

if [[ ! -d "$TARGET" ]]; then
  echo "Error: target directory does not exist: $TARGET" >&2
  exit 1
fi

echo "Installing iteration-loop bundle into: $TARGET"

copy_file() {
  local src="$1"
  local dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [[ -e "$dst" && "$FORCE" != "true" ]]; then
    echo "  skip (exists): ${dst#$TARGET/}"
  else
    cp "$src" "$dst"
    echo "  wrote: ${dst#$TARGET/}"
  fi
}

copy_tree() {
  local src_dir="$1"
  local dst_dir="$2"
  mkdir -p "$dst_dir"
  while IFS= read -r -d '' file; do
    local rel="${file#$src_dir/}"
    copy_file "$file" "$dst_dir/$rel"
  done < <(find "$src_dir" -type f -print0)
}

# Skill
copy_tree "$SCRIPT_DIR/skills/iteration-loop" "$TARGET/.claude/skills/iteration-loop"

# Agents
copy_tree "$SCRIPT_DIR/agents" "$TARGET/.claude/agents"

# Agent guide docs
copy_tree "$SCRIPT_DIR/docs/agent-guide" "$TARGET/docs/agent-guide"

# Iteration plan directories (empty)
mkdir -p "$TARGET/docs/iterations/active" "$TARGET/docs/iterations/completed"
echo "  ensured: docs/iterations/active/"
echo "  ensured: docs/iterations/completed/"

# Design context template (only if no design-context.md exists yet at repo root)
if [[ -f "$TARGET/design-context.md" && "$FORCE" != "true" ]]; then
  echo "  skip (exists): design-context.md"
else
  mkdir -p "$TARGET/docs/templates"
  copy_file "$SCRIPT_DIR/templates/design-context.md" "$TARGET/docs/templates/design-context.md"
  echo "  note: copy docs/templates/design-context.md to design-context.md at the repo root and customise for your project."
fi

cat <<'EOF'

Installed. Next steps:

  1. Fill in the placeholder docs:
       - docs/agent-guide/architecture-rules.md  (your hard architectural constraints)
       - docs/agent-guide/conventions.md         (your lint/test/typecheck commands)
       - design-context.md                       (your design context — copy from docs/templates/design-context.md)

  2. Skim the agent prompts in .claude/agents/ for placeholder phrases like
     "the project's lint command", "your CI workflow names", "your apps" —
     replace them inline with your project's actual names where it would
     make the agents smarter.

  3. If you use a browser tool for visual QA / designer review, install
     `agent-browser` (or substitute your tool) and check the references
     in agents/qa.md and agents/designer.md.

  4. Wire in a CI-status command (the agents call `/verify-ci`) — either
     install a `verify-ci` skill or replace the references with your own.

EOF
