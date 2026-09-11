# CR060 Implementation Plan - Simplified `/scene` Command

_Status: Approved; ready for implementation._

## 1. Prerequisites

- Use the approved CR060 HLD and work from the maintained nested `main` on
  `change/CR060-simplified-scene-command`.
- Create the required temporary nested application worktree before editing
  application files; keep these parent CR documents in the parent repository.
- Read the current application contribution guidance and the client
  instructions before client edits.
- Trace the current slash-command dispatcher/generation helper, Scene-create
  request and shared types, server create route, authorization boundary, and
  focused test conventions before editing.
- Preserve existing planner-backed and other Scene creation flows; this CR
  changes only argument-free `/scene` and `/rp` dispatch.

## 2. Atomic tasks

1. **Command contract.** Update the client slash-command dispatch/generation
   helper so argument-free `/scene` and `/rp` go directly to Scene creation,
   while supplied arguments use the existing command usage/error convention and
   have no creation side effect.
2. **Direct create request.** Shape the direct Scene-create request and shared
   types to carry the approved no-content intent, changing server route
   normalization only as necessary. Do not broaden or redesign the create API.
3. **Preserve creation infrastructure.** Route the direct request through the
   existing authorization and creation lifecycle, retaining participant,
   persona, and connection copying, lorebook inheritance, Scene linkage,
   active-Scene behavior, persistence, and default system-prompt handling.
4. **Suppress generated content.** Ensure the direct path stores no generated
   scenario, premise, setup, or context metadata and creates zero messages. In
   particular, do not create the guide narrator or assistant-opening message.
5. **Focused regressions.** Add or update client and server/integration tests
   for both commands, argument rejection, authorization, preserved
   infrastructure, no metadata, zero messages, failure atomicity, and an
   unaffected planner-backed or other Scene flow.
6. **Documentation and validation.** Update only relevant user-facing command
   documentation if required. Run focused integration/regression checks,
   `pnpm check`, and `git diff --check`; then complete independent review and
   staged CR validation. After implementation, ask the user whether focused
   Playwright E2E coverage should be added for slash-command behavior.

## 3. Files affected

Exact paths must be confirmed from the maintained application branch. Expected
surfaces are:

- Client slash-command dispatch and Scene creation/generation helper.
- Scene-create request/shared types.
- Server Scene-create route normalization only if required by the direct
  request contract.
- Focused client/server/integration regression coverage.
- Relevant user-facing command documentation, only if needed.

Do not change the preferences modal/planner implementation, unrelated Scene
flows, Scene persistence architecture, authorization policy, providers,
database schema, or message behavior outside the approved direct command path.

## 4. Verification and acceptance cases

- **Argument-free `/scene`:** one authorized Scene is created directly; no
  preferences modal or LLM planner call occurs.
- **Argument-free `/rp`:** produces the same direct behavior as `/scene`.
- **Arguments supplied:** `/scene <argument>` and `/rp <argument>` follow the
  existing usage/error convention and create no Scene or related records.
- **No generated content:** the direct Scene has zero messages, no guide
  narrator, no assistant opener, and no generated scenario/premise/setup/
  context metadata.
- **Infrastructure preserved:** authorization, participant/persona/connection
  copying, lorebook inheritance, linkage, active-Scene behavior, persistence,
  and default system-prompt behavior remain correct.
- **Failure safety:** unauthorized or failed requests retain current errors and
  leave no partial Scene or message records.
- **Flow isolation:** an existing planner-backed or other Scene creation path
  retains its prior behavior.
- **Checks:** run focused integration/regression validation, `pnpm check`, and
  `git diff --check` once each, recording exact outcomes.

## 5. Rollback

Revert the focused CR060 application commit(s) and remove its temporary
application worktree after successful validation. Preserve all existing Scene
records, metadata, and messages; no destructive migration or cleanup is
expected.

## 6. Handoff

The approved contract is ready for implementation on the dedicated CR060
branch. Independent review, validation, local integration, tracker updates,
and worktree cleanup remain required. Because this is user-facing behavior,
discuss focused Playwright E2E validation with the user after implementation;
do not assume broad E2E coverage without that agreement.
