# CR045 Implementation Plan — Integrate Character Emotion CRs on Staging

## Status

Intake / worktree preparation. This plan records the later implementation
work; it does not create an application worktree or change `staging`.

## Prerequisites

- Confirm the application repository has the intended `staging` commit
  `80f688df25b691ab3dc602c0c33470d32bf6124b` available locally.
- Create the dedicated temporary worktree and branch
  `change/CR045-character-emotions-staging-integration` from that commit in
  the Worktree stage.
- Read the current staging contribution guidance and inspect the source CR035
  and CR041 artifacts before porting.
- Keep the primary application checkout, staging branch, and unrelated user
  work untouched.

## Atomic tasks

1. Create/adopt the isolated CR045 application worktree from `staging`.
2. Compare CR035's implementation to staging and port its existing behavior,
   adapting only moved or renamed integration points.
3. Verify the CR035 port preserves native expression management, configured
   emotion state handling, next-turn conditionals, per-swipe avatar behavior,
   and existing fallback behavior.
4. Compare CR041's implementation to the ported CR035 contracts and port its
   existing per-message generation-emotion persistence and display behavior.
5. Resolve shared types, serialization, generation-route, rendering, editor,
   settings, and policy conflicts as required by the current staging code,
   without changing the source CR behavior.
6. Inspect the focused diff and run proportionate CR035/CR041 regression and
   staging-baseline checks.
7. Commit the completed application branch. Leave it unmerged and unpublished
   while staging testing continues.

## Planned application areas

Exact files must be confirmed in the isolated worktree. Expected areas are:

- current server generation routes and post-generation expression handling;
- shared chat/message types and serialization used by CR035 and CR041;
- current conversation/roleplay message rendering and swipe state;
- current character expression/emotion editor and settings surfaces;
- current staging policy/capability integration points;
- focused regression tests for expression/emotion and generation-label behavior.

Parent records are this CR folder and the corresponding row in
`change_requests/tracker.md`.

## Verification

- Confirm branch ancestry is the stated staging commit.
- Run focused CR035 and CR041 regression checks after the port.
- Run the smallest current-staging baseline check that covers the changed
  server/client/shared surfaces; use the repository's broader check when the
  port is substantive or cross-cutting.
- Inspect `git diff --check` and the final application diff.
- Record any unavailable manual or provider-backed checks without substituting
  unrelated evidence.

No merge into staging, remote push, or publish is part of this plan.

## Rollback

Before merge, discard the isolated CR045 branch/worktree or revert its focused
application commit. Do not reset, rewrite, or modify `staging`; leave the
completed CR035 and CR041 source records unchanged.

## Corrective amendment — 2026-09-11

### Status and prerequisite approval

CR045 is merged into `main`; this is a corrective plan for its integrated
emotion handoff/UI regression. CR035 remains the fallback/inheritance
contract, and CR041 remains the per-message display contract. Obtain explicit
HLD approval before implementation. Do not alter the historical intake plan
above.

### Prerequisites

- Confirm the application change is performed in a dedicated CR045 worktree
  and does not modify the primary checkout or unrelated user work.
- Inspect the current generation request/response handoff, expression
  persistence, message-level emotion resolution, UI label resolution, and
  swipe isolation before selecting the implementation seam.
- Treat folded commit `95f12b8da` as the regression origin: it made the UI
  prefer post-generation `characterEmotions` instead of CR041's
  `generationCharacterEmotions`.
- Resolve the open race-handling choice before coding: await the in-flight
  expression result server-side (recommended), or block a new turn until the
  result is persisted. Either choice must leave abort/failure behavior
  lossless for the latest valid prior state.

### Atomic corrective tasks

1. Restore message rendering/UI selectors so the current message displays only
   `generationCharacterEmotions`, the state actually used to generate it;
   never use the post-generation next-turn state as that label.
2. Centralize or update next-prompt emotion resolution so a valid
   `characterEmotions` value wins, while unavailable, invalid, aborted,
   failed, or in-flight evaluation inherits the latest valid prior
   `generationCharacterEmotions` history and uses the card default only when
   no valid history exists.
3. Implement the approved in-flight handoff strategy, ensuring response-ready
   UI/unlock timing cannot cause the next request to observe an empty state.
4. Preserve prior valid state when expression evaluation is aborted or fails;
   prevent stale late completions from clearing or overwriting newer state.
5. Verify swipe/regeneration isolation and multi-character keying so each
   message/character reads and displays only its own effective state.
6. Add focused regression tests for display-vs-next-state semantics, valid
   next-state precedence, fallback inheritance, abort/failure/in-flight
   behavior, stale completion protection, and swipe isolation.
7. Run focused checks, inspect the diff, and commit the approved corrective
   application change before any normal merge/ship decision.

### Planned affected files and surfaces

Exact paths must be confirmed in the implementation worktree. Planned areas:

- server generation route/service and expression post-processing/handoff;
- shared message and emotion-state types/serialization;
- client roleplay message label/emotion selectors and prompt assembly;
- swipe/regeneration state handling and character-keyed state resolution;
- focused unit/integration tests for the resolver and expression lifecycle;
- CR-specific Playwright spec under
  `Marinara-Engine/tests/e2e/specs/change-requests/CR045/` if E2E is approved.

### Verification

- Assert that a message generated with emotion A displays A even when its
  post-generation next state is B.
- Assert that the following prompt uses valid B; when B is absent, malformed,
  aborted, failed, or pending, assert inheritance of the latest valid A; use
  the card default only with no valid history.
- Exercise response-ready/unlock-before-expression completion and the chosen
  handoff strategy, including cancellation and stale completion ordering.
- Exercise swipes/regenerations and multiple characters to prove state
  isolation.
- Run the smallest focused server/client/shared checks that cover these paths,
  then the repository baseline check required for the substantive change.
  Capture any approved E2E evidence and relevant logs; do not claim checks not
  run.

### Rollback

Revert the focused corrective commit or remove the isolated corrective
worktree before integration. Preserve CR035/CR041 source records and the
merged CR045 history; do not reset shared branches or discard unrelated work.

### E2E decision note

This is behavior-bearing roleplay work, so agree with the user on focused
Playwright E2E validation before implementation. If approved, cover the
visible current-message label, next-turn conditional flavour, aborted or
delayed expression evaluation, and swipe isolation. If not approved, record
that decision and retain the focused automated regression coverage.
