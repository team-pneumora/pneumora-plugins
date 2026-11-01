# pneumora-plugins

> Claude Code and Codex plugin marketplace maintained by [Pneumora](https://github.com/team-pneumora)

A dual-compatible marketplace. Claude Code reads `.claude-plugin/marketplace.json`, and Codex reads `.agents/plugins/marketplace.json` plus each plugin's `.codex-plugin/plugin.json`.

---

## Quick Install

### Claude Code

```bash
claude plugin marketplace add team-pneumora/pneumora-plugins
claude plugin install handoff@pneumora-plugins
```

Run `/reload-plugins` (or restart Claude Code) after installation.

### Updating

Installed plugins run from a cache under `~/.claude/plugins/cache/`. Pushing a new version to this repository does not change what your session runs until you update:

```
/plugin marketplace update pneumora-plugins
/reload-plugins
```

Verify with `ls ~/.claude/plugins/cache/pneumora-plugins/handoff/`. To make this automatic, run `/plugin` → **Marketplaces** → **Enable auto-update**.

### Codex

- Marketplace: `.agents/plugins/marketplace.json`
- Plugin manifest: `handoff/.codex-plugin/plugin.json`
- Skills: `handoff/skills/<skill-name>/SKILL.md`

Add this repository as a local Codex plugin marketplace, or copy `handoff/skills/<name>/` into `$CODEX_HOME/skills/` to use the skills directly. Codex does not run Claude Code hooks.

---

## Available Plugins

| Plugin | Description |
|--------|-------------|
| [`handoff`](./handoff) | Session closeout for the next worker (person, agent, or you on another machine): one trigger captures state, guards regressions, lints the CLAUDE.md/AGENTS.md harness, writes `docs/` records, and refreshes `docs/handoff/HANDOFF.md`. Ships a `log-regression` skill, a SessionStart hook that injects the resume point, a SessionEnd staleness nudge, `harness-lint.sh`, and evals |
| [`heirmos`](./heirmos) | Memory for coding agents: a SessionStart briefing from your own [Heirmos](https://heirmos.com) memory, automatic capture of decisions and preferences at PreCompact / SessionEnd, and `recall` / `remember` skills. One memory shared with Codex, Claude.ai and ChatGPT. Requires `uv tool install heirmos-cli` and `HEIRMOS_API_KEY` |

### Retired plugins (2026-10-18)

`ceo-dev-loop`, `pneumora`, and `claude-md-harness` were retired after a usage and built-in review: `/goal`, the Agent and Workflow tools, the built-in `Explore` subagent, auto memory, lazy-loaded subdirectory `CLAUDE.md`, and `.claude/rules/` cover what they did, and the `claude-` prefix is now a reserved plugin name. Their last state is tagged `archive/pre-consolidation-2026-10-18`. The pieces still worth keeping (regression logging, harness lint) live in `handoff`. The marketplace sets `forceRemoveDeletedPlugins`, so a marketplace update uninstalls them.

---

## Marketplace Layout

```
pneumora-plugins/
├── .claude-plugin/marketplace.json     # Claude Code registry
├── .agents/plugins/marketplace.json    # Codex registry
├── handoff/
│   ├── .claude-plugin/plugin.json
│   ├── .codex-plugin/plugin.json
│   ├── hooks/                          # hooks.json + SessionStart / SessionEnd scripts
│   ├── skills/
│   │   ├── handoff/                    # SKILL.md, agents/openai.yaml, scripts/harness-lint.sh
│   │   └── log-regression/             # SKILL.md, agents/openai.yaml
│   ├── evals/                          # claude plugin eval cases
│   └── README.md
├── scripts/
│   ├── new-plugin.sh                   # scaffold a new dual plugin
│   └── validate-plugins.sh             # manifest sync + zombie-file check (also the pre-push hook)
├── docs/                               # HANDOFF.md entry point, REGRESSIONS.md archive
└── README.md
```

Every plugin ships both `.claude-plugin/plugin.json` and `.codex-plugin/plugin.json`, and keeps the same `version` in both.

---

## Validation

```bash
claude plugin validate .                 # marketplace + every plugin manifest (reserved names, paths, schema)
bash scripts/validate-plugins.sh         # dual-manifest version sync, registry membership, untracked zombie files
claude plugin eval ./handoff --runs 1 --ablation none   # behavioral smoke test (read-only tools)
```

The second command also runs as a `PreToolUse` hook on `git push` in this repository (`.claude/settings.json`).

---

## Adding a New Plugin (Contributors)

Run the scaffolding script from the repository root. It creates the Claude Code and Codex files and registers the plugin in both marketplace files.

```bash
bash scripts/new-plugin.sh <plugin-name> "One-line plugin description"
```

After running:

1. Fill in the `TODO` sections in `<plugin-name>/skills/<plugin-name>/SKILL.md` (put Korean and English trigger phrases in `description`; keep `description` + `when_to_use` under 1,536 characters)
2. Update `<plugin-name>/README.md`
3. Add a row to the "Available Plugins" table above
4. Run the validation commands, then commit and push

The script rejects names that are not kebab-case and names Claude Code reserves for Anthropic's own plugins (`claude-*`, `anthropic-*`, `cc-plugin-*`, …).

---

## Development Principles

1. **Write specific skill trigger descriptions** — auto-load accuracy depends on this
2. **Prefer built-ins** — before adding a plugin feature, check whether Claude Code already ships it (hooks events, `/goal`, `/loop`, subagents, auto memory, `.claude/rules/`)
3. **Boundary gates over per-turn rituals** — enforce at completion boundaries and with hooks, not with instructions the model must remember every turn
4. **Meaningful versioning** — bump `.claude-plugin` and `.codex-plugin` together
5. **Korean docs first, English code**

---

## License

MIT © [Pneumora](https://github.com/team-pneumora)
