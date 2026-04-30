# calm-pi

A quiet, unix-minded Pi setup. Sixteen packages. One concern each. Nothing ambient.

---

## Philosophy

Oh-my-pi is a capabilities harness: it adds a Python kernel, LSP, browser, subagents, Rust crates, commit tooling, model roles. It lives at user level and enriches every session globally.

calm-pi starts from the opposite premise: **context is the scarcest resource**. Every tool, package, and default is chosen by one criterion — does it prune, sandbox, or summarize rather than dump? A session that ends with 40% context headroom is a session where the model still has room to think.

This shapes six decisions that compose into a style:

1. **Prune before fetch.** pi-dcp runs a rule pipeline on every LLM call — deduplication, superseded writes, resolved errors, recency window. No LLM call, no opinion, pure signal-over-noise ratio.

2. **Sandbox large output.** context-mode redirects shell runs, file analysis, and web fetches through a SQLite + FTS5 knowledge base. A Playwright snapshot that would cost 56 KB in context costs 5 KB as an indexed artifact.

3. **Compact algorithmically.** pi-vcc compacts conversation history in 30–470 ms with zero API calls. The result is a brief transcript plus four semantic sections. pi's LLM-based compaction is available as a fallback; pi-vcc is the default.

4. **Delegate explicitly.** pi-subagents ships eight named agents (scout, researcher, planner, worker, reviewer, oracle, context-builder, delegate). None run in the background. You name the agent and scope the task; it runs and returns.

5. **Defend at the boundary.** pi-secret-guard intercepts every `git commit` and `git push`, runs 30+ regex patterns, then asks the session agent to review the diff for anything the patterns missed. safe-coder intercepts dangerous commands at runtime — `rm -rf`, `sudo`, workspace escapes, and writes to `.env`. pi-lens enforces a read-before-edit guard on every write and edit: if the agent hasn't read the target lines, the write is blocked. Secrets never enter git history; boundaries never get crossed silently.

6. **Plain text, no daemons.** Memory lives in markdown files in a git repo (pi-memory-md). Config lives in JSON. Skills are SKILL.md files. Nothing runs unless you ask.

---

## Design diff vs oh-my-pi

| | oh-my-pi | calm-pi |
|---|---|---|
| Scope | User-level (global) | Project-local (`.pi/`) |
| Primary value | Capabilities — more tools, more agents | Context hygiene — less noise per turn |
| Background work | Auto-spawn, ambient agents | Explicit delegation only |
| Memory | Auto-injecting (pi-hindsight, pi-memory) | On-demand, grep-able, git-versioned |
| Compaction | LLM summary | Algorithmic transcript (pi-vcc) |
| Web search | Bundled | Opt-in, three choices |
| Secret scanning | Not included | pi-secret-guard (regex + LLM phase) |
| Output verbosity | Full prose | Caveman-lite by default |
| Reproduces on clone | No (global install) | Yes (`pi install -l`, checked-in settings) |

This is not a value judgment. If you need LSP, a Python kernel, or powerline decoration, oh-my-pi is the right tool. calm-pi is for projects where the bottleneck is context, not capabilities.

---

## Install

**Prerequisites:** Node.js 18+, `pi` installed globally, `jq` available.

```bash
npm i -g @mariozechner/pi-coding-agent   # if not already installed

git clone https://github.com/your-org/calm-pi /path/to/your-project/.pi-calm
cd /path/to/your-project

bash install.sh
```

`install.sh` runs `pi install -l` for each package in `.pi/settings.json`. Pi auto-installs missing packages on startup when `.pi/settings.json` is present, so the script is a convenience for first-time clones.

### One-time per-user setup

These settings are user-level and not checked in:

**Caveman-lite default:**
```
/caveman config   # set defaultLevel → lite, showStatusBar → false
```

**pi-memory-md repo** (add to `~/.pi/agent/settings.json`):
```json
{
  "pi-memory-md": {
    "memoryDir": {
      "repoUrl": "git@github.com:you/pi-memory.git"
    }
  }
}
```

**pi-vcc as default compactor** (add to `~/.pi/agent/pi-vcc-config.json`):
```json
{
  "overrideDefaultCompaction": true
}
```

---

## Web search (opt-in)

No search backend is bundled. Add one package to `.pi/settings.json` when you need it:

| Package | Requirement | Character |
|---------|-------------|-----------|
| `npm:@ollama/pi-web-search` | Ollama running locally | No API key; needs local daemon |
| `npm:@juicesharp/rpiv-web-tools` | Brave Search API key | Low-latency, cloud |
| `npm:pi-web-access` | None | Heavier: search + repo clone + PDF + YouTube |
| `npm:@lincoln504/pi-research` | Docker daemon running | Multi-source deep research; spawns parallel researcher agents internally |

`pi-smart-fetch` (already installed) handles raw URL fetches for all three single-pass options.

> **Note on `@lincoln504/pi-research`:** This is the full-featured option. It runs SearXNG in a Docker container, dispatches parallel researcher sub-agents, and displays a real-time token-cost TUI. Requires Docker. The internal multi-agent dispatch is isolated to the research tool — researchers cannot write files or run shell commands — so the safety model holds. Adds infrastructure cost.


## pi-dcp configuration

pi-dcp reads config from `dcp.config.ts` in the project root (bunfig convention). The file is checked in:

