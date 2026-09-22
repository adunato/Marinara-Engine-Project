# CR064 Alignment Contract

## Canonical application patch

- Source behavior: `36413001222bb44675d5d9e9f85d3f215cfbd80e`.
- Candidate replay commit: `1862cb05a`.
- Housekeeping baseline: `1a299369ac7025028c3ce1b80cc59f47b7b0691b`.
- Final candidate: `housekeep/2026-09-22-6ac53cf8` at `8b21556e7`.

## Replay contract

Preserve character-memory selection, query construction, filters, ranking,
budgets, and mode-specific inclusion. Apply grouping only after retrieval using
each memory's persisted day key. Return newest-day-first groups while preserving
retrieval order within each day.

The public grouped shape is:

```ts
{ days: Array<{ date: string; memories: Array<{ text: string; importance: number }> }> }
```

Expose only the day date, memory text, and saved importance priority. Do not
expose retrieval IDs, exact timestamps, or derived rank scores in the grouped
payload. The retained callers are Memories Preview, conversation, roleplay,
game, and supported memory-tool paths. Character Briefing is intentionally
omitted by the 2026-09-22 rebaseline.

## Integration touchpoints

- Shared character-memory grouping/type and retrieval adapter
- Preview route/API/UI
- Conversation, Roleplay, Game, and memory-tool context assembly
- CR064 grouping and tool-projection regressions

## Validation evidence

- Shared, server, and client builds passed on the candidate worktree.
- Focused retrieval and tool-projection regressions passed after aligning test
  fixtures with the grouped public shape.
- Candidate tree has no Character Briefing caller or briefing-specific test.
- The broader focused regression set was interrupted before completion and is
  a residual validation risk.
