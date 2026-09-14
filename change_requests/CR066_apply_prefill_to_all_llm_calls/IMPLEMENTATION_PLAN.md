# CR066 Implementation Plan - Apply Prefill to All LLM Calls

_Status: Intake. Planning required._

## 1. Prerequisites

- Approve/refine the CR066 HLD during the Planning stage.
- Confirm the nested application `main` base and create the dedicated
  worktree/branch
  `change/CR066-apply-prefill-to-all-llm-calls` before implementation.
- Read application contribution guidance and client instructions before any
  application edit.
- Inventory the connection settings schema/defaults, client editor/API, the
  shared connection/provider request boundary, all provider serializers, and
  every internal chat/completion caller.
- Confirm the persistence mechanism and migration requirements, if any.

## 2. Atomic implementation tasks

1. **Trace current behavior.** Identify where Assistant Prefill and Assistant
   Reasoning Prefill are stored, edited, transmitted, and currently appended;
   identify the shared connection-level `chat`/`chatComplete` interface and
   any callers that bypass it.
2. **Add the connection setting.** Extend the connection model/schema,
   defaults, API payloads, and client control with a boolean whose UI label is
   exactly **Apply to all LLM calls**. Ensure existing connections default to
   the current disabled behavior unless the approved design specifies a
   migration default.
3. **Centralize injection.** Move or share the existing trailing partial
   assistant-message construction at the common connection request boundary.
   When enabled, append both configured prefill fields to every supported
   chat/completion request after workflow message assembly and before
   provider-specific serialization. Ensure it is applied once and remains
   connection-scoped.
4. **Cover all compatible callers.** Route or verify main generation, scene
   planning, scene auto-summary, Character Briefing formation, daily
   character-memory formation, and other connection-backed chat/completion
   calls through the centralized behavior. Record any non-chat interface as an
   explicit interface limitation rather than silently omitting a compatible
   caller.
5. **Preserve provider contracts.** Verify visible and reasoning prefill
   serialization for each supported provider, including providers with
   reasoning metadata or different assistant-content shapes. Preserve empty
   values, partial continuation metadata, and existing behavior when disabled.
6. **Add focused regressions.** Test setting persistence/defaults, enabled vs.
   disabled shared injection, each named workflow, at-most-once behavior, and
   representative provider payloads. Include a non-chat call proving it is
   not given an invalid assistant message.
7. **Validate and hand off.** Run focused tests, changed-surface checks, the
   proportionate application check/build, and `git diff --check`; report any
   baseline failures separately for Review and Validation.

## 3. Expected affected files and surfaces

Exact paths must be confirmed during Planning. Expected surfaces include:

- Connection settings schema/types/defaults and persistence/API handling.
- Client connection settings editor/control and its translations or labels.
- Shared server connection/provider wrapper or equivalent central chat /
  completion interface.
- Existing main-generation prefill assembly and provider-specific serializers.
- Internal scene, Character Briefing, daily-memory, and other compatible LLM
  callers only where tracing shows they bypass the shared interface.
- Focused server/client/shared regression tests for settings, shared
  injection, workflow coverage, and provider payloads.

No application files are changed during Intake. A database migration,
release-file update, or E2E spec is conditional on Planning's confirmed
implementation surface.

## 4. Verification and acceptance cases

- Existing connections load with the approved default and the exact checkbox
  label is visible/editable in connection settings.
- Disabled setting: current main-generation and all other call payloads are
  unchanged.
- Enabled setting with visible prefill: every named compatible chat/completion
  workflow receives one trailing assistant continuation containing the
  configured text.
- Enabled setting with reasoning prefill: compatible provider payloads carry
  the configured reasoning continuation with the existing partial semantics;
  providers that cannot represent it retain the documented serializer
  behavior.
- Enabled setting with both values: payloads contain both values without
  duplication or reordering of the workflow's original messages.
- Per-connection isolation: changing one connection does not affect calls
  made through another.
- Non-chat interfaces remain valid and are not passed malformed assistant
  messages.
- Focused regressions and proportionate typecheck/lint/build checks pass;
  `git diff --check` passes.

## 5. Verification commands

Planning must select exact commands after tracing the affected surfaces. At a
minimum, implementation should run focused settings/provider/workflow tests,
the applicable shared/server/client integrity checks, and `git diff --check`.
Run `pnpm db:push` if persistence uses a schema requiring verification. Add
focused Playwright coverage only after agreement during validation for this
behavior-bearing change.

## 6. Rollback

Revert the canonical CR066 application commit(s), including the setting,
persistence/API/client control, centralized injection, and regressions. Do not
alter existing prefill values or unrelated connection data.

## 7. Handoff and escalation

Planning must resolve whether any connection-backed chat/completion caller
bypasses the intended shared interface, how each provider represents both
prefill fields, and whether persistence requires a schema change. Escalate any
need to narrow the explicitly requested all-compatible-call scope or to
change the exact checkbox label.
