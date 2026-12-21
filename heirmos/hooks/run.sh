#!/usr/bin/env bash
# Heirmos hook wrapper — resolves the `heirmos` CLI and forwards the hook payload
# (JSON on stdin) untouched. Never blocks or fails the session: no CLI on PATH,
# no importable package ⇒ exit 0 with no output (guardrail ③ — a memory tool
# must never break a coding session). The CLI itself exits 0 on a missing
# HEIRMOS_API_KEY / network failure for the same reason.
#
# Resolution order:
#   1. `heirmos` on PATH   (uv tool install / pipx install heirmos)
#   2. `python -P -m heirmos_cli` via python3 / python / py (dev checkout, pip -e)
#
# -P (Python 3.11+, which the CLI needs anyway) keeps the current directory off the
# import path: the hook runs in the root of whatever repository is open, and code
# lying there must not run with the user's API key.
#
# The exit status is always 0, whatever the CLI returned. After `Stop`, 2 means
# "do not stop, keep going" — and 2 is what an older CLI exits with when it is
# handed an option it does not know.
set -u

quiet=
case " $* " in
  *" --incremental "*)
    # Runs after every answer and is off by default: settle that without starting
    # Python. The CLI checks again, with the session's own directory.
    quiet=1
    if [ -z "${HEIRMOS_INCREMENTAL:-}" ] &&
      ! git config --get heirmos.incremental >/dev/null 2>&1; then
      cat >/dev/null 2>&1 || true
      exit 0
    fi
    ;;
esac

run() {
  if [ -n "$quiet" ]; then
    "$@" >/dev/null 2>&1
  else
    "$@"
  fi
  exit 0
}

if command -v heirmos >/dev/null 2>&1; then
  run heirmos "$@"
fi

for py in python3 python py; do
  if command -v "$py" >/dev/null 2>&1 && "$py" -P -c "import heirmos_cli" >/dev/null 2>&1; then
    run "$py" -P -m heirmos_cli "$@"
  fi
done

# Consume stdin so the harness never sees a broken pipe, then stay silent.
cat >/dev/null 2>&1 || true
exit 0
