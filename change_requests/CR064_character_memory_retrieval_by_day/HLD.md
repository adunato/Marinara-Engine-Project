# CR064 - Chronologically Group Character Memory Retrieval by Day

_Status: Planning contract clarified by user; implementation remains pending._

## 1. Problem

Character-owned Daily Memories are currently consumed as one retrieved result
set. The existing retrieval policy is already shared across the Memories-tab
preview, chat context/tool paths, and Character Briefing-related use. A flat
result set makes it difficult for a person or a model to understand which
memories belong to the same day and how recent each day is.

This change request investigates a presentation/serialization change: return
the same selected memories grouped into day buckets, with the newest day first
and older days following it. Candidate selection, scoring, ranking, filtering,
budgets, and mode-specific inclusion must remain unchanged.

## 2. Goals

- Define one semantic grouped-memory result contract that every in-scope
  consumer can share.
- Group the memories that the existing retrieval operation already returns by
  day, ordering day groups from most recent to oldest.
- Preserve the existing retrieval result order within each day group unless
  planning confirms an explicitly compatible tie/order rule.
- Apply the contract consistently to:
  - the character Memories-tab Preview screen;
  - chat context formation in every supported mode (including Conversation,
    Roleplay, and Game where applicable);
  - the memory tool used by Character Briefing and any other caller of that
    tool.
- Show concrete, clearly illustrative tag/serialization examples so the
  returned shape can be reviewed before implementation. Public grouped
  payloads expose only the day date, memory text, and saved `importance`.
- Identify the authoritative timestamp, timezone, and logical-day boundary for
  grouping, including behavior for missing or invalid timestamps.

## 3. Scope and non-goals

### In scope

- A post-retrieval grouping/formatting layer shared by all listed consumers.
- A day-group ordering rule and a stable within-day ordering rule.
- XML/tagged, Markdown, and plain-text renderings as needed by each existing
  output boundary, all representing the same semantic groups and memory
  records.
- Preview rendering and its empty-state/loading/error behavior where the
  result shape changes.
- Conversation, Roleplay, Game, and other supported chat-context paths that
  consume character-memory retrieval results.
- Character Briefing and other memory-tool callers, including compatibility
  handling for structured tool responses.
- Focused regressions proving parity and unchanged retrieval selection.

### Out of scope

- Changing the embedding/query operation, candidate pool, relevance scores,
  scoring weights, ranking algorithm, filters, active-memory rules, character
  scope, retrieval budgets, or mode-specific inclusion rules.
- Forming, editing, persisting, deleting, or backfilling memories.
- Changing logical-day formation, memory timestamps, timezone settings, or
  existing daily-memory extraction.
- Introducing a new memory category, date filter, pagination scheme, or UI
  grouping control.
- Reordering memories across days based on a new relevance or recency score.
- Changing unrelated session memories, conversation summaries, or briefing
  content.

## 4. Dependencies and base intent

- **CR042 - Character Daily Memories:** establishes character-owned Daily
  Memory data and its formation/persistence lineage.
- **CR044 - Character Briefing:** establishes Character Briefing's memory-tool
  consumer.
- **CR047 - Consistent Character Daily Memory Tool Retrieval:** establishes
  the shared retrieval policy across Preview, Chat, and Briefing tool paths.
- **CR057 - Character Daily Memory Retrieval in Roleplay Sessions** and
  **CR058 - Character Daily Memory Context Parity:** establish supported
  Roleplay and automatic Conversation/Roleplay context consumers.

Application base is the current nested application `main`. The planned
application branch after approval is
`change/CR064-character-memory-retrieval-by-day`. Parent CR documentation is
created in this repository; implementation requires the dedicated nested
application worktree workflow after planning approval.

## 5. Proposed solution

### Shared semantic result

Keep the current retrieval operation as the source of the selected ordered
memory records. Add a pure post-retrieval adapter that partitions those
records by their resolved day key and emits an ordered list of day groups:

```text
CharacterMemoryDayGroup[]
  { date, memories: { text, importance }[] }
```

