#!/usr/bin/env bash
# Heirmos hook wrapper — resolves the `heirmos` CLI and forwards the hook payload
# (JSON on stdin) untouched. Never blocks or fails the session: no CLI on PATH,
# no importable package ⇒ exit 0 with no output (guardrail ③ — a memory tool
# must never break a coding session). The CLI itself exits 0 on a missing
# HEIRMOS_API_KEY / network failure for the same reason.
#
# Resolution order:
#   1. `heirmos` on PATH   (uv tool install / pipx install heirmos)
#   2. `python -m heirmos_cli` via python3 / python / py (dev checkout, pip -e)
set -u

if command -v heirmos >/dev/null 2>&1; then
  exec heirmos "$@"
fi

for py in python3 python py; do
  if command -v "$py" >/dev/null 2>&1 && "$py" -c "import heirmos_cli" >/dev/null 2>&1; then
    exec "$py" -m heirmos_cli "$@"
  fi
done

# Consume stdin so the harness never sees a broken pipe, then stay silent.
cat >/dev/null 2>&1 || true
exit 0
