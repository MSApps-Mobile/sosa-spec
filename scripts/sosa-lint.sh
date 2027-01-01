#!/bin/bash
# SOSA Compliance Linter
# Usage: ./scripts/sosa-lint.sh [--no-role-spec-required] [/path/to/agent-or-plugin]
#
# --no-role-spec-required  report missing role spec files as a warning, not an
#                          error. For linting a spec/docs repo (like this one),
#                          which has no SKILL.md of its own. Runs headless: no
#                          TTY, no prompt.

set -e
ROLE_SPEC_REQUIRED=1
if [ "${1:-}" = "--no-role-spec-required" ]; then
  ROLE_SPEC_REQUIRED=0
  shift
fi
TARGET="${1:-.}"
ERRORS=0
WARNINGS=0

# A linter that cannot read its target has checked nothing, so it must not pass.
if [ ! -d "$TARGET" ] || [ ! -r "$TARGET" ] || [ ! -x "$TARGET" ]; then
  echo "❌ FAILED — target is not a readable folder: $TARGET"
  exit 1
fi

# search <grep arguments>: 0 = found, 1 = not found. A grep that could not read
# something (exit 2 or more) counts as an error instead of as "not found".
# No -q: with it, grep reports a match and hides the file it could not read.
search() {
  local rc=0
  grep "$@" >/dev/null || rc=$?
  if [ "$rc" -ge 2 ]; then
    echo "  ❌ Could not read everything under the target (grep exit $rc)"
    ERRORS=$((ERRORS + 1))
  fi
  return "$rc"
}

echo "🔍 SOSA Compliance Lint — $(date)"
echo "Target: $TARGET"
echo "---"

# Pillar 1: Supervised — check for approval/escalation patterns
echo ""
echo "📋 Pillar 1: Supervised"
if search -r "approval\|escalat\|human.*confirm\|trust.*gradient" "$TARGET"; then
  echo "  ✅ Supervision patterns found"
else
  echo "  ⚠️  No supervision/approval patterns detected"
  WARNINGS=$((WARNINGS + 1))
fi

# Pillar 2: Orchestrated — check for bloated descriptions
echo ""
echo "📋 Pillar 2: Orchestrated"
SKILL_FILES=$(find "$TARGET" -name "SKILL.md" -o -name "role-spec.*" -o -name "agent-spec.*" 2>/dev/null | wc -l)
if [ "$SKILL_FILES" -gt 0 ]; then
  echo "  ✅ Found $SKILL_FILES role spec file(s)"
elif [ "$ROLE_SPEC_REQUIRED" -eq 0 ]; then
  echo "  ⚠️  No role spec files found (SKILL.md, role-spec.*, agent-spec.*) — not required for this target"
  WARNINGS=$((WARNINGS + 1))
else
  echo "  ❌ No role spec files found (SKILL.md, role-spec.*, agent-spec.*)"
  ERRORS=$((ERRORS + 1))
fi

for f in $(find "$TARGET" -name "SKILL.md" -o -name "*.md" 2>/dev/null); do
  WC=$(wc -w < "$f" 2>/dev/null || echo 0)
  if [ "$WC" -gt 3000 ]; then
    echo "  ⚠️  $f is $WC words (>3000) — consider trimming"
    WARNINGS=$((WARNINGS + 1))
  fi
done

# Pillar 3: Secured — check for hardcoded secrets
echo ""
echo "📋 Pillar 3: Secured"
if search -rE "(api[_-]?key|password|secret|token)['\"]?[[:space:]]*[:=][[:space:]]*['\"][^'\"]{8,}" "$TARGET" --include="*.py" --include="*.js" --include="*.ts" --include="*.json" --include="*.yml" --include="*.yaml"; then
  echo "  ❌ Potential hardcoded secrets detected!"
  ERRORS=$((ERRORS + 1))
else
  echo "  ✅ No hardcoded secrets found"
fi

# Pillar 4: Accountable — check that what the agent can do is declared
echo ""
echo "📋 Pillar 4: Accountable"
if search -r "tools\|tool.*manifest\|capability" "$TARGET"; then
  echo "  ✅ Tool/capability declarations found"
else
  echo "  ⚠️  No tool manifest or capability declarations detected"
  WARNINGS=$((WARNINGS + 1))
fi

# Summary
echo ""
echo "---"
echo "SOSA Lint Results:"
echo "  Errors:   $ERRORS"
echo "  Warnings: $WARNINGS"

if [ "$ERRORS" -gt 0 ]; then
  echo "  ❌ FAILED — fix errors before merging"
  exit 1
else
  echo "  ✅ PASSED"
  exit 0
fi