The internal day key is exposed as the group's `date` (`YYYY-MM-DD`); it is a
presentation/serialization key, not a new persisted field. The public memory
record exposes only `text` and `importance`.
Day groups sort descending by the selected day key (newest first). Within a
group, records retain the existing retrieval order so grouping does not alter
relevance ranking. The public grouped shape contains only the day date,
memory text, and `importance`, where `importance` is the saved user-assigned
priority from 1 (lowest) through 5 (highest). It is not the derived retrieval
`rankScore`. Retrieval IDs, exact timestamps, and rank scores may remain
available to internal code and parity tests, but are not exposed in the
grouped payload unless a separate consumer requirement is approved.

The day key must be derived from the existing memory timestamp and established
logical-day/timezone semantics, rather than the viewer's local clock by
accident. The authoritative source, rollover hour, and invalid/missing-date
policy are open design questions for planning. No guessed fallback may change
which memories are selected.

### Illustrative tagged return format

The following is a proposed example, not a claim about the current tag names
or fields. XML-capable consumers could receive one shared semantic shape:

```xml
<character_memory_days>
  <day date="2026-09-12">
    <memory importance="5">
      The studio moved the launch review to Friday.
    </memory>
    <memory importance="3">
      Rowan prefers concise progress updates.
    </memory>
  </day>
  <day date="2026-09-10">
    <memory importance="4">
      The garden gate needs a new hinge.
    </memory>
  </day>
</character_memory_days>
```

The same result in a Markdown-capable boundary could be rendered as:

```markdown
<character_memory_days>
### 2026-09-12
- [importance=5] The studio moved the launch review to Friday.
- [importance=3] Rowan prefers concise progress updates.

### 2026-09-10
- [importance=4] The garden gate needs a new hinge.
</character_memory_days>
```

For a plain-text tool response, the equivalent could be:

```text
[character_memory_days]
[day: 2026-09-12]
[memory importance=5]
The studio moved the launch review to Friday.
[/memory]
[memory importance=3]
Rowan prefers concise progress updates.
[/memory]
[/day]
[day: 2026-09-10]
[memory importance=4]
The garden gate needs a new hinge.
[/memory]
[/day]
[/character_memory_days]
```

These examples intentionally show the same day ordering and `importance`
value across three renderers. Preview may use native UI sections rather than
literal tags, but it must consume the same ordered groups. Prompt/tool
wrappers must retain any existing untrusted-content framing and escaping
rules; grouping must not make memory text structural instructions. No public
grouped renderer includes retrieval `id`, `created_at`, or `rankScore`.

### Consumer integration

Route Preview, each supported chat-context assembler, and the memory-tool
result adapter through the same semantic grouping boundary. Keep caller query
construction and existing retrieval settings separate from presentation. A
caller that still requires a flat internal list may flatten the grouped result
only at a strictly private compatibility seam, but user/model-facing outputs
must visibly preserve day grouping where this CR applies.

### Consumer and client support matrix

Every supported client or consumer of character-memory retrieval must be
covered by the implementation and receive the same semantic result. The
serialization may be native UI, JSON, XML/tagged text, Markdown, or plain
text, but each boundary must preserve newest-day-first grouping, existing
within-day retrieval order, memory text, and saved `importance` (1–5).

| Consumer/client boundary | Required grouped representation | Support requirement |
| --- | --- | --- |
| Character Memories Preview API | Structured day groups: `{ date, memories: [{ text, importance }] }` | The API contract changes atomically with its clients; no supported client may continue to depend on a user-facing flat retrieval array. |
| Character Memories Preview client/UI | Native day sections ordered newest first | Render every day group from the API, preserve existing loading/empty/error states and memory controls, and verify all supported client surfaces that use this endpoint. |
| Chat context formation: Conversation, Roleplay, Game, and any other supported mode | Existing prompt wrapper/escaping with equivalent day-tagged or text serialization | Verify every mode and ensure no mode silently receives an ungrouped result or changes its retrieval settings. |
| Conversation memory tool | Structured/tool serialization with day groups and `importance` | Preserve the existing tool contract and safety framing while making day grouping visible to the model; test the tool directly. |
| Character Briefing and every other memory-tool caller | The caller's existing serialization with equivalent day groups | Inventory all callers and update them in the same change; no discovered caller may be left on the old flat user/model-facing format. |

The existing day editor/browsing endpoint is not a retrieval consumer and is
not changed by this CR. Any additional supported client discovered during
implementation is automatically in scope for this matrix; implementation must
report a contract conflict rather than add a silent compatibility fallback.

## 6. Invariants and acceptance expectations

- For identical retrieval inputs and settings, the internal set of selected
  memory IDs, scores, and existing selection decisions is unchanged; those
  fields are not part of the public grouped payload.
