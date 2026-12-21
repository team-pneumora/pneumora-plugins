# Installing Heirmos for your user (instructions for AI coding agents)

> If you are a person: open your coding agent (Claude Code or Codex) in a
> repository you work on every day and say "Read this file and install Heirmos
> for me", together with this file's address.

You are an AI coding agent and your user asked you to install Heirmos: a cloud
memory shared by their coding agents (Claude Code, Codex) and chat AIs
(Claude.ai, ChatGPT). Once it is installed, each session starts with a short
briefing of what was decided in this repository before; durable decisions and
preferences are kept when a session ends; and the `heirmos_*` MCP tools let any
of their agents search, read and save memories.

Talk to your user in their language. Most steps you run yourself. The user does
two things: signs in to get an API key, and restarts the agent.

## Rules

- **Never ask for the API key in this conversation.** Don't print it and don't
  write it into a file: not a harness config, not the repository. The user
  saves it themselves in their own terminal (step 3). The configs you write
  only name the variable `HEIRMOS_API_KEY`.
- Every `heirmos` command exits 0, even when it fails, and explains the problem
  in one line. Read what it prints, not the exit code.
- If a step fails, show the user the exact line it printed and stop. Don't work
  around it by editing harness configs by hand. Problems or questions go to
  team.pneumora@gmail.com.
- If a step turns out to be done already, move on. Every step can be re-run safely.

## 1. Tell your user what it does, and ask before you start

Say this in your own words, then ask whether to go ahead:

- At compaction and at session end, **their prompts and your prose replies**
  are sent to Heirmos (api.heirmos.com). Tool calls, tool output, file contents
  and thinking stay on the machine. Code or logs the user pastes into a prompt
  are part of the prompt, so those are sent. Strings that look like known kinds
  of credentials (keys, tokens, passwords, card and phone numbers) are masked on
  the machine first; that is pattern matching, not a guarantee.
- They can keep things back: `<private> … </private>` around part of a prompt,
  `git config heirmos.capture off` for a repository, and
  `heirmos capture --preview` to see the exact text before it goes.
- Sending during the session, not only at its end, is available but off. Turn it
  on only if they ask for it (`git config heirmos.incremental on`, CLI 0.5.0 or
  newer).
- Heirmos uses the OpenAI API to pick durable facts out of that text and to
  build its search index.
- They need a Heirmos account (Google sign-in) and an API key. You will ask
  them for both in step 3.

If they say no, stop here.

## 2. Install the CLI

The CLI needs Python 3.11 or newer. `uv` installs a suitable Python if none is
present.

```bash
uv tool install heirmos-cli      # or: pipx install heirmos-cli
heirmos --version                # prints: heirmos 0.2.0 (or newer)
```

- `heirmos` not found after installing: run `uv tool update-shell`. Until the
  shell restarts, call it by full path: `~/.local/bin/heirmos`
  (Windows: `%USERPROFILE%\.local\bin\heirmos.exe`).
- Neither `uv` nor `pipx` installed: ask the user before installing `uv`
  (macOS/Linux `curl -LsSf https://astral.sh/uv/install.sh | sh`, Windows
  PowerShell `powershell -ExecutionPolicy ByPass -c "irm https://astral.sh/uv/install.ps1 | iex"`).

## 3. The user gets an API key and saves it

Give the user these steps and wait until they say they are done:

1. Sign in at <https://dashboard.heirmos.com/login> with Google.
2. Open <https://dashboard.heirmos.com/account>. Under **API 키 발급** (Issue
   API key), create a key named after the agent, e.g. `claude-code`. It starts
   with `hk_` and is shown only once.
3. In **their own terminal window, not in this chat**, save it as a user
   environment variable. In Claude Code, the `!` prefix is not suitable either:
   it puts the key into the conversation.
   - Windows (PowerShell):
     `[Environment]::SetEnvironmentVariable("HEIRMOS_API_KEY", "hk_...", "User")`
   - macOS / Linux: `echo 'export HEIRMOS_API_KEY="hk_..."' >> ~/.zshrc`
     (bash: `~/.bashrc`)

Your own process will not see the new variable. You verify it in step 6,
after the restart.

## 4. Wire up the agent you are

Do the part for the agent you are. If the user also uses the other agent on
this machine, do that part too; both read the same memory.

**Claude Code.** One plugin brings the session-start briefing, the capture at
compaction and session end, the MCP tools (authenticated with the same
`HEIRMOS_API_KEY`, no OAuth step) and the `/heirmos:recall` and
`/heirmos:remember` skills:

```bash
claude plugin marketplace add team-pneumora/pneumora-plugins
claude plugin install heirmos@pneumora-plugins
```

