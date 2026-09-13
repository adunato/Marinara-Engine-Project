# CR064 Implementation Plan - Chronologically Group Character Memory Retrieval by Day

_Status: User-clarified plan; implementation pending day-boundary and contract
resolution._

## 1. Prerequisites and approval gate

- Use current nested application `main` and, after approval, create
  `change/CR064-character-memory-retrieval-by-day` in a dedicated nested
  application worktree.
- Read application contribution guidance and the client instructions before
  touching client code.
- Inventory the existing shared retrieval service, Preview seam, every
  supported Conversation/Roleplay/Game context assembler, and all callers of
  the Character Briefing memory tool.
- Produce a complete client/consumer inventory before implementation. At
  minimum it must cover the Preview API and every supported Preview client/UI,
  all supported chat modes, the Conversation memory tool, Character Briefing,
  and every other memory-tool caller. The inventory must explicitly confirm
  whether any web, mobile, or integration client consumes these boundaries;
  each confirmed client is part of this CR and must be updated and validated.
- Confirm the existing retrieval operation's selection, score/rank, filter,
  budget, and mode-inclusion invariants with parity fixtures.
- Resolve before coding: authoritative timestamp/day key; timezone and
  logical-day rollover; missing/invalid-date handling; duplicate IDs; exact
  shared result type; renderer/tag compatibility; and any private flat-view
  adapter required by legacy callers. The public grouped result must contain
  only `date`, memory text, and saved `importance` (integer 1–5);
  `importance` is user-assigned priority, not retrieval `rankScore`. Do not
  expose memory `id`, `created_at`, or `rankScore` in grouped/tagged output.
- A low-level design is warranted after approval because the contract crosses
  server retrieval/serialization, tool output, prompt assembly, and client
  Preview rendering.

## 2. Atomic implementation tasks

1. **Capture current behavior.** Add or update focused fixtures that record the
   current selected IDs, scores, retrieval order, and caller-specific inclusion
   for Preview, chat modes, Briefing, and other tool callers.
2. **Define the semantic contract.** Add the approved day-group type and a
   pure post-retrieval grouping function. Partition the existing ordered list,
   sort day groups newest-first, and preserve existing order within groups.
   Emit only each group's date and each memory's text plus saved `importance`
   in the public shape. Keep IDs, exact timestamps, and rank scores available
   only to internal logic/tests where required.
   Do not change the query, candidate selection, scoring, ranking, filters,
   budgets, or mode-specific inclusion.
3. **Implement date resolution.** Apply the approved timestamp/timezone/
   logical-day policy, including explicit behavior for missing/invalid dates,
   duplicates, and empty results. Keep this as presentation metadata rather
   than persisted memory state.
4. **Unify renderers/adapters.** Route Preview, Conversation, Roleplay, Game,
   and every discovered Character Briefing/other memory-tool caller through the
   shared semantic result. Preserve existing untrusted-content framing,
   escaping, wrapper conventions, and caller query construction.
5. **Update every client boundary.** Change the Preview API and all supported
   clients that consume it together: return structured day groups from the API
   and render one native section per day in newest-first order in each client.
   Preserve existing memory text, controls, loading state, error state, and
   empty state. Do not leave a supported client dependent on the old flat
   user-facing array.
6. **Update prompt/tool serialization.** Emit the approved XML/tagged,
   Markdown, or plain-text representation at each boundary, using the
   `date`/text/`importance` contract. Ensure the illustrative tag examples
   correspond to one semantic result and that memory content remains leaf
   content. Add a private flattening adapter only if inventory proves an
   internal legacy consumer requires it; it must not re-expose `id`,
   `created_at`, or `rankScore` publicly.
7. **Add consumer regressions.** Cover the Preview API, every supported Preview
   client, all supported chat modes, Character Briefing, and every other tool
   caller; prove result parity, day ordering, importance preservation, and no
   prompt-scope leakage. Add an explicit coverage check for the completed
   client/consumer inventory.
8. **Validate and hand off.** Run focused checks, changed-surface lint/type
   checks, `git diff --check`, and a proportionate build/check. Decide with
   the user whether focused CR064 Playwright coverage is required, then proceed
   through independent review, validation, ship, and tracker updates.

## 3. Expected affected files

Exact paths require implementation inspection. Expected surfaces include:

- the existing server/shared character-memory retrieval result and formatting
  modules;
- Preview API/data/query and every supported client/UI component under
  `packages/client/` (plus any other client package identified by inventory);
- Conversation, Roleplay, Game, and other supported context/prompt assembly
  modules;
- Character Briefing and shared memory-tool schemas/adapters;
- focused server/shared/client regression files and snapshots.

Optional E2E files belong under
`tests/e2e/specs/change-requests/CR064/` only after agreement. No database,
memory formation, persistence, release metadata, or unrelated prompt surface
should change.

## 4. Verification and acceptance cases

- **Selection parity:** identical inputs yield identical internal selected IDs,
  scores, filters, budgets, and existing within-result order; the public
  grouped payload contains none of those identifiers or rank scores.
- **Grouping:** multiple day groups sort newest-first; same-day records remain
  in retrieval order; one-day and empty results behave safely.
- **Date policy:** approved timezone/rollover and missing/invalid-date behavior
  are deterministic and tested at boundaries.
- **Preview:** day sections/headings show newest to oldest and preserve existing
  UI behavior outside grouping. The API and every supported client agree on
  the same structured day-group contract.
- **Chat context:** every supported Conversation, Roleplay, Game, and other
  applicable mode gets equivalent semantic groups without inclusion changes.
- **Tool callers:** Character Briefing and every discovered memory-tool caller
  receive equivalent groups; tool schema/compatibility behavior is explicit.
- **Client coverage:** the inventory identifies every supported API, web,
  mobile, and integration client that consumes retrieval; each is updated and
  validated, or any incompatibility is escalated before implementation closes.
- **Serialization:** XML/tagged, Markdown, and plain-text renderings expose
  day date, memory text, and saved `importance` only; they do not expose
  memory `id`, `created_at`, or `rankScore`, preserve untrusted leaf content,
  and do not expose memory text as control tags.
- **Safety:** no persisted records or retrieval settings change; unavailable
  data and empty results retain existing safe degradation.

## 5. Verification commands

- Focused grouping, renderer, Preview, prompt, and tool regressions.
- Changed-surface TypeScript/lint/format checks and `git diff --check`.
- Proportionate app build/check; run `pnpm db:push` only if implementation
  unexpectedly introduces a schema boundary (not expected).
- Discuss focused Playwright E2E validation because the change is
  behavior-bearing; do not add broad E2E without agreement.

## 6. Rollback

Revert the focused grouping contract/adapter and renderer changes. Do not
delete or rewrite memory records, embeddings, timestamps, settings, or
retrieval indexes. If a compatibility adapter was added, remove it with the
grouped presentation code so callers return to the prior flat representation.
