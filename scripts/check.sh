#!/usr/bin/env bash
# Offline hygiene gates for twitter-dm-to-obsidian.
# No network, no local config, no ~/.config/.env dependency.
# Runs: syntax check, sanitization guardrail, tracked-binary allowlist, docs link check.
set -u

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$REPO_ROOT" || exit 1

fail=0

echo "== gate 1: userscript syntax =="
if ! node --check tweet-obsidian.user.js; then
  echo "FAIL: node --check" >&2
  fail=1
fi

echo "== gate 2: sanitization guardrail (no private paths / LAN IPs / credentials in tracked files) =="
READY_MEAT="$(git ls-files | tr '\n' ' ')"
hits=$(rg -n --no-messages \
  "/Users/[A-Za-z0-9_.-]+/" \
  "Dropbox/" \
  "192\.168\.(?!0\.0\.0/8\b)[0-9]+\.[0-9]+" \
  "10\.(?!0\.0\.0\.0/8\b)[0-9]+\.[0-9]+\.[0-9]+" \
  "BEGIN (RSA|EC|OPENSSH) PRIVATE KEY" \
  "ghp_[A-Za-z0-9]{30,}" \
  "sk-[A-Za-z0-9]{20,}" \
  "$READY_MEAT" 2>/dev/null)
if [ -n "$hits" ] && [ -n "$READY_MEAT" ]; then
  printf 'FAIL: sanitization hit:\n%s\n' "$hits" >&2
  fail=1
fi

echo "== gate 3: tracked binary allowlist =="
BIN_ARGS=(git ls-files '*.png' '*.jpg' '*.jpeg' '*.gif' '*.webp' '*.pdf' '*.zip' '*.dylib' '*.so' '*.jar' '*.ipa' '*.apk' '*.bin' '*.pt' '*.onnx')
tracked_bin="$( "${BIN_ARGS[@]}" )"
if [ -n "$tracked_bin" ]; then
  # allowed: visual assets under docs/assets (generated/synthetic only)
  unexpected="$(printf '%s\n' "$tracked_bin" | grep -v '^docs/assets/' || true)"
  if [ -n "$unexpected" ]; then
    printf 'FAIL: tracked binaries outside docs/assets:\n%s\n' "$unexpected" >&2
    fail=1
  fi
fi

echo "== gate 4: docs link check =="
# repo-relative markdown links must exist on disk
for f in $(git ls-files '*.md' '*.user.js'); do
  for target in $(rg -o '\]\(([a-zA-Z0-9._/-]+\.(md|js|png|svg))\)' "$f" | sed -E 's/^\]\(//; s/\)$//' | sort -u); do
    if [[ "$target" != http* ]] && [ ! -e "$target" ]; then
      echo "FAIL: broken link in $f -> $target" >&2
      fail=1
    fi
  done
done

if [ "$fail" -eq 0 ]; then
  echo "ALL GATES PASSED"
else
  echo "GATES FAILED" >&2
  exit 1
fi