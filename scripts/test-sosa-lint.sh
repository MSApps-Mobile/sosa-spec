#!/bin/bash
# Headless check of scripts/sosa-lint.sh: parses, passes a clean tree, fails a bad one.
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
LINT="$HERE/sosa-lint.sh"
FAIL=0
T="$(mktemp -d)"
trap 'rm -rf "$T"' EXIT

bash -n "$LINT" || { echo "FAIL: bash -n"; exit 1; }

# 1. the repo tree itself exits 0
bash "$LINT" --no-role-spec-required "$HERE/.." </dev/null >"$T/repo.out" 2>&1 \
  && echo "ok: repo tree exits 0" || { echo "FAIL: repo tree exited non-zero"; cat "$T/repo.out"; FAIL=1; }

# 2. a clean agent tree exits 0
mkdir -p "$T/clean"
printf '# Role\nTools: none. Requires human approval and escalation.\n' >"$T/clean/SKILL.md"
bash "$LINT" "$T/clean" </dev/null >"$T/clean.out" 2>&1 \
  && echo "ok: clean tree exits 0" || { echo "FAIL: clean tree exited non-zero"; cat "$T/clean.out"; FAIL=1; }

# 3. a known-bad tree (hardcoded secret, no role spec) exits non-zero
mkdir -p "$T/bad"
printf '{"api_key": "abcd1234efgh5678"}\n' >"$T/bad/config.json"
if bash "$LINT" "$T/bad" </dev/null >"$T/bad.out" 2>&1; then
  echo "FAIL: bad tree exited 0"; cat "$T/bad.out"; FAIL=1
else
  echo "ok: bad tree exits non-zero"
fi
exit "$FAIL"
