# Heirmos for Claude Code

Your memory, in every session — automatically.

- **Session start**: a briefing from your own Heirmos memory is injected as
  context — the recent memories under `projects/<repo>/` plus deep, half-forgotten
  memories that touch what you are about to do.
- **Before compaction / at session end**: the human-readable part of the
  conversation (your prompts + Claude's prose — never tool output, file contents
  or thinking) is redacted for credentials, chunked and sent to Heirmos, where the
  extraction engine keeps only durable facts, decisions and preferences.
- **Cross-agent**: the same memory serves Codex (`AGENTS.md` + MCP), Claude.ai
  and ChatGPT (MCP connectors). A decision made in Claude Code is there when
  Codex opens the repo tomorrow.

Nothing here ever blocks a session: no CLI, no key, no network ⇒ the hooks exit
silently.

## Install (3 steps)

> **Or let your agent do it.** In Claude Code or Codex, say: *"Read
> https://raw.githubusercontent.com/team-pneumora/pneumora-plugins/main/heirmos/INSTALL_FOR_AGENTS.md
> and install Heirmos for me."* The agent runs every step below and keeps your
> key out of the chat.

1. **CLI** — the plugin drives the `heirmos` command:

   ```bash
   uv tool install heirmos-cli    # or: pipx install heirmos-cli
   heirmos --version
   ```

2. **API key** — sign in at <https://dashboard.heirmos.com/login>, open
   **/account → API 키**, mint a key named e.g. `claude-code`, and export it:

   ```bash
   export HEIRMOS_API_KEY="hk_..."          # ~/.bashrc / ~/.zshrc
   # PowerShell: [Environment]::SetEnvironmentVariable("HEIRMOS_API_KEY","hk_...","User")
   ```

3. **Plugin** — from the Pneumora marketplace:

   ```
   /plugin marketplace add team-pneumora/pneumora-plugins
   /plugin install heirmos@pneumora-plugins
   ```

   then `/reload-plugins` (or restart Claude Code).

Start a new session — the first line of context is your briefing. `heirmos whoami`
confirms the account.

## What the hooks do

| Event | Command | Notes |
|---|---|---|
| `SessionStart` | `heirmos briefing --from-hook` | stdout is added to Claude's context (≤ ~1 500 tokens) |
| `PreCompact` | `heirmos capture --from-hook --detach` | spawns a background worker and returns immediately |
| `SessionEnd` | `heirmos capture --from-hook --detach` | same worker; SessionEnd has a 1.5 s hook budget, hence `--detach` |

Capture only sends turns newer than the last successful capture for that session
(state file under `~/.heirmos/state/`, or `$CLAUDE_PLUGIN_DATA/state` inside the
plugin runtime). Logs: `<state dir>/capture.log`.

## Skills

- `/heirmos:recall` — pull relevant memories into the current task (MCP tools if
  connected, otherwise the CLI briefing).
- `/heirmos:remember` — save a decision or preference right now (MCP
  `heirmos_write`; without MCP the session is captured automatically).

## MCP tools (bundled)

The plugin also registers the Heirmos MCP server (`.mcp.json`), authenticated
with the same `HEIRMOS_API_KEY` — no separate `claude mcp add`, no OAuth. The
in-conversation tools (`heirmos_search`, `heirmos_read`, `heirmos_write`, …)
appear after `/reload-plugins`; `/mcp` shows the connection. Without the key the
server simply fails to connect (hooks still exit silently). If you had already
added `heirmos` by hand with `claude mcp add`, you may remove that entry.

Without MCP, `heirmos read <path>` prints one memory in full (and, like
`heirmos_read`, records the recall).

## Privacy

- Only **your prompts and Claude's prose** leave the machine — tool calls, tool
  results, file contents and thinking blocks are dropped before anything is sent.
- Credential-shaped strings (`sk-…`, `hk_…`, AWS/GitHub/Slack/Google keys, JWTs,
  bearer values, URL passwords, `password: …`, Korean phone / RRN / card numbers)
  are redacted client-side. Heirmos' own privacy scoring grades the rest.
- The briefing never records a "recall" — only reading a memory does.

## Environment

| Variable | Default | Purpose |
|---|---|---|
| `HEIRMOS_API_KEY` | — | required; missing ⇒ hooks do nothing |
| `HEIRMOS_API_BASE` | `https://api.heirmos.com` | self-hosted: your API URL |
| `HEIRMOS_SOURCE` | `claude-code` | client label (`Memory.source` / recall source) |
| `HEIRMOS_STATE_DIR` | `~/.heirmos/state` | capture offsets + `capture.log` |

## Troubleshooting

- No briefing? `heirmos whoami` — a key/network problem prints one line; a
  missing CLI means the wrapper found neither `heirmos` nor `python -m heirmos_cli`.
- Capture not arriving? Check `<state dir>/capture.log`; a failed chunk leaves
  the offset at the last success and the next session end retries the rest.
- Wrong project? The prefix comes from the git remote name (`projects/<repo>/`);
  override with `heirmos briefing --prefix projects/<name>/`.
