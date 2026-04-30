# calm-mode

## When to use this skill

Invoke when any of the following occur:
- An LLM response exceeds ~300 tokens without a direct code change
- A tool returns raw output longer than 50 lines (shell, grep, logs, test output)
- The same file or URL is read more than once in a session without changes between reads
- A subagent is about to be spawned without a clear, scoped task
- The conversation context approaches 50% usage

## What to do

**Prune before you fetch.** Ask: does this information already exist somewhere in the current context or session memory? If yes, retrieve it — do not fetch again.

**Sandbox large output.** Route to `context-mode` (`ctx_batch_execute`, `ctx_execute`, `ctx_execute_file`) instead of reading raw into context:
- Shell output > 20 lines → `ctx_execute(language: "shell", code: "...")`
- File analysis/exploration → `ctx_execute_file(path, language, code)`
- Web content → `ctx_fetch_and_index(url, source)` then `ctx_search(queries)`

**Compact output.** Switch to caveman-lite: no articles, no filler, no pleasantries. Fragments OK. Technical substance exact. Full sentences only for security warnings and irreversible actions.

**Delegate explicitly, not speculatively.** Before spawning a subagent:
1. Is the task scoped to one concern? (scout, researcher, planner, worker, reviewer, oracle)
2. Is the handoff context minimal and complete?
3. Will the result fit back in context without a further fetch?
If any answer is no, break the task down further first.

**Compact when stuck.** If context is over 60% and progress has stalled, run `/pi-vcc` before continuing. pi-vcc compacts algorithmically (no LLM call, no API cost, <500ms).

## Tool routing quick-ref

| Situation | Tool |
|-----------|------|
| Long shell output | `ctx_execute(language: "shell", ...)` |
| Analyze/count/search files | `ctx_execute_file(path, language, code)` |
| Fetch a URL | `ctx_fetch_and_index(url, source)` + `ctx_search(queries)` |
| Codebase recon | `scout` subagent |
| Hard decision / second opinion | `oracle` subagent |
| Web/docs research | `researcher` subagent |
| Persistent fact (cross-session) | `memory_write` (pi-memory-md) |
| On-demand recall | `memory_search` or `ctx_search` |
| Context at limit | `/pi-vcc` |

## Defaults enforced by this project

- **Output**: caveman-lite (compact sentences, no filler)
  - Expand to full prose only for: security warnings, data-loss risk, irreversible actions, user confusion
- **Delegation**: explicit only — no ambient agents
- **Memory**: pi-memory-md for durable facts; context-mode FTS5 for within-session search
- **Compaction**: pi-vcc (algorithmic) preferred over pi default (LLM-based)
