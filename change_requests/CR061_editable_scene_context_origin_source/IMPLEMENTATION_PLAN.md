# CR061 Implementation Plan - Editable Scene Context and Origin Source

_Status: Approved; implementation pending._

## 1. Prerequisites

- Use nested application `main` containing CR059 and CR060; do not alter the
  parent documentation from the application worktree.
- Create the dedicated nested application worktree and branch
  `change/CR061-editable-scene-context-origin-source` from local `main`.
- Read application contribution guidance and, before any client edit, the
  client instruction file.
- Trace the current `/scene` and `/rp` dispatcher, preferences modal,
  simplified create request, planner-backed create path, `sceneSystemPrompt`
  editor, Scene origin/lifecycle persistence, and CR059 source relation/compiler
  before selecting exact files.
- Confirm the existing transaction/schema boundary for Scene creation and
  source-link creation; run `pnpm db:push` only if the implementation changes
  or verifies the relation schema.
- Agree during validation whether focused Playwright E2E coverage is wanted.

## 2. Atomic tasks

1. **Restore user inputs.** Reconnect `/scene [description]` and
   `/rp [description]` to the existing POV/tense/extra-instructions modal and
   preserve the established argument/error and alias behavior.
2. **Direct instruction template.** Implement one deterministic, labelled,
   escaped compiler for description, POV, tense, and extra instructions. Store
   its result in editable `sceneSystemPrompt` for simplified direct creation,
   preserving generic/default Scene instructions and omitting empty fields per
   the existing preferences contract.
3. **Direct creation boundary.** Keep simplified creation planner-free and
   zero-message. Assert no generated scenario, premise, setup, transcript, or
   initial guide/opener is persisted, while retaining Scene infrastructure and
   authorization.
4. **Origin source initialization.** During every new Scene creation, resolve
   its originating Conversation and atomically create the first directional
   CR059 source link. Reuse server authorization/access and relation
   validation; preserve the existing Scene origin/lifecycle link and avoid
   reciprocal mutation.
5. **Live origin context.** Route Scene normal generation through CR059's
   source compiler for the persisted origin source and ensure context is
   transient, visible-message-only, source-attributed, sanitized, current-day,
   and source-local timezone/rollover aware.
6. **Planned Scene deduplication.** Stop newly planned Scenes from persisting
   the duplicate generated bounded `sceneConversationContext` once the origin
   source is established. Preserve other planner-generated metadata, messages,
   and safe reads for existing Scenes.
7. **Editable settings copy.** Update Scene instruction help text/labels to
   describe user-authored editable direction and its additive role with the
   generic instructions.
8. **Focused regressions.** Add or update client/server/shared tests for modal
   inputs, template escaping/omission, planner bypass, zero direct messages,
   no generated metadata, source-link atomicity/directionality, live compiler
   behavior, planned-scene deduplication, legacy compatibility, and flow
   isolation.
9. **Validation and handoff.** Run focused regressions, changed-surface
   checks, `pnpm check`, any required `pnpm db:push`, `git diff --check`, and
   the primary-checkout production build after integration. Complete review,
   validation, local merge, tracker update, and worktree cleanup. Add focused
   Playwright coverage only if agreed.

## 3. Expected files and surfaces

Exact paths require code inspection during implementation. Expected categories
are:

- Client slash-command dispatcher and Scene creation/preferences modal helper.
- Client Chat Settings Scene instruction editor and explanatory copy.
- Shared Scene-create request/preferences types and template contracts.
- Server Scene creation/origin resolution and transaction boundary.
- CR059 directional source relation list/replace/create operations and Scene
  generation source compilation seam.
- Planner-backed Scene creation normalization that currently writes
  `sceneConversationContext`, with compatibility reads for existing Scenes.
- Focused server/shared/client regression scripts and optional CR061 E2E specs
  under the repository's change-request test conventions.
- Relevant user-facing command/settings documentation only if required.

No unrelated provider, memory, summary, lorebook, release, or schema changes
are expected beyond the approved source-link atomicity contract.

## 4. Verification and acceptance cases

- **User context:** description, POV, tense, and extra instructions survive
  `/scene` and `/rp`, are labelled/escaped in `sceneSystemPrompt`, omit empty
  fields correctly, and are editable in Chat Settings.
- **Simplified command:** direct creation bypasses the planner, creates zero
  messages, and persists no generated scenario/premise/setup/context metadata.
- **Origin link:** each new Scene with an origin Conversation gets exactly one
  directional Scene-to-Conversation CR059 source link; source list editing can
  remove/replace it and never mutates the source chat.
- **Live source context:** normal Scene generation resolves current visible
  source messages through CR059 with attribution, sanitization, hidden-message
  exclusion, source-local logical-day boundaries, and deterministic overflow.
- **Planned Scene compatibility:** new planned Scenes omit duplicate
  `sceneConversationContext` persistence but retain other planner output and
  initial messages; existing legacy Scenes still read safely.
- **Infrastructure:** authorization, participant/persona/connection copying,
  lorebooks, linkage, active state, failure handling, and unrelated Scene
  flows remain unchanged.
- **Checks:** focused regressions, schema verification if needed, changed
  surface checks, `pnpm check`, `git diff --check`, and primary `pnpm build`
  after integration provide exact evidence.

## 5. Rollback

Revert focused CR061 application commit(s) and retire its temporary worktree.
Preserve all existing Scene records, messages, prompts, source chats, and
legacy context. If relation cleanup is needed, remove only CR061-created
directional links through a reviewed bounded operation; never delete source
chat data.

## 6. Handoff

The approved design and implementation baseline are ready for the dedicated
CR061 application branch. Independent review, validation, local integration,
tracker updates, and worktree cleanup remain pending.

