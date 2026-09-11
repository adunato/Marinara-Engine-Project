# CR062 Implementation Plan - Character Briefing Injection Toggle

_Status: Proposed; not approved for implementation._

## 1. Prerequisites and approval gate

- Obtain approval for the CR062 HLD and this implementation plan before
  creating an application worktree or changing product code.
- Use nested application `main`, which contains merged CR044 and CR056, and
  create the dedicated branch/worktree
  `change/CR062-character-briefing-injection-toggle` only after approval.
- Read application contribution guidance and, before any client edit, read
  `Marinara-Engine/packages/client/.instructions.md`.
- Verify the canonical persisted-boolean naming convention. The documents use
  `injectionEnabled` as a neutral working label only; replace it everywhere
  with the verified name if the established convention differs.
- Inventory every `appendCharacterBriefingContext` consumer and confirm the
  current Conversation and Roleplay call sites before selecting final edits.
- Determine whether file-native schema defaults/normalization alone persist
  the additive field or whether a targeted `character_briefings` row
  migration hook is required. Do not introduce a SQL migration for the
  current file-backed store without evidence of a SQL boundary.

## 2. Atomic implementation tasks

1. **Persisted field and migration.** Add the verified boolean field to
   `character_briefings` with a true default. Ensure fresh rows and
   `emptyCharacterBriefing` resolve true, legacy rows missing the field resolve
   true, and the file store materializes the default on a safe subsequent
   write when its normalization contract requires it. Preserve all briefing
   columns and test malformed/absent legacy values as enabled.
2. **Storage mapping and patch merge.** Extend
   `character-briefings.storage.ts` row mapping, empty state, configuration
   save, and generated-publication merge so a toggle-only save never changes
   `latestBriefing`, source template, timestamps beyond the existing update,
   or generation state. An omitted patch field must preserve the stored value.
3. **Shared contracts.** Extend
   `packages/shared/src/types/character-briefing.ts` and
   `packages/shared/src/schemas/character-briefing.schema.ts` with the
   verified boolean and optional PATCH validation. Keep the field required in
   returned state and default-compatible at runtime.
4. **Server/API contract.** Update
   `packages/server/src/routes/character-briefing.routes.ts` only as needed to
   pass the new validated patch through the existing GET/PATCH path. Preserve
   character existence checks and connection validation, and prove the field
   round-trips without affecting Generate.
5. **Generation gate.** Update
   `packages/server/src/services/generation/character-briefing-context.ts`
   so only an explicitly enabled state with a non-empty Latest Briefing emits
   a block. Confirm both `generate.routes.ts` Conversation and Roleplay seams
   use this helper, retain deduplication and optional-context error handling,
   and do not alter target resolution, block format, or ordering.
6. **Saved editor toggle.** Update
   `packages/client/src/lib/character-briefing-api.ts`,
   `packages/client/src/hooks/use-character-briefing.ts`, and
   `packages/client/src/components/characters/CharacterBriefingTab.tsx` to
   hydrate, edit, and save the setting. Include the setting in the existing
   Generate pre-save path so generation cannot silently revert it. Add the
   required `locales/en.json` label/help copy and preserve existing controls.
7. **Focused regressions.** Add or update server/storage/shared tests for
   defaulting, migration, patch preservation, API round-trip, and enabled vs
   disabled Conversation/Roleplay context. Add client tests for hydration and
   saved toggle behavior where the existing test harness supports the tab.
8. **Validation and handoff.** Run focused regressions and changed-surface
   checks, inspect the final diff, run `pnpm check` proportionately, and run
   `pnpm db:push` only if a real external schema is identified. Agree on
   focused Playwright coverage for the editor toggle, then complete review,
   validation, local integration, tracker update, and worktree cleanup through
   the later CR stages.

## 3. Affected files and modules

Expected implementation surfaces (exact paths may be adjusted only after the
approved code inspection) are:

- **Persistence/migration:**
  `packages/server/src/db/schema/character-briefings.ts`, and the
  file-native normalization/migration path in
  `packages/server/src/db/file-backed-store.ts` only if required to persist
  legacy-row defaults.
- **Server storage/API:**
  `packages/server/src/services/storage/character-briefings.storage.ts` and
  `packages/server/src/routes/character-briefing.routes.ts`.
- **Shared contract:**
  `packages/shared/src/types/character-briefing.ts` and
  `packages/shared/src/schemas/character-briefing.schema.ts`.
- **Context consumers:**
  `packages/server/src/services/generation/character-briefing-context.ts` and
  its Conversation/Roleplay call sites in
  `packages/server/src/routes/generate.routes.ts` (gate at the shared helper;
  caller behavior should remain unchanged).
- **Client:**
  `packages/client/src/lib/character-briefing-api.ts`,
  `packages/client/src/hooks/use-character-briefing.ts`,
  `packages/client/src/components/characters/CharacterBriefingTab.tsx`, and
  the relevant `packages/client/src/localization/locales/en.json` entries.
- **Tests:** existing Character Briefing storage/API/context/client
  regression surfaces, plus a CR-specific focused regression only where the
  repository's established test conventions require a new file. Optional
  Playwright coverage belongs under the CR-specific E2E convention only after
  agreement.

No provider, Daily Memory, Roleplay target, release, or unrelated database
module should change.

## 4. Verification and acceptance cases

- **Migration/default:** a fresh record reports enabled; a legacy JSON row
  without the field reports enabled and remains enabled after reload; an
  explicit false remains false after restart; no latest briefing text is
  removed.
- **API/storage:** GET returns the setting; PATCH accepts true/false and
  rejects non-boolean values; omitted toggle patches preserve the prior value;
  toggling does not alter source template or latest briefing; Generate still
  publishes while disabled.
- **Conversation context:** enabled and legacy records with non-empty latest
  briefings emit the existing block; disabled records emit no briefing block;
  empty/missing latest briefings remain absent; duplicate targets and storage
  errors retain current behavior.
- **Roleplay context:** the same enabled/disabled assertions hold at the CR056
  Roleplay path, without changing target filtering, attribution, or other
  context sources.
- **Client:** editor hydration reflects saved state, Save round-trips the
  toggle, Generate pre-saves it, reload retains it, and the latest briefing
  remains visible while disabled.
- **Integrity:** run focused tests, changed-surface TypeScript/lint, `pnpm
  check` as proportionate, and `git diff --check`. Record `pnpm db:push` as
  not applicable unless a non-file-backed schema is discovered. Build the
  primary nested checkout only after integration for manual validation.

## 5. Rollback

Revert the focused CR062 application commit(s) and remove its temporary
worktree after validation. Preserve every existing `character_briefings` row,
including latest briefing content and the additive toggle field. Do not run a
destructive data cleanup; an old reader may safely ignore the additive field.

## 6. Handoff and approval status

This is an actionable proposed plan for CR062, but implementation is blocked
until the HLD and plan are approved and the persisted field name is verified.
After approval, the implementation worker owns only the listed application
surfaces; any schema boundary or shared-contract conflict must be escalated
before changing scope.
