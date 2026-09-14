# CR066 Implementation Plan - Apply Prefill to All LLM Calls

_Status: Approved; implementation-ready._

## 1. Prerequisites and authority

- The user's direct instruction to implement CR066 approves the HLD and this
  plan. Do not narrow the all-compatible-call scope without escalation.
- The central contract is the registry-routed `ConnectionDefaultProvider`
  `chat`/`chatComplete` wrapper: enabled behavior covers main generation,
  `/scene` plan/conclude and automatic-summary calls, Character Briefing
  formation, daily character-memory formation, and every other compatible
  message call. Non-message APIs are excluded only when their technical
  interface has no assistant-message payload.
- Re-confirm the nested application `main` base and create the dedicated
  worktree/branch
  `change/CR066-apply-prefill-to-all-llm-calls` before implementation.
- Read `Marinara-Engine/CONTRIBUTING.md` and
  `Marinara-Engine/packages/client/.instructions.md` before any application
  edit.
- No dependency installation or database migration is expected. Confirm that
  the existing file-backed `defaultParameters` JSON field is sufficient.
- Preserve unrelated edits, and do not edit product code in the primary nested
  checkout.

## 2. Atomic implementation tasks

1. **Trace current behavior.** Confirm the connection-default JSON shape and
   save/load path; trace `withConnectionDefaultParameters`,
   `ConnectionDefaultProvider`, `createLLMProvider`, fallback/admission
   wrappers, direct provider construction, and every internal message caller.
   Record main-route impersonation, Gemini regeneration, reasoning capability,
   and streaming prefix-accounting rules.
2. **Add the connection setting.** Extend the shared default contract with an
   optional/default-false `applyToAllLlmCalls` boolean. Add the exact label
   **Apply to all LLM calls** to `ConnectionEditor.tsx`, including load/save,
   dirty/reset handling, and preservation when no numeric custom default is
   enabled. Add the required localization key and update locale artifacts as
   required by the localization check.
3. **Centralize injection.** Extend `connection-default-provider.ts` with a
   safe parser for the boolean and both prefill values. Instantiate the facade
   whenever the boolean is enabled or connection defaults require binding,
   even if `customParameters` is empty. In both `chat` and `chatComplete`,
   append one final partial assistant message after workflow assembly. Reuse
   existing trim, empty-value, reasoning capability, `reasoning_content`, and
   `partial` semantics; leave `embed` unchanged.
4. **Reconcile main generation.** Remove duplicate route-local construction or
   adapt it to call the shared helper with an explicit already-injected marker;
   main generation must receive at most one continuation when enabled.
   Preserve Gemini user-message regeneration, impersonation, and streaming
   prefix accounting. Route every compatible direct caller through the facade;
   do not exclude `/scene` plan/conclude, briefing, memory formation, or other
   message calls.
5. **Preserve provider contracts.** Verify OpenAI-compatible/NanoGPT,
   Anthropic, Google, Claude subscription, and other serializers receive the
   established internal message shape and retain their provider-specific
   handling of trailing assistant turns and reasoning metadata.
6. **Add focused regressions.** Cover parsing/defaults, enabled/disabled
   injection, both fields, empty values, at-most-once behavior, per-connection
   isolation, provider payloads, every named workflow, one additional
   registry-routed call, and a non-chat/embedding call.
7. **Validate and hand off.** Run focused regressions, changed-surface
   typecheck/lint/build checks, `git diff --check`, and proportionate
   `pnpm check`. Stop validation servers and verify ports are closed; commit
   the application change and return exact evidence for Review.

## 3. Expected affected files and surfaces

The exact final list is confirmed during Task 1. Expected surfaces include:

- `packages/shared/src/schemas/prompt.schema.ts` and/or
  `schemas/connection.schema.ts` for default validation.
- `packages/shared/src/types/prompt.ts` and, if needed,
  `types/connection.ts` for shared types/defaults.
- `packages/client/src/components/connections/ConnectionEditor.tsx`,
  `hooks/use-connections.ts`, and `localization/locales/*.json` for UI and
  persistence.
- `packages/server/src/services/llm/connection-default-provider.ts` and
  `services/llm/provider-registry.ts` for central request decoration.
- `packages/server/src/routes/generate/generate-route-utils.ts` and
  `routes/generate.routes.ts` for duplicate reconciliation.
- `packages/server/src/services/generation/generation-parameters.ts` or the
  precise shared parser selected during tracing.
- `routes/scene.routes.ts`, `services/character-briefing.service.ts`, and
  `services/character-daily-memories/formation.service.ts` only if tracing
  shows a bypass that needs routing changes; named workflows must be covered.
- `scripts/regressions/*` and relevant package scripts for focused tests.

No database schema, release metadata, remote ref, or E2E spec is assumed to
change unless implementation evidence makes it necessary and the scope is
escalated.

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
  duplication (including no main-route double injection) or reordering of the
  workflow's original messages.
- Per-connection isolation: changing one connection does not affect calls
  made through another.
- Non-chat interfaces remain valid and are not passed malformed assistant
  messages.
- Focused regressions and proportionate typecheck/lint/build checks pass;
  `git diff --check` passes.

## 5. Verification commands

Implementation should select the narrowest commands that cover the changed
surface, then run at minimum:

```text
cd Marinara-Engine
pnpm build:shared
pnpm <focused CR066 regression command>
pnpm --filter @marinara-engine/server exec tsc --noEmit
pnpm --filter @marinara-engine/client exec tsc --noEmit
pnpm check                 # if proportionate; record baseline failures
git diff --check
```

Run `pnpm db:push` only if tracing unexpectedly introduces a database schema
change. Add focused Playwright coverage only after agreement during
Validation.

## 6. Rollback

Revert the canonical CR066 application commit(s), including the setting,
persistence/API/client control, centralized injection, and regressions. Do not
alter existing prefill values or unrelated connection data.

## 7. Handoff and escalation

Escalate rather than silently redesign if a compatible caller bypasses the
provider facade, persistence requires a migration, provider serialization
requires changing an established contract, or preserving disabled behavior
requires a shared API change. Return changed files, commit, verification
actually run, deviations, residual risks, and decision `none`.
