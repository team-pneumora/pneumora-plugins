#!/usr/bin/env bash
# session-end.sh — 세션 종료 시 HANDOFF.md 가 그 뒤의 코드 변경을 반영하지 않았으면 한 줄 경고 (SessionEnd hook)
#
# stdin : SessionEnd JSON ({"reason":"clear|resume|logout|prompt_input_exit|other","cwd":"...", ...})
# 출력  : 경고가 필요할 때만 stderr 한 줄 + exit 2 (SessionEnd 는 차단 불가 — 사용자에게 보여주기만 한다)
#
# 판정 — docs/handoff/HANDOFF.md 보다 GRACE 초 이상 새로운 코드 변경이 있는가:
#   1) docs/ 밖을 건드린 마지막 커밋이 HANDOFF 보다 새롭고, 그 커밋에 HANDOFF.md 가 포함되지 않음
#   2) docs/ 밖의 미커밋 변경 파일 중 HANDOFF 보다 새로 수정된 것이 있음
# 핸드오프 체계를 쓰지 않는 프로젝트(HANDOFF.md 없음)나 git 밖에서는 조용히 exit 0.
set -u

INPUT="$(cat)"
GRACE="${HANDOFF_NUDGE_GRACE:-120}"   # 핸드오프 직후의 커밋·정리는 같은 작업으로 본다

ROOT="${CLAUDE_PROJECT_DIR:-}"
if [ -z "$ROOT" ]; then
  PY="$(command -v python3 || command -v python || true)"
  if [ -n "$PY" ]; then
    ROOT="$(printf '%s' "$INPUT" | "$PY" -I -c 'import json,sys; print(json.load(sys.stdin).get("cwd",""))' 2>/dev/null || true)"
  fi
fi
[ -n "$ROOT" ] || exit 0

HANDOFF="$ROOT/docs/handoff/HANDOFF.md"
[ -f "$HANDOFF" ] || exit 0
cd "$ROOT" 2>/dev/null || exit 0
TOP="$(git rev-parse --show-toplevel 2>/dev/null || true)"
[ -n "$TOP" ] || exit 0
cd "$TOP" 2>/dev/null || exit 0

mtime() { stat -c %Y "$1" 2>/dev/null || stat -f %m "$1" 2>/dev/null || echo 0; }
H="$(mtime "$HANDOFF")"
[ "$H" -gt 0 ] 2>/dev/null || exit 0
LIMIT=$((H + GRACE))
EXCLUDE=':(exclude,glob)**/docs/**'

# 1) 마지막 코드 커밋 (docs/ 제외)
NEWER_COMMIT=""
LAST="$(git log -1 --format='%H %ct' -- . "$EXCLUDE" 2>/dev/null || true)"
if [ -n "$LAST" ]; then
  SHA="${LAST%% *}"; CT="${LAST##* }"
  if [ "$CT" -gt "$LIMIT" ] 2>/dev/null \
     && ! git show --name-only --format= "$SHA" 2>/dev/null | grep -q 'docs/handoff/HANDOFF\.md$'; then
    NEWER_COMMIT="$(git log -1 --format='%h (%cs)' "$SHA" 2>/dev/null)"
  fi
fi

# 2) 미커밋 변경 (docs/ 제외) 중 HANDOFF 보다 새로운 파일 수 — porcelain 경로는 레포 루트 기준
NEWER_FILES=0
while IFS= read -r line; do
  [ -z "$line" ] && continue
  p="${line:3}"; p="${p##* -> }"; p="${p#\"}"; p="${p%\"}"
  [ -f "$p" ] || continue
  m="$(mtime "$p")"
  [ "$m" -gt "$LIMIT" ] 2>/dev/null && NEWER_FILES=$((NEWER_FILES + 1))
done <<EOF
$(git status --porcelain -uall -- . "$EXCLUDE" 2>/dev/null | head -200)
EOF

[ -n "$NEWER_COMMIT" ] || [ "$NEWER_FILES" -gt 0 ] || exit 0

HDATE="$(date -d "@$H" '+%m-%d %H:%M' 2>/dev/null || date -r "$H" '+%m-%d %H:%M' 2>/dev/null || echo "$H")"
WHAT=""
[ -n "$NEWER_COMMIT" ] && WHAT="커밋 $NEWER_COMMIT"
if [ "$NEWER_FILES" -gt 0 ]; then
  [ -n "$WHAT" ] && WHAT="$WHAT · "
  WHAT="${WHAT}미커밋 변경 ${NEWER_FILES}개"
fi
echo "[handoff] docs/handoff/HANDOFF.md (${HDATE}) 가 그 뒤의 코드 변경(${WHAT})을 반영하지 않았습니다 — 다음 세션에서 \"작업 기록하고 세션 종료\" 로 갱신하세요." >&2
exit 2
