# CR064 Alignment Contract

## Canonical application patch

- Candidate commit: `84608717e06f9a62fe2c1e9ffb50dd3e5a0674a7`
- Source application commit: `36413001222bb44675d5d9e9f85d3f215cfbd80e`
- Base before source integration: `2fa753925452d1878f4cedfa2525cf980c15951f`
- Destination: local nested fork `Marinara-Engine/main`
- Integration method: included in the final linear housekeeping replay;
  local nested `main` is `641bd83f530cdba5dd894ed6e7797d65f76670cf`.

## Replay contract

Preserve the existing character-memory retrieval operation exactly: candidate
selection, query construction, filters, ranking/scores, budgets, mode-specific
inclusion, and the order of selected records must not change. Apply grouping
only after retrieval using each memory's persisted day key. Return day groups
newest first and preserve the existing retrieval order within each day.

The public grouped shape is:

```ts
{ days: Array<{ date: string; memories: Array<{ text: string; importance: number }> }> }
```

Expose only the day date, memory text, and saved `importance` priority (1–5).
Do not expose retrieval IDs, exact timestamps, or derived `rankScore` in the
grouped payload.

The shared contract covers the Character Memories Preview API and UI,
Conversation/Roleplay/Game and other supported chat-context modes, the
conversation memory tool, Character Briefing, and every other caller of that
memory tool. Native UI, JSON, XML/tagged text, Markdown, and plain-text
renderings must preserve the same semantic groups and values. Empty results
remain empty, and memory text remains content rather than structural
instructions.

## Integration touchpoints

- Shared character-memory grouping/type and retrieval adapter
- Preview server route, client API, and Character Memories tab
- Chat context assembly across supported modes
- Conversation memory tool and Character Briefing/tool callers
- Focused CR064 regression coverage

## Validation evidence

- Focused CR064 grouping/serialization regression passed on the canonical
  application commit.
- `pnpm build` passed on the validated change workspace and in the primary
  nested checkout after integration.
- `pnpm check` remains baseline-red at repository formatting validation due to
  approximately 1,340 unrelated pre-existing files; later lint/type/build
  stages were not used as a clean full-check result.
- No database, dependency, release, remote, or server-start changes are part
  of this CR.
