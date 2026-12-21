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

### Did it actually become a memory? (CLI 0.4.1+)

A capture can reach the server and still produce nothing — the conversation held
nothing durable, it was already stored, or extraction failed. `heirmos status`
tells these apart:

```bash
heirmos status            # recent captures, newest first
heirmos status --retry    # settle anything still owed, now
heirmos status --json     # for scripts
```

Each line is a one-sentence description (in Korean); `--json` carries the same
verdict as a `state` value:

| `state` | Meaning |
|---|---|
| `stored` | new memories were created |
| `review` | created, but waiting for you in the dashboard (low confidence or a conflict) |
| `duplicate` · `nothing_new` | received and processed; nothing to add |
| `processing` | received; extraction still running |
| `extract_failed` | the server has the text and will re-run it — nothing is re-sent |
| `send_failed` | never reached the server; re-sent from the transcript (up to 5 tries, 14 days), then `send_abandoned` |
| `below_min` | too short and no decision in it — not sent |

`heirmos status` works from any terminal: it reads the receipts this plugin's
hooks keep under Claude Code's plugin data directory as well as
`~/.heirmos/state`. (0.4.0 read only the latter and listed nothing here —
`uv tool upgrade heirmos-cli`.)

Recovery is automatic and bounded: each capture run settles at most two unsent
captures and two failed extractions, and a failed extraction is retried
server-side three times (30 min, 4 h, 24 h apart). The same list — minus
anything that never reached the server — is on the dashboard under
**/account → Recent auto-captures**.

Short sessions: a span under 200 characters is sent only when *your* turn states
a decision or a preference ("let's go with Postgres", "always answer in Korean"),
or approves one Claude just proposed. `heirmos capture --no-short-signals` goes
back to the plain length threshold.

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
| `HEIRMOS_STATE_DIR` | `~/.heirmos/state` | capture offsets, capture receipts + `capture.log` |
| `HEIRMOS_PROJECT` | — | name this checkout's project yourself (see *Projects*) |
| `HEIRMOS_BRIEFING_SCOPE` | `shared` | `project` · `shared` (this project + your general memories) · `all` |

## Projects (CLI 0.4+)

A project is identified by its **git remote**, not just its folder name:
`git@github.com:alpha/billing.git` and `https://github.com/alpha/billing` are the
same project on every machine; `alpha/billing` and `beta/billing` are two
projects and get two folders (`Projects/billing/`, `Projects/billing-beta/`).
The name you see stays the repository name.

- No remote ⇒ the folder name is the identity, as before. Linked worktrees share
  the main checkout's project.
- To split a worktree or a remoteless copy into its own project:
  `git config --worktree heirmos.project <name>` (or `HEIRMOS_PROJECT=<name>`).
- The session briefing shows this project's memories plus your general ones
  (preferences, knowledge). `heirmos briefing --scope all` brings other
  projects' memories back into it; `--scope project` drops the general ones.
- Nothing already stored is moved or merged. A folder that existed before 0.4
  is kept by the first repository that captures into it.

## Troubleshooting

- No briefing? `heirmos whoami` — a key/network problem prints one line; a
  missing CLI means the wrapper found neither `heirmos` nor `python -m heirmos_cli`.
- Capture not arriving? `heirmos status` shows where it stopped (not sent /
  received / extraction failed); details are in `<state dir>/capture.log`. A
  failed send leaves the offset at the last success and is retried later.
- Wrong project? See *Projects* above — `git config heirmos.project <name>`
  renames it; `heirmos briefing --prefix projects/<name>/` overrides one run.
