# CR062 - Character Briefing Injection Toggle and Editable Latest Briefing

_Status: Implemented and independently validated in application commit `4f8bb0265`; fast-forwarded into local nested application `main` and built successfully. No remote publication or release._

## 1. Problem

CR044 added a persisted, character-owned Latest Briefing and Conversation
injection, and CR056 extended the same additive context to applicable Roleplay
responses. The current Character Briefing state, patch/API contract, storage
schema, and editor have no way to disable that context selectively. The
generation helper therefore injects whenever `latestBriefing` is non-empty,
even when a user wants to retain the briefing for later use without sending it
on every turn. The latest briefing is also currently render-only: users cannot
correct or refine the stored text before it is injected.

## 2. Goals

- Add one persisted per-character boolean controlling Character Briefing
  context injection.
- Let users edit the latest stored briefing in the existing Character Briefing
  editor and persist it with the existing Save action.
- Pass the saved edited text to injection whenever the setting is enabled and
  the text is non-empty, preserving multiline content exactly.
- Preserve existing behavior for every existing record: a missing field
  resolves to enabled (`true`).
- Add a saved toggle to the existing Character Briefing editor and expose it
  through the existing shared state, patch, and API response.
- Make an explicit `false` suppress additive Character Briefing context in
  both Conversation and applicable Roleplay generation, without deleting or
  changing the stored `latestBriefing`, source template, or generation state.
- Preserve manual edits when saving configuration. A later successful
  briefing generation intentionally replaces the edited value with its newly
  generated result, as it does the latest briefing today.
- Keep CR044 authoring/generation and CR056 Roleplay targeting semantics
  unchanged apart from the shared gate.

## 3. Scope and non-goals

### In scope

- The `character_briefings` persisted row and its file-native compatibility
  migration/defaulting behavior.
- Manual editing and persistence of the existing `latestBriefing` text,
  including explicit clearing through the existing Save action.
- Shared Character Briefing state and patch schemas.
- Character Briefing GET/PATCH response and request handling.
- The shared `appendCharacterBriefingContext` gate used by Conversation and
  Roleplay generation.
- A saved on/off control in `CharacterBriefingTab`, its query/mutation state,
  and required localized label/help text.
- A controlled latest-briefing textarea initialized from stored state and
  wired to the existing Save action and Generate pre-save path.
- Focused storage, API, context, and UI regression coverage.

### Out of scope

- Changes to the automatic briefing-generation algorithm or its publication
  lifecycle beyond the existing intentional replacement of an edited latest
  briefing by a successful Generate operation.
- A separate editor or save flow for historical/generated briefings.
- Changing briefing source-template parsing, Daily Memory retrieval,
  provider/reasoning settings, finalization, target resolution, or prompt
  ordering.
- A separate per-mode toggle; this CR intentionally controls both Conversation
  and Roleplay injection with one character-owned setting.
- Changes to unrelated character settings, database backends, release
  metadata, or broad E2E coverage unless validation separately agrees to it.

## 4. Base and branch intent

- Application base: local nested `main`, containing the merged CR044 Character
  Briefing and CR056 Roleplay injection behavior.
- Planned application branch: `change/CR062-character-briefing-injection-toggle`.
- Parent CR documentation remains in this repository; implementation must use
  a dedicated nested application worktree after approval.

## 5. Proposed solution

### Persisted setting and compatibility

Add a non-null boolean column to the `character_briefings` file table with a
default of `true`. The established Character Briefing code currently has no
persisted boolean naming pattern to copy, so the canonical field name must be
verified against nearby application conventions before implementation;
`injectionEnabled` is the neutral working label used in this proposal, not an
approved schema contract. The final name must be used consistently in the
schema, storage row, shared type, patch, API, UI, and tests.

Retain the existing `latestBriefing` text field and verify its established
file-storage text/enum convention before implementation. The persisted text
must remain the canonical value used by the editor and injection. A
configuration patch may omit `latestBriefing` to preserve the stored text, or
provide a string, including an explicit empty string, to replace or clear it.
Saving a manual edit must not change `latestGeneratedAt`, source, connection,
or other generation metadata. The existing Generate flow pre-saves the edited
value, then a successful generation intentionally replaces it with the new
generated result; a failed generation leaves the pre-saved edit intact.

Existing rows that lack the new field must read as `true` and be eligible for
one-way normalization/materialization on the next safe file-store write. A
present `false` is the only disabling value; malformed or absent legacy data
must not turn existing briefings off. Fresh rows and the empty state also
default to `true`. The migration is additive and must preserve
`latestBriefing`, including when configuration is saved while injection is
disabled.

### API, context, and UI

Extend `CharacterBriefingState` and `CharacterBriefingPatch` with the verified
boolean field and optional `latestBriefing` patch field, and return the latest
text and toggle from the existing GET/PATCH endpoints. Storage save logic must
distinguish an omitted `latestBriefing` (preserve) from an explicit empty
string (clear), while also preserving the prior toggle when its patch field is
omitted. The route must validate the boolean and text shape and retain the
existing character/connection checks.

