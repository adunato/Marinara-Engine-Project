# CR060 Implementation Plan - Simplified `/scene` Command

_Status: Draft; awaiting HLD approval._

## 1. Prerequisites

- Approve the CR060 HLD and resolve the command-input compatibility decision.
- Confirm the exact empty representation for scenario information and initial
  messages from the current command, request types, validation, and persistence
  contracts. Explicitly resolve whether “no scenario information” covers only
  `sceneScenario` or all generated metadata, including the participation guide.
- Base application work on the maintained nested `main` using
  `change/CR060-simplified-scene-command`; create the required temporary
  nested application worktree before editing application files.
- Read the current application contribution guidance and inspect the existing
  `/scene` command, Scene creation service, request schemas, persistence
  operations, authorization checks, and focused test conventions.
- Identify all supported `/scene` callers and any non-command consumers of the
  Scene creation contract before changing required fields. Record whether
  `/scene <description>` and the `/rp` alias remain supported.

## 2. Atomic tasks

1. **Contract inventory.** Trace the current `/scene` input through parsing,
   validation, authorization, Scene creation, persistence, defaults,
   relationships, and initial content creation. Record current behavior and
   compatibility constraints.
2. **Flow and empty-state decision.** Confirm and document whether the
   preferences modal/planner is bypassed or retained, whether scenario
   information means only `sceneScenario` or all generated metadata, and
   whether scenario information and initial messages are omitted, `null`,
   empty, or represented by another existing contract. Confirm the
   additive/replacement command-input form.
3. **Command adaptation.** Add the smallest compatible `/scene` input path for
   creating a content-free Scene while preserving existing input behavior where
   required by the approved contract. Do not emit the participation guide or
   assistant-opening messages unless the approved definition explicitly
   retains them.
4. **Creation-contract adaptation.** Update shared types, validation, or
   persistence mapping only if the confirmed empty representation requires it.
   Keep authorization, defaults, relationships, and atomic creation unchanged.
5. **Focused regressions.** Cover simplified creation, persisted empty content,
   existing supported syntax, invalid input, authorization failure, and
   failure atomicity.
6. **Validation and handoff.** Run focused checks, changed-surface integrity
   checks, `git diff --check`, independent review, and the staged CR workflow's
   validation and tracker updates. Decide during planning whether focused
   Playwright coverage is needed for any user-facing command entry point.

## 3. Files affected

Exact paths must be confirmed after inspecting the maintained application
branch. Expected surfaces are:

- The server command/parser or route that implements `/scene`.
- Existing Scene creation service, request schema, and shared types only where
  needed to accept the approved no-content representation.
- Scene persistence mapping/schema only if the current contract cannot already
  represent the approved empty state.
- Focused server/shared regression coverage for command and creation behavior.
- Optional focused Playwright spec if planning confirms a UI-visible command
  path needs end-to-end evidence.

No unrelated Scene generation, editing, provider, authorization, database
architecture, or message-content changes are expected.

## 4. Verification

- **Simplified command:** creates exactly one normal Scene through the existing
  lifecycle with no scenario information and zero initial messages.
- **Infrastructure preservation:** existing authorization, defaults,
  relationships, persistence, and atomicity remain intact.
- **Compatibility:** the approved existing `/scene` input form(s) retain their
  prior behavior; rejected forms report the established validation errors.
- **Failure safety:** unauthorized or invalid requests create no partial Scene
  or content records.
- **Integrity:** run focused regressions once, changed-surface typecheck/lint
  or the repository baseline appropriate to the touched files, and
  `git diff --check`.

## 5. Rollback

Revert the focused CR060 application commit(s) and remove its temporary
application worktree after successful validation. Preserve all pre-existing
Scenes, scenario data, and messages; no data migration or destructive cleanup
is expected unless the approved implementation reveals one is required.

## 6. Handoff and approval state

This plan is not implementation authorization while command-input compatibility
and the exact empty representation remain unresolved. After HLD approval,
implementation, independent review, validation, local integration, and tracker
updates remain to be completed on the dedicated CR060 application branch.
