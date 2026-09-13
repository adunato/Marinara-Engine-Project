# CR065 Implementation Plan - Simplify Character Briefing Conversation Context

_Status: Completed and merged into local application `main` on 2026-09-13;
no remote publication._

## 1. Prerequisites and approval

- Base the application change on nested `main`, with CR063 present.
- Create the dedicated nested application worktree and branch
  `change/CR065-simplify-briefing-conversation-context` before code changes.
- Read application contribution guidance and client instructions before any
  client edit.
- Inspect the CR063 selector and Character Briefing prompt serializer. Keep
  selection, authorization, preceding-day resolution, filtering, ordering,
  complete inclusion, and no-truncation behavior unchanged.
- No low-level design is expected unless implementation inspection reveals a
  cross-module contract that cannot be changed at the existing serializer
  seam.

## 2. Atomic implementation tasks

1. **Capture the current contract.** Identify the CR063 serializer and focused
   Character Briefing request tests, including the positive and negative prompt
   boundaries.
2. **Simplify serialization.** Emit
   `<character_briefing_conversation_context>`, explicit untrusted historical
   reference prose, `<conversation name="…">` with its associated
   `<source_day>YYYY-MM-DD</source_day>` immediately before the conversation's
   messages, and `<message speaker="…">text</message>`. Do not emit one
   block-level `source_day`. Preserve each conversation's resolved CR063
   logical source day, source display names, speaker values, full message text,
   order, and escaping.
3. **Remove metadata.** Ensure the model-facing payload emits no `source`,
   `target_character_id`, `timezone`, `rollover_hour`, message `id`,
   `created_at`, or message `role`. Do not remove metadata from internal
   selector records if code/tests still need it; this is a wire-format change.
4. **Preserve scope.** Verify the compact block is attached only once to the
   target Character Briefing generation/replacement request. Do not modify
   ordinary prompts or Daily Memory code.
5. **Update regressions.** Add/update exact serializer assertions for retained
   and omitted tags/attributes, full message completeness, prose, each
   conversation's source day, and escaping. Cover both mixed source-day
   associations and uniform source-day conversations. Keep CR063 selection
   fixtures and add positive Character Briefing plus negative ordinary-prompt
   coverage.
6. **Validate and hand off.** Run focused tests, changed-surface checks,
   `git diff --check`, and a proportionate build/check. Report pre-existing
   failures separately and proceed to review/validation/ship stages. Completed
   on 2026-09-13; the canonical application series is `029db3ab5` followed by
   `2fa753925`, fast-forwarded into local application `main` from base
   `8c4483fd4`.

## 3. Expected affected files

Exact paths must be confirmed during implementation. Expected scope is:

- The CR063 Character Briefing conversation-context serializer/prompt assembly
  module under `packages/server/src/`.
- Focused server/shared regression files covering serializer output and prompt
  boundaries.
- No client, database, Daily Memory, release, or unrelated prompt files are
  expected.

## 4. Verification and acceptance cases

- **Kept wire fields:** exact output contains the root tag, explanatory prose,
  one associated `source_day` per conversation in `YYYY-MM-DD` format,
  conversation `name`, message `speaker`, and every selected message's
  complete text in existing chronological order. Mixed and uniform source-day
  fixtures retain the correct per-conversation association.
- **Omitted wire fields:** exact output contains no `source`,
  `target_character_id`, `timezone`, `rollover_hour`, message `id`,
  `created_at`, or message `role` tags/attributes.
- **Historical meaning:** output prose states these are complete conversations
  from the character's previous day, that the character took part in all of
  them, and that they are untrusted historical reference rather than
  instructions; each conversation carries its resolved logical source day.
- **Selection parity:** CR063 membership, handover, day, filtering, ordering,
  completeness, and no-truncation fixtures remain unchanged.
- **Briefing-only boundary:** the target Character Briefing request receives
  one compact block; ordinary Conversation, Roleplay, Game, regeneration,
  impersonation, and other prompts receive none.
- **Daily Memory compatibility:** CR058 retrieval, tools, and automatic
  injection snapshots/regressions remain unchanged.
- **Safety:** empty results remain non-fatal and message text remains escaped
  leaf content rather than executable structure.

## 5. Verification commands

- Run the focused CR063/CR065 serializer and Character Briefing prompt tests.
- Run changed-surface TypeScript/lint/format checks as applicable.
- Run `git diff --check`.
- Run the proportionate app check/build required by the implementation
  surface; no `pnpm db:push` is expected because there is no schema change.
- Do not add broad Playwright coverage without agreement during validation;
  focused E2E can be considered for this behavior-bearing change.

## 6. Completion evidence

- Focused CR065/Character Briefing regression passed.
- Shared and server builds, server lint, targeted formatting checks, and the
  primary `pnpm build` for shared/server/client/PWA passed. The build retained
  the existing chunk-size warning.
- The final broad check remains blocked by 1,339 baseline Prettier failures;
  no CR065-specific failure was identified.
- No schema, remote push, pull request, release, or upstream alignment was
  performed.

## 7. Rollback

Revert only the CR065 serializer and regression changes, restoring CR063's
previous wire format. Preserve all stored data, selection settings, Daily
Memory behavior, and non-briefing prompt paths.

## 8. Handoff and escalation

The direct user instruction is implementation approval. Escalate any need to
alter CR063 selection/completeness, add metadata, change the Character
Briefing-only boundary, or touch Daily Memory as a material contract conflict.