- Day groups are ordered from newest to oldest according to the approved
  authoritative day key.
- Within each day group, existing retrieval order is preserved unless an
  approved contract explicitly documents an equivalent stable order.
- Preview, all supported chat modes, Character Briefing's memory tool, and
  other callers use the same semantic groups and day-key rules.
- Every supported client of the Preview/API or tool surfaces is updated and
  validated in the same release; no user/model-facing client silently falls
  back to the prior flat format.
- Empty results remain safe and do not manufacture a day group.
- Missing/invalid timestamps, memories that do not map to a day, timezone
  boundaries, and duplicate records have an explicit approved policy before
  implementation; this intake does not invent one.
- Existing memory text remains content, not executable structure, in every
  prompt/tool renderer.
- Existing query construction, filters, ranking, budgets, and mode-specific
  inclusion behavior remain unchanged.

## 7. Risks and mitigations

- **Day-boundary mismatch:** local calendar dates may disagree with existing
  logical days or the memory's source timezone. Resolve the authoritative
  source and rollover rule in planning and cover boundary fixtures.
- **Ranking regression:** sorting the entire result set by date could change
  relevance order. Partition the already ordered result and sort only group
  keys; add ID/order parity tests.
- **Tag-format compatibility:** model prompts and tool consumers may depend on
  current wrappers or flat fields. Treat the examples as proposed, inventory
  all callers, and preserve framing/escaping while adding a versioned or
  adapter-compatible shape if required. Keep retrieval IDs, exact timestamps,
  and rank scores internal where a Preview interaction or diagnostic needs
  them; do not leak them into the grouped/tagged payload.
- **Consumer drift:** Preview, Conversation, Roleplay, Game, Briefing, and
  other tool callers may have different assembly seams. Establish one shared
  semantic contract and test every supported route.
- **Client coverage gaps:** a supported web, mobile, or integration client may
  consume a retrieval boundary without sharing its implementation module.
  Inventory API and tool callers before coding, update each client in the
  same change, and make unsupported/legacy consumers explicit rather than
  silently returning a flat payload.
- **Empty/undated records:** silently discarding or inventing dates would alter
  visible results. Decide an explicit stable bucket/fallback or preservation
  policy during planning.
- **Prompt size:** grouping adds labels/tags but must not alter retrieval
  budgets. Measure overhead and retain existing provider safeguards.

## 8. Validation

- Retrieval parity fixtures prove selected memory IDs, scores, and existing
  order are unchanged before grouping.
- Grouping fixtures cover multiple days, one day, empty results, same-day
  records, day boundaries/timezones, duplicate IDs, and the approved
  missing/invalid-date policy.
- Preview tests prove newest-day-first sections and unchanged empty/loading/
  error behavior.
- Conversation, Roleplay, Game, and other supported context tests prove the
  shared grouped contract without changing caller-specific inclusion.
- Memory-tool tests prove Character Briefing and every discovered caller
  receive equivalent day groups and preserve untrusted-content handling.
- Tagged XML/Markdown/plain-text snapshots (where supported) prove examples
  map to the same semantic result, expose `importance` as saved priority, do
  not expose `id`, `created_at`, or `rankScore`, and keep memory text from
  becoming structure.
- Run focused server/shared/client checks, changed-surface lint/typecheck,
  `git diff --check`, and a proportionate build/check. Because this is
  behavior-bearing, agree during validation whether focused Playwright E2E
  coverage is required.

## 9. Approval gate and handoff

This intake records the user's requested investigation and the clarified
public contract. The direct user instruction supplies approval to proceed with
planning and implementation of the clear contract, subject to resolving the
authoritative day/timezone source, missing/invalid timestamp handling,
duplicate behavior, exact grouped TypeScript/tool contract, and whether any
legacy flat consumer needs an internal compatibility adapter. Any such adapter
must remain private and must not add `id`, `created_at`, or `rankScore` to the
grouped/tagged payload.

The implementation worker must report any conflict with the shared retrieval
policy or any need to change selection/ranking/budget behavior rather than
silently expanding scope.

## 10. Rollback

Revert only the grouping adapter, renderers, and contract plumbing. Preserve
all stored memories and existing retrieval configuration. A rollback must
restore the prior flat presentation without deleting, re-ranking, or
reforming memory data.
