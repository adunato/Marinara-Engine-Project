# CR071 — Professor Mari authorization approval replay

Status: Approved; implementation complete; local integration pending
Owner: Marinara Engine
Scope: Professor Mari mutating-command authorization flow

## Problem

When Professor Mari proposes a mutating command with `awaitingAuthorization: true`, the server removes the command from the assistant response/history and records an empty command list. The client’s Accept action then sends only a natural-language confirmation. The next model turn must reconstruct the mutation and authorization from context. This can produce a prose-only response, a mismatched authorization quote, or a second proposal, leaving the user in an approval loop.

The approval operation must authorize the exact command that was shown to the user. Requiring the model to recreate that command after approval is the root reliability and safety defect.

## Goals

- Preserve the exact validated deferred mutation when an approval proposal is created.
- Bind that proposal to the user/session/conversation and a unique approval identifier.
- Make Accept execute the preserved payload through the existing command validation and authorization checks.
- Prevent stale, cross-conversation, cross-user, or cross-proposal replay.
- Preserve current behavior for commands that do not require approval.
- Make duplicate Accepts safe and return a deterministic result/error.

## Non-goals

- Removing authorization checks or allowing arbitrary client-supplied commands to bypass them.
- Changing command schemas or mutation semantics.
- Generalizing approval to unrelated agents or external integrations in this change.

## Proposed solution

Introduce a server-owned pending-approval record at the point where a validated mutating command is deferred. The record contains an opaque approval/proposal ID, owner/session/conversation scope, the immutable serialized command payload, the validated authorization excerpt/provenance, creation and expiry metadata, and a consumed state (or equivalent idempotency marker). The assistant response carries only the safe proposal metadata needed by the client; the command is not reconstructed by the model.

The client’s Accept action submits the opaque approval ID and the current conversation scope. The server resolves the record, verifies ownership/scope, expiry, proposal status, and one-time-use state, then routes the original command through the same command-schema validation, authorization, and mutation executor used for a direct command. It marks the proposal consumed only after successful execution, with an explicit deterministic failure policy for validation/execution errors. A repeated Accept cannot execute the mutation twice.

If the existing transport is message-based rather than a dedicated approval endpoint, the same contract applies: the confirmation message must carry an unforgeable proposal reference, and the server must resolve the pending record before invoking the model or mutation executor. The model may narrate the result, but it must not be the source of the replayed command.

## Invariants

1. Only a server-created, immutable pending record can be replayed.
2. Approval scope includes the authenticated user and the exact conversation/workspace context.
3. An approval ID is single-use and expires; stale or consumed records fail closed.
4. Replay passes through existing command validation and authorization; Accept is not a bypass.
5. The payload executed is byte-for-byte/semantically identical to the payload proposed, subject only to the existing normalization required by the executor.
6. Direct, already-authorized commands remain unchanged.
7. No command payload is exposed to an untrusted client beyond what the existing proposal UI intentionally displays.

## Key interfaces and ownership

- `workspace-agent.service.ts`: create, validate, scope, consume, and execute pending approvals; preserve existing command execution path.
- `HomeProfessorMariChat.tsx` (or the owning chat component): retain the proposal reference and send it with Accept; do not ask the model to recreate the command.
- Existing API/request types and shared command/proposal types: add the minimal opaque approval reference and response/result shape.
- Server persistence/session state: use the project’s existing conversation/session persistence mechanism where available; do not introduce a second source of truth without design approval.

## Risks and mitigations

- Process-local state can lose approvals on restart: use existing durable conversation/session state if available, or explicitly document the bounded lifetime and return an actionable expired-approval error.
- Replay or tampering: opaque, scoped IDs; server-side lookup; immutable payload; expiry and atomic consume.
- Partial failure/idempotency: persist execution/consumption status and use an idempotency key or transaction boundary supported by the existing executor.
- Streaming semantics: emit proposal metadata before completion and return a normal mutation result after Accept without duplicating the original stream.
- Multiple proposals: support at most one active proposal per conversation unless the existing UX has a stable proposal list; never let an unqualified confirmation select “latest” across scopes.

## Validation and acceptance

- Unit tests cover creation, scope mismatch, expiry, tampering, duplicate Accept, validation failure, and successful exact-payload execution.
- Integration tests cover the real proposal → Accept → mutation flow and verify the model is not asked to regenerate the command.
- Focused Playwright E2E covers a character creation (or equivalent mutation), visible proposal, Accept, successful mutation, and duplicate Accept behavior.
- Existing authorization and direct-command tests remain green.

## Approval decision

The server-owned pending-approval record and exact-payload replay design were
approved by the user's direct implementation request. Implementation remains
constrained to the existing Professor Mari service/transport, chat Accept
action, shared types, and focused tests.
