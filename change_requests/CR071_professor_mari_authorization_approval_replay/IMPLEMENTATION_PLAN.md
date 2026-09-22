# CR071 — Implementation plan

Status: Approved; implementation complete; local integration pending
Depends on: HLD.md approval
Change type: Behavior-bearing server/client authorization flow

## Prerequisites

- Confirm the CR worktree and branch are prepared according to the Marinara change-request workflow.
- Inspect the current Professor Mari command/proposal types, persistence/session state, Accept transport, and mutation executor before editing.
- Read the client instructions before changing `packages/client`.
- Decide, from the existing transport, whether Accept is a dedicated request or a confirmation message carrying a proposal reference. Do not add a new transport unless the current one cannot carry the reference safely.

## Ordered implementation tasks

### 1. Define the approval contract

Owner: shared/server contract surface.
Files: existing shared command/proposal/request type files identified during implementation.

- Add an opaque approval/proposal reference and the minimum result/error states.
- Keep command payloads server-owned; clients submit only the reference and required scope/context.
- Preserve backwards compatibility for direct commands and non-approval responses where practical.

### 2. Persist the exact deferred command

Owner: server.
Primary file: `packages/server/src/services/professor-mari/workspace-agent.service.ts`.

- At the current `awaitingAuthorization` branch, validate the command first, then create an immutable pending-approval record containing the exact command and authorization provenance.
- Associate it with authenticated user, workspace/conversation/session, proposal ID, expiry, and status.
- Include only the opaque proposal metadata in the assistant response/history needed for the UI.
- Ensure state serialization/redaction cannot replace the payload with `commands: []` while leaving an apparently active proposal.

### 3. Replay through the existing executor

Owner: server.
Primary file: `packages/server/src/services/professor-mari/workspace-agent.service.ts` and the owning request/route module if separate.

- Resolve the approval by opaque ID and verify user/context, status, expiry, and proposal correspondence.
- Atomically claim/consume it with an idempotency-safe state transition.
- Invoke the existing command-schema validation, authorization, and mutation execution path with the preserved payload.
- Return deterministic errors for missing, expired, mismatched, consumed, invalid, or failed approvals.
- Do not invoke an LLM turn to regenerate the command. Model narration may follow successful execution only.

### 4. Update Accept plumbing

Owner: client/transport.
Primary file: `packages/client/src/components/chat/HomeProfessorMariChat.tsx`; update the associated API/client types only where required.

- Store the proposal reference from the assistant response.
- Send that reference and the current scoped conversation context when Accept is clicked.
- Disable/reconcile the button while the request is in flight and after consumption.
- Render clear expired/failed/success states without repeatedly sending a natural-language confirmation.

### 5. Add focused automated coverage

Owner: server/client test owners with disjoint test files.

- Unit: exact payload retention, scope checks, expiry, tamper rejection, one-time consumption, executor error handling.
- Integration: proposal creation followed by Accept executes the original command even if the next model response would be prose; direct commands remain unchanged.
- E2E: character creation proposal → Accept → created character; duplicate Accept does not duplicate the character.

### 6. Documentation and operational notes

Owner: implementation owner.

- Update the CR PR description/release notes only if repository policy requires behavior documentation.
- Document the bounded expiry/restart behavior if persistence is not durable.

## File ownership and protected areas

- Expected write scope: Professor Mari service, its owning transport/types, chat Accept component, focused tests, and CR artifacts.
- Protected: unrelated agents, command schemas, database migrations, release/version files, upstream mirror, and unrelated UI.
- Any need for a new persistence table, migration, or cross-agent approval is an architectural escalation and requires revising the HLD before implementation.

## Verification plan

Run the smallest checks that cover the changed surfaces, then the repository-required baseline for substantive changes:

1. Targeted server unit/integration tests for pending approval and replay.
2. Targeted client/type/lint checks for the Accept plumbing.
3. Focused Playwright E2E for the proposal/Accept mutation path, if the existing E2E harness supports Professor Mari; otherwise record the gap and provide equivalent integration evidence.
4. `cd Marinara-Engine && pnpm check` for the substantive cross-cutting change.
5. `pnpm db:push` only if implementation introduces or changes database schema.

Validation must also confirm no server launcher remains running after E2E/manual checks.

## Rollback

Revert the CR commit as one unit. If a persistence schema is added, provide a backward-compatible migration/rollback procedure and do not remove stored approval records while active clients may still reference them. The feature should fail closed—expired or unresolvable approvals must not execute mutations.

## E2E decision

Required. This is a behavior-bearing authorization and mutation-flow change; a focused Playwright scenario is the most direct proof that the user-visible Accept action executes the exact proposed command and cannot double-apply it.

## Approval / open decisions

The HLD and this plan were approved by the user's direct implementation
request. The implementation uses the existing message transport and a
process-local server-owned pending-approval map; it introduces no database
schema. Future durable persistence or a new shared transport remains an
explicit scope decision.
