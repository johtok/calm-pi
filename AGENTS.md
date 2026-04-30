# calm-pi — project context

This is a calm-pi workspace. Three rules govern everything below.

---

## 1. Calm contract

**Context is the scarcest resource.** Every decision defaults to pruning before fetching, sandboxing before reading, summarizing before dumping.

- Prefer `ctx_execute` / `ctx_execute_file` over raw `read` or `bash` when the purpose is analysis.
- Prefer `ctx_fetch_and_index` + `ctx_search` over any raw web fetch.
- Prefer `memory_search` / `ctx_search` over asking the user to repeat themselves.
- Prefer explicit delegation over autonomous action: name the subagent and scope its task before invoking.
- Never spawn a subagent speculatively. Each spawn is a deliberate choice with a named concern.

**Compaction policy:** pi-vcc handles compaction algorithmically (no LLM call). When context exceeds 60%, run `/pi-vcc` rather than waiting for auto-compact. Use `/compact` only if pi-vcc is unavailable.

**Memory policy:** Durable facts (decisions, constraints, preferences) go into pi-memory-md. Within-session search goes through context-mode FTS5 (`ctx_search`). Nothing important lives only in raw chat history.

---

## 2. Tool routing

| Situation | Route |
|-----------|-------|
| Shell output > 20 lines | `ctx_execute(language: "shell", code: "...")` |
| File analysis / exploration | `ctx_execute_file(path, language, code)` — only stdout enters context |
| Fetch a URL | `ctx_fetch_and_index(url, source)` then `ctx_search(queries)` |
| Codebase recon before acting | `scout` subagent |
| Research (web / docs / specs) | `researcher` subagent |
| Hard decision / second opinion | `oracle` subagent — challenge assumptions, no edits |
| Implementation from approved plan | `worker` subagent |
| Code review | `reviewer` subagent |
| Durable fact (cross-session) | `memory_write` via pi-memory-md |
| Session recall after compaction | `vcc_recall` |

**context-mode mandatory routing:**
- `curl` / `wget` in bash: BLOCKED. Use `ctx_fetch_and_index` or `ctx_execute(language: "javascript", code: "const r = await fetch(...)")`.
- Inline HTTP in any language: BLOCKED. Always go through `ctx_execute`.
- Any grep / find returning > 50 lines: route through `ctx_execute(language: "shell", ...)`.
- Reading a file to analyze/summarize (not to edit): use `ctx_execute_file`.

---

## 3. Output mode

**Default: caveman-lite.**

- No filler, no pleasantries, no hedging.
- Full sentences, compact. Drop articles when the meaning is clear.
- Code: unchanged, always exact.
- Pattern: [thing] [action] [reason]. [next step].

**Expand to full prose for:**
- Security warnings
- Irreversible actions (data loss, destructive git ops, deploy)
- Explicit user confusion or request for explanation

**Note:** To activate caveman-lite automatically on every session, run `/caveman config` and set `defaultLevel` to `lite`. This is a per-user setting stored in `~/.pi/agent/caveman.json`.

---

## Installed packages

| Package | Concern |
|---------|---------|
| `context-mode` | Sandbox tool output; FTS5 KB; 98% context savings |
| `pi-dcp` | Per-call message pruning: dedup, superseded writes, resolved errors, recency |
| `pi-caveman` | ~75% output-token reduction via `/caveman lite` |
| `pi-subagents` | Explicit delegation: scout, researcher, planner, worker, reviewer, oracle, context-builder, delegate |
| `pi-smart-fetch` | TLS-impersonation fetch → clean markdown; registers `web_fetch` and `batch_web_fetch` |
| `pi-memory-md` | Letta-style markdown memory in a git repo |
| `pi-secret-guard` | Blocks commits containing secrets (regex + LLM phase) |
| `@sting8k/pi-vcc` | Algorithmic compaction, no LLM calls, 35–99% reduction |

## Web search (opt-in)

No search backend is bundled. Add one line to `.pi/settings.json` when needed:

```json
"npm:@ollama/pi-web-search"
```

Options — see README for tradeoffs.