```
dcp.config.ts       # keepRecentCount: 12, debug: false, all five rules
```

Adjust `keepRecentCount` for your project's typical session depth. Lower = smaller context; higher = more history survives pruning.

---

## pi-lens usage

pi-lens adds significant value but also injects diagnostics into context at turn-end (cascade analysis, duplicate detection). Recommended flags for calm sessions:

```bash
pi --no-tests --no-delta   # suppress test runner and delta mode; only new blocking issues surface
```

The read-before-edit guard is always active and blocks edits to files the agent hasn't read — leave it on.

---


## Verification

After install:

```bash
# 1. Install script exits cleanly
bash install.sh

# 2. All packages visible
pi list

# 3. Subagent wiring
pi   # then: /subagents-doctor

# 4. DCP pruning active
pi   # after a few turns: /dcp-stats

# 5. Caveman toggle visible
pi   # then: /caveman

# 6. Smart fetch (no raw HTML in trace)
pi -p "fetch https://example.com and summarize"

# 7. Secret guard registered
pi list   # look for pi-secret-guard in extension load

# 8. No secrets in committed files
git grep -n "SECRET\|API_KEY\|password" .
```

---

## Packages

**Core (context hygiene):**

| # | Package | Source | Concern |
|---|---------|--------|---------|
| 1 | `context-mode` | `npm:context-mode` | Sandboxed exec + FTS5 KB. 98% context savings. |
| 2 | `pi-dcp` | `git:github.com/zenobi-us/pi-dcp` | Per-call message pruning. Pure rule pipeline, no LLM. |
| 3 | `pi-caveman` | `git:github.com/jonjonrankin/pi-caveman` | ~75% output-token reduction. `/caveman lite` default. |
| 4 | `pi-subagents` | `npm:pi-subagents` | Explicit delegation. Eight named agents. No auto-spawn. |
| 5 | `pi-smart-fetch` | `npm:pi-smart-fetch` | TLS-impersonation fetch → clean markdown. No API key. |
| 6 | `pi-memory-md` | `npm:pi-memory-md` | Markdown memory in a git repo. Grep-able, diff-able. |
| 7 | `@sting8k/pi-vcc` | `npm:@sting8k/pi-vcc` | Algorithmic compaction. No LLM. 35–99% reduction. |

**Safety (defensive layer):**

| # | Package | Source | Concern |
|---|---------|--------|---------|
| 8 | `pi-secret-guard` | `npm:pi-secret-guard` | Blocks commits containing secrets. Regex + LLM phase. |
| 9 | `safe-coder` | `npm:safe-coder` | Runtime gate: dangerous commands, workspace boundary, .env protection. |
| 10 | `pi-lens` | `npm:pi-lens` | LSP, linters, 180+ ast-grep rules, auto-format, read-before-edit guard. |

**Coding quality (skills + tools):**

| # | Package | Source | Concern |
|---|---------|--------|---------|
| 11 | `pi-ask-user` | `npm:pi-ask-user` | Decision handshake: gates high-stakes/ambiguous choices with structured UI. |
| 12 | `pi-docparser` | `npm:pi-docparser` | On-demand: PDF, Office, spreadsheets, OCR. Output to temp file, out of context. |
| 13 | `pi-mermaid` | `npm:pi-mermaid` | ASCII Mermaid rendering. Renders already-in-context fenced blocks. Collapsible. |
| 14 | `@heart-of-gold/toolkit` | `npm:@heart-of-gold/toolkit` | Skills only (deep-thought + marvin): brainstorm, plan, investigate, review, architect, work, quick-review, scaffold, test-writer, redteam. |
| 15 | `pi-skill-evolution` | `npm:pi-skill-evolution` | Mines session history for repeated workflows, proposes skills, tracks skill health. Requires `pi-session-search` peer dep for pattern mining. |
| 16 | `pi-superpowers-plus` | `npm:pi-superpowers-plus` | 12 workflow skills (brainstorm → plan → execute → verify → review → finish) + Workflow Monitor (TDD advisory, debug escalation, verification gating, branch safety) + Plan Tracker. Subagent extension excluded — pi-subagents covers that. |

## Explicitly not included

- **Multi-agent orchestrators** (`pi-crew`, `pi-teams`, `pi-messenger-swarm`, `oh-pi-ant-colony`) — pi-subagents handles explicit delegation.
- **Auto-injecting memory** (`@samfp/pi-memory`, `pi-hindsight`) — pi-memory-md is inspectable and explicit.
- **Long-running side-channel UX** (`pi-btw`, `pi-interactive-shell`, `pi-studio`, `pi-ralph-*`) — violates no-ambient-daemons.
- **Mega-bundles** (`super-pi`, `compound-engineering`, `@ifi/*`) — calm-pi *is* the bundle.
- **Bundled web search** — opt-in; see above.
- **`@a5c-ai/babysitter-pi`** — requires external orchestration SDK + daemon, `/yolo` unguarded mode, background state. Not calm.
- **`@heart-of-gold/toolkit` Guide / Babel Fish / Quellis plugins** — personal data access (Gmail, RSS), API-key-gated media generation, coaching. Filtered out; only deep-thought + marvin load.

---

## Non-goals

- Not a fork of pi or oh-my-pi.
- No custom TypeScript extensions in this repo. New routing rules go in `.pi/skills/calm-mode/SKILL.md`.
- No CI, no release flow. This is a project-local config repo.