At the existing `appendCharacterBriefingContext` seam, deduplicate and resolve
targets as today, then append a block only when the persisted setting resolves
to enabled **and** `latestBriefing` is non-empty. The helper is used by both
Conversation and Roleplay call sites; no caller may bypass the gate, and a
disabled setting must not prevent ordinary generation or delete data. The
block content must be the saved latest text, including user edits and
multiline formatting.

Add a clearly labelled saved toggle and controlled latest-briefing textarea to
`CharacterBriefingTab`, hydrate both from the GET result, and include both in
the existing Save action and Generate pre-save persistence path. The control
must make the saved state visible, must not clear the latest briefing when
turned off, and must allow an explicit empty edit to clear it. Update the
React Query/API patch contract and localization as needed. On successful
Generate, refresh the textarea with the intentionally replacement generated
result.

## 6. Invariants and acceptance expectations

- Existing records and newly created records inject exactly as before unless
  the user explicitly saves `false`.
- `false` blocks Character Briefing context in Conversation and Roleplay, for
  all targets, while `latestBriefing` remains readable and intact.
- `true` or missing/invalid legacy values preserve the current non-empty
  briefing behavior, including target deduplication and optional-context error
  handling.
- The setting is character-owned, persists across reloads, is returned by
  GET/PATCH, and can be changed through the editor's saved control.
- The latest briefing is editable, persists through Save and reload, preserves
  multiline text, and is the exact text supplied to injection when enabled.
- A toggle-only save preserves the latest briefing, and an explicit empty
  latest-briefing patch clears it without changing generation metadata.
- Briefing generation and publication can still run while injection is off;
  disabling injection is not disabling authoring or storage.
- A successful Generate intentionally replaces a pre-saved manual edit; a
  failed Generate does not lose that edit.
- No other prompt sources, mode routing, provider settings, or Roleplay
  context semantics change.

## 7. Risks and mitigations

- **Migration default drift:** old file rows may omit the field. Use a schema
  default plus read-time `true` fallback and test first-load/next-write
  normalization; never interpret absence as false.
- **Consumer omission:** Conversation and Roleplay currently share a helper,
  but every call site must be inventoried and covered so no injection path
  bypasses the gate.
- **Data loss on patch:** preserve `latestBriefing` and all unrelated fields in
  storage update tests, especially when only the toggle changes. Distinguish
  omitted `latestBriefing` from an explicit empty string so Save cannot erase
  an edit accidentally.
- **Save failure or stale local state:** report the existing mutation failure,
  keep the controlled editor state intact, and rehydrate from the server only
  after a successful save; cover edit-save-reload and retry behavior.
- **Generate race/replacement:** the Generate pre-save and generated-result
  update can race with another save. Keep the existing mutation sequencing,
  define the successful generated result as the intentional winner, and test
  that a failed generation leaves the edit intact.
- **UI/API mismatch:** exercise GET, PATCH, reload, and saved-toggle behavior
  using the shared contract so stale local state cannot imply a saved value.
- **Naming incompatibility:** resolve the final field name against established
  persisted-boolean conventions before changing the schema; do not silently
  ship the working label if it conflicts.

## 8. Validation

- Add file-store/storage regressions for fresh defaults, legacy rows missing
  the field, explicit false, normalization/materialization, patch preservation,
  unchanged briefing content, manual edit persistence, explicit clearing, and
  generation metadata preservation.
- Add API/shared contract regressions for GET/PATCH serialization, optional
  `latestBriefing` behavior (omitted versus empty), boolean/text validation,
  multiline round-tripping, and generation-independent persistence.
- Add context regressions proving enabled/missing values inject in Conversation
  and Roleplay, false values inject nowhere, empty briefings remain absent,
  and target deduplication/error isolation remain unchanged.
- Add focused client coverage for toggle and textarea hydration, edit-save-
  reload persistence, toggle-only save preserving text, explicit clear,
  multiline preservation, and Generate pre-save/replacement behavior; include
  the localized label/help contract if the project test surface supports it.
- Run the focused server/shared/client checks, changed-surface lint/typecheck,
  `git diff --check`, and `pnpm check` as proportionate. Run `pnpm db:push`
  only if implementation discovers an external schema boundary; the current
  application uses file-backed storage, so a file-native migration regression
  is the expected schema evidence. Discuss focused Playwright coverage for
  the saved editor toggle before validation.

Validation record: independent review found no substantive defect. The focused
regression passed (1/1), client/server/shared lints passed, and `git diff
--check` passed. `pnpm db:push` was not applicable because the application has
no such script or Drizzle workflow. The broad `pnpm check` remains limited by
1,333 unrelated pre-existing formatting failures and was not rerun for this
validation pass.

## 9. Rollback

Revert the focused CR062 application commit(s) and retire its temporary
worktree. Keep all existing Character Briefing rows and `latestBriefing`
content; rollback must not perform destructive cleanup. Because the field is
additive, a reverted reader may ignore the setting while retaining the stored
briefing data; any compatibility cleanup would require a separately reviewed
bounded migration and is not part of this CR.

## 10. Handoff

The canonical application commit `4f8bb0265` was fast-forwarded into local
nested `main` from `0c5291df3`. The replay contract is recorded in
`ALIGNMENT.md`; no remote push, pull request, or release was requested.