If `claude mcp list` already shows a hand-added `heirmos` server (one without
the `plugin:heirmos:` prefix), tell the user that it duplicates the plugin's
server and offer `claude mcp remove heirmos`.

**Codex CLI.** Register the MCP server. The command stores only the
variable's name:

```bash
codex mcp add heirmos --url https://mcp.heirmos.com/mcp --bearer-token-env-var HEIRMOS_API_KEY
```

Then add the block below to the repository's `AGENTS.md`, or to
`~/.codex/AGENTS.md` for every project. Ask the user which one they want.
Automatic capture through Codex hooks is experimental and isn't covered here.
In Codex, decisions are saved with `heirmos_write`, as the block says.

````markdown
<!-- heirmos:start -->
## Heirmos — your memory across agents

This repository's durable facts, decisions and preferences live in Heirmos and
are shared with the user's other agents (Claude Code, Claude.ai, ChatGPT).

**At the start of every session**, before planning, run and read:

```bash
heirmos briefing
```

It prints an index of the recent memories under `projects/<repo>/` plus deep,
half-forgotten memories that touch the current context. The index is not the
memory — read what you need with the `heirmos` MCP tools:

- `heirmos_search` (query = the topic, `source="codex"`) and
  `heirmos_read(path, source="codex")` for the full text. Reading is what
  records a recall; the briefing alone does not.
- `heirmos_surface(context, source="codex")` when the user is thinking a
  problem through — it returns forgotten but related memories.

**Saving**: when a decision, preference or method is settled, save it with
`heirmos_write` (path depth ≥ 2, e.g. `projects/<repo>/decisions.md`; check
`heirmos_search` for an existing topic first and prefer `heirmos_update`).
Write the fact with its reason. Never store passwords, tokens, card numbers or
third-party private data.

If the `heirmos` CLI or MCP server is not available, say so once and continue
without memory — never block on it.
<!-- heirmos:end -->
````

## 5. Restart, and hand over the check

You will not remember this conversation after the restart. Before the user
closes the session, give them this prompt to paste into the new one, written
in their language:

> Check my Heirmos setup. Run `heirmos whoami` and confirm the `heirmos` MCP
> tools are available. Then ask me for one fact about this repository worth
> remembering (for example, how to run the tests), save it with `heirmos_write`
> under `projects/<this repository's name>/`, and find it again with
> `heirmos_search` and `heirmos_read`.

Then tell them to close the agent and open a **new** terminal window (an
already-open terminal doesn't see the new variable). In the new terminal they
start the agent again in the same repository. Desktop apps and editor
extensions need a full restart for the same reason.

## 6. What the new session should see

| Check | Good | If not |
|---|---|---|
| `heirmos whoami` | `heirmos: <their email> · https://api.heirmos.com · source=…` | "HEIRMOS_API_KEY 가 없어 건너뜁니다…" means the variable isn't visible. It was saved to a different profile, or the agent was started from an old terminal. A 401 error means the key was mistyped or revoked: issue a new one. |
| MCP tools | Claude Code: `/mcp` lists `plugin:heirmos:heirmos` as connected. Codex: `codex mcp list` lists `heirmos` | Claude Code: run `/reload-plugins`. Codex: a 401 means the variable is empty in the shell that started Codex. |
| Save, then read back | The fact comes back from `heirmos_read` | Show the user the tool's error message. |

From the next session on, the briefing at session start lists what was saved
under `projects/<repo>/`. That includes decisions picked up from earlier
sessions, which show up about a minute after a session ends. The user can
browse, edit or archive any memory at <https://dashboard.heirmos.com>.

To see whether a session's capture became a memory, run `heirmos status`
(CLI 0.4.1 or newer; `uv tool upgrade heirmos-cli` if the command is missing or
lists nothing).
It lists recent captures as stored, waiting for review, already known, still
processing or failed. A failed one is retried automatically on a later
capture; `heirmos status --retry` retries it now.

## Other clients and removal

- **Claude.ai, ChatGPT, Cursor and other remote-MCP clients**: add the server
  `https://mcp.heirmos.com/mcp`. It signs in with Google, or accepts the header
  `Authorization: Bearer <key>`. These clients get the tools but no automatic
  capture. Step-by-step: <https://dashboard.heirmos.com/guide>.
- **Uninstall**: `claude plugin uninstall heirmos@pneumora-plugins`,
  `codex mcp remove heirmos`, `uv tool uninstall heirmos-cli` (or
  `pipx uninstall heirmos-cli`). Then delete the `HEIRMOS_API_KEY` variable and
  revoke the key at <https://dashboard.heirmos.com/account>.
