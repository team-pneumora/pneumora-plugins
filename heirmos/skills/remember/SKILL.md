---
name: remember
description: Save a durable fact, decision, preference or method to Heirmos right now. Use when the user says "remember this", "기억해줘", "저장해줘", "이건 기록해 둬", or when a decision is made mid-session that future sessions (and other agents) must know. Session transcripts are also captured automatically at compaction and session end; this skill is for explicit, immediate saves.
---

# Heirmos remember

Heirmos keeps **permanent** facts, preferences, methods and project state —
not this week's to-do list or a one-off debugging note (SPEC §6.4 storage
policy). One topic = one path, depth ≥ 2, e.g. `projects/<repo>/decisions.md`.

1. **With the Heirmos MCP server connected**: check `heirmos_schema` and
   `heirmos_search` for an existing topic first (update it with
   `heirmos_update` rather than creating a duplicate), then `heirmos_write`
   with `source="claude-code"`. Write the fact as a statement with its reason
   ("브리핑 엔드포인트는 30/min — LLM 이 없어 graph 급으로 판단").
2. **Without MCP**: say that the conversation will be captured automatically
   at compaction / session end by the Heirmos plugin (the extraction engine
   keeps only durable statements), and offer the MCP connection for
   immediate saves:

   ```bash
   claude mcp add --transport http heirmos https://mcp.heirmos.com/mcp
   ```

Never store passwords, card numbers, tokens or third-party private data
(SPEC §7) — the capture path redacts credential-shaped strings, but an
explicit save is your responsibility.
