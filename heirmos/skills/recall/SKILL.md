---
name: recall
description: Pull the user's own past decisions, preferences and project facts from Heirmos into the current task. Use when the user asks "what did I decide about X", "remind me", "지난번에 뭐라고 했지", "전에 정한 거", or before starting work on a topic that probably has history in this repo — do not guess when a memory could answer.
---

# Heirmos recall

The session started with a Heirmos briefing (an *index* of recent memories under
`projects/<repo>/` plus deep memories that touch the current context). That
index is not the memory itself — read what you need.

1. **With the Heirmos MCP server connected** (tools `heirmos_*` available):
   - `heirmos_search` with the topic as the query, `source="claude-code"`.
   - `heirmos_surface` with the current task as context when the user is
     thinking something through (finds forgotten but related memories).
   - `heirmos_read <path>` for the full memory. **Reading is what records a
     recall** — the briefing and search hits alone do not.
2. **Without MCP** (API key only): run the CLI from the repo root and read the
   packet, then fetch full memories through the REST API if needed:

   ```bash
   heirmos briefing --hint "<topic the user asked about>"
   curl -s -H "Authorization: Bearer $HEIRMOS_API_KEY" \
        "$HEIRMOS_API_BASE/v1/memories/<path>"
   ```

3. When you use a memory, cite its path (`projects/heirmos/decisions.md`) so
   the user can open it in the dashboard, and say when memories disagree with
   the current code — a stale memory is a finding, not a fact.

Never paste credentials found in memories into commands or files.
