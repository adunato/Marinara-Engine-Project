# CR062 - Character Briefing Injection Toggle

_Status: Planning; approval required before implementation._

## 1. Problem

CR044 added a persisted, character-owned Latest Briefing and Conversation
injection, and CR056 extended the same additive context to applicable Roleplay
responses. The current Character Briefing state, patch/API contract, storage
schema, and editor have no way to disable that context selectively. The
generation helper therefore injects whenever `latestBriefing` is non-empty,
even when a user wants to retain the briefing for later use without sending it
on every turn.

## 2. Goals

- Add one persisted per-character boolean controlling Character Briefing
  context injection.
- Preserve existing behavior for every existing record: a missing field
  resolves to enabled (`true`).
- Add a saved toggle to the existing Character Briefing editor and expose it
  through the existing shared state, patch, and API response.
- Make an explicit `false` suppress additive Character Briefing context in
  both Conversation and applicable Roleplay generation, without deleting or
  changing the stored `latestBriefing`, source template, or generation state.
- Keep CR044 authoring/generation and CR056 Roleplay targeting semantics
  unchanged apart from the shared gate.

## 3. Scope and non-goals

### In scope

- The `character_briefings` persisted row and its file-native compatibility
  migration/defaulting behavior.
- Shared Character Briefing state and patch schemas.
- Character Briefing GET/PATCH response and request handling.
- The shared `appendCharacterBriefingContext` gate used by Conversation and
  Roleplay generation.
- A saved on/off control in `CharacterBriefingTab`, its query/mutation state,
  and required localized label/help text.
- Focused storage, API, context, and UI regression coverage.

### Out of scope

- Deleting, regenerating, rewriting, or hiding stored briefing content in the
  editor.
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

Existing rows that lack the new field must read as `true` and be eligible for
one-way normalization/materialization on the next safe file-store write. A
present `false` is the only disabling value; malformed or absent legacy data
must not turn existing briefings off. Fresh rows and the empty state also
default to `true`. The migration is additive and must preserve
`latestBriefing`, including when configuration is saved while injection is
disabled.

### API, context, and UI

Extend `CharacterBriefingState` and `CharacterBriefingPatch` with the verified
boolean field, make the PATCH field optional, and return it from the existing
GET/PATCH endpoints. Storage save logic must preserve the prior value when a
patch omits it. The route must validate a boolean and retain the existing
character/connection checks.

At the existing `appendCharacterBriefingContext` seam, deduplicate and resolve
targets as today, then append a block only when the persisted setting resolves
to enabled and `latestBriefing` is non-empty. The helper is used by both
Conversation and Roleplay call sites; no caller may bypass the gate, and a
disabled setting must not prevent ordinary generation or delete data.

Add a clearly labelled saved toggle to `CharacterBriefingTab`, hydrate it from
the GET result, include it in the existing Save and Generate persistence path,
and update the React Query/API patch contract and localization. The control
must make the saved state visible and must not clear the latest briefing when
turned off.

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
- Briefing generation and publication can still run while injection is off;
  disabling injection is not disabling authoring or storage.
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
  storage update tests, especially when only the toggle changes.
- **UI/API mismatch:** exercise GET, PATCH, reload, and saved-toggle behavior
  using the shared contract so stale local state cannot imply a saved value.
- **Naming incompatibility:** resolve the final field name against established
  persisted-boolean conventions before changing the schema; do not silently
  ship the working label if it conflicts.

## 8. Validation

- Add file-store/storage regressions for fresh defaults, legacy rows missing
  the field, explicit false, normalization/materialization, patch preservation,
  and unchanged briefing content.
- Add API/shared contract regressions for GET/PATCH serialization, optional
  patch behavior, boolean validation, and generation-independent persistence.
- Add context regressions proving enabled/missing values inject in Conversation
  and Roleplay, false values inject nowhere, empty briefings remain absent,
  and target deduplication/error isolation remain unchanged.
- Add focused client coverage for control hydration, save persistence, and
  Generate preserving the selected setting; include the localized label/help
  contract if the project test surface supports it.
- Run the focused server/shared/client checks, changed-surface lint/typecheck,
  `git diff --check`, and `pnpm check` as proportionate. Run `pnpm db:push`
  only if implementation discovers an external schema boundary; the current
  application uses file-backed storage, so a file-native migration regression
  is the expected schema evidence. Discuss focused Playwright coverage for
  the saved editor toggle before validation.

## 9. Rollback

Revert the focused CR062 application commit(s) and retire its temporary
worktree. Keep all existing Character Briefing rows and `latestBriefing`
content; rollback must not perform destructive cleanup. Because the field is
additive, a reverted reader may ignore the setting while retaining the stored
briefing data; any compatibility cleanup would require a separately reviewed
bounded migration and is not part of this CR.
