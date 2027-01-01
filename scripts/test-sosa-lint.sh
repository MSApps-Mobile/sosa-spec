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

# expect_fail NAME TEXT COMMAND...: the command exits 1 and prints TEXT.
expect_fail() {
  local name="$1" text="$2" rc=0; shift 2
  "$@" </dev/null >"$T/out" 2>&1 || rc=$?
  if [ "$rc" -eq 1 ] && grep -qF "$text" "$T/out"; then
    echo "ok: $name"
  else
    echo "FAIL: $name (exit $rc, wanted 1 with \"$text\")"; cat "$T/out"; FAIL=1
  fi
}
SECRET="Potential hardcoded secrets detected"

# 3. a secret is the ONLY thing wrong with each of these trees
bad() { # bad FOLDER FILE CONTENT
  mkdir -p "$T/$1"; cp "$T/clean/SKILL.md" "$T/$1/SKILL.md"; printf '%s\n' "$3" >"$T/$1/$2"
}
bad json config.json '{"api_key": "example-not-a-real-key"}'
bad yaml config.yml 'password: "abcd1234efgh5678"'
bad python config.py "api_key = 'abcd1234efgh5678'"
for k in json yaml python; do
  expect_fail "a secret in a $k file fails the lint" "$SECRET" bash "$LINT" "$T/$k"
done

# 4. a target the linter cannot read is a failure, never a pass
expect_fail "a missing folder fails" "not a readable folder" bash "$LINT" --no-role-spec-required "$T/does-not-exist"
expect_fail "a file as target fails" "not a readable folder" bash "$LINT" --no-role-spec-required "$T/clean/SKILL.md"
mkdir -p "$T/locked"; cp "$T/clean/SKILL.md" "$T/locked/"; printf '{}\n' >"$T/locked/config.json"; chmod 000 "$T/locked/config.json"
if [ -r "$T/locked/config.json" ]; then
  echo "skip: an unreadable file cannot be made here (running as root)"
else
  expect_fail "an unreadable file fails" "Could not read everything" bash "$LINT" "$T/locked"
fi
exit "$FAIL"
