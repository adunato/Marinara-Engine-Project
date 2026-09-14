# CR067 Implementation Plan - Persist Prefill for All LLM Calls

_Status: Approved; implementation-ready._

## 1. Prerequisites and authority

- Depends on CR066's connection-level wrapper and **Apply to all LLM calls**
  setting.
- Re-confirm nested application `main`, then use a dedicated worktree and
  branch `change/CR067-persist-prefill-for-all-llm-calls`.
- Read application contribution and client instruction files before edits.
- Do not introduce a database migration unless inspection proves the existing
  file-backed connection JSON cannot carry the fields.

## 2. Atomic tasks

1. Trace the CR066 connection editor state, save/load endpoint, default
   parameters parser, and wrapper inputs to identify the exact persistence
   boundary.
2. Add connection-scoped visible and reasoning prefill fields to the existing
   default-parameter serialization contract, with empty backward-compatible
   defaults.
3. Update the connection editor's load/save/reset/dirty handling so both
   strings persist with `applyToAllLlmCalls` without losing unrelated defaults.
4. Confirm the central wrapper consumes the persisted strings for background
   and main calls, preserving at-most-once and provider-capability behavior.
5. Add focused regressions for round-trip persistence, enabled background
   injection, disabled behavior, reasoning metadata, per-connection isolation,
   and main-route duplicate prevention.
6. Run focused validation, affected typecheck/lint/build checks, and
   `git diff --check`; commit the application work and report exact evidence.

## 3. Expected surfaces

- Shared connection/default-parameter schema and types.
- `packages/client/src/components/connections/ConnectionEditor.tsx` and any
  connection hook/API serialization it uses.
- `packages/server/src/services/llm/connection-default-provider.ts` only if
  its input contract needs correction.
- Focused regression script(s) covering the persistence and wrapper boundary.

Do not edit scene, briefing, or memory formation routes unless tracing proves
they bypass the CR066 wrapper; the correction is expected to stay at the
connection persistence boundary.

## 4. Verification

- Existing connection fixture without new fields loads successfully.
- Enabled connection round-trips both prefill strings and injects them into a
  representative background `chat` call.
- Disabled connection and empty values do not inject anything.
- Main generation has one continuation, not a duplicate.
- Reasoning-capable serialization retains `reasoning_content` and `partial`.
- `pnpm build:shared`, focused CR067 regression, affected typechecks/lint,
  proportionate build, and `git diff --check` pass; baseline formatter debt is
  recorded separately if `pnpm check` remains blocked.

## 5. Rollback

Revert the CR067 application commit(s), restoring CR066's prior connection
serialization and leaving all unrelated connection data unchanged.

## 6. Handoff

After validation, return the application commit and exact checks to the parent
for review/ship and authorized local merge. No remote push, PR, or release is
part of this CR.
