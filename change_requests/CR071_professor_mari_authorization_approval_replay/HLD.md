# CR071 - Professor Mari Authorization Approval Replay

_Status: Proposed; planning required before implementation._

## 1. Problem

Professor Mari can present an Accept action for a mutating command, but the
approval continuation sends only a short confirmation message after the
server has removed the deferred command from the next model context. The next
model turn must reconstruct the mutation and its authorization excerpt, which
can fail repeatedly and leave the requested character or other mutation
unapplied.

## 2. Goals

- Make Accept execute the exact mutation that produced the visible approval
  proposal.
- Preserve the existing authorization and command-validation gates.
- Prevent stale, mismatched, or unrelated confirmations from executing a
  mutation.
- Leave ordinary direct mutating requests and non-mutating chat behavior
  unchanged.

## 3. Scope and non-goals

### In scope

- The Professor Mari server approval/deferred-command lifecycle.
- The client/server approval handoff required to identify the visible pending
  proposal.
- Focused regression coverage for character creation and at least one general
  mutation approval path.

### Out of scope

- Removing authorization checks or allowing unapproved arbitrary commands.
- Redesigning Professor Mari's command schema or prompt beyond the minimum
  approval handoff needed for reliable execution.
- Changing unrelated agents, mutation endpoints, or persistence models.

## 4. Base and branch intent

- Application base: nested application `main`; implementation must re-confirm
  the exact base before creating its worktree.
- Planned application branch: `change/CR071-professor-mari-authorization-approval-replay`.
- Application implementation must use a dedicated nested application worktree.
- The user's direct request authorizes this change request and subsequent code
  implementation; no remote push, pull request, release, or upstream alignment
  is authorized.

## 5. Proposed solution

Represent the deferred mutation as a server-owned pending approval envelope
when the Accept action is created. Carry only an opaque proposal reference (or
equivalent server-owned identity) through the client Accept action. On a
qualifying approval, resolve that exact envelope, re-run the existing command
authorization and validation checks, and execute the saved command without
asking the model to regenerate it. Consume or invalidate the envelope after
success, rejection, expiry, or a superseding proposal so a confirmation cannot
be replayed against a stale mutation.

## 6. Invariants and acceptance expectations

- Accept executes only the exact mutation associated with the visible pending
  proposal and the same authorized user/session context.
- A stale, duplicate, mismatched, or cross-chat confirmation performs no
  mutation and returns the existing safe error behavior.
- Existing authorization, schema validation, and mutation error handling stay
  enforced.
- An explicit direct mutation request continues to follow its current path.
- Character creation succeeds after one proposal and one Accept action without
  requiring model-generated command reconstruction.

## 7. Risks and validation

- **Replay or cross-session execution:** bind pending approvals to the
  authenticated user and originating chat/session, then test mismatch cases.
- **State lifetime:** define cleanup/expiry and test duplicate and abandoned
  approvals.
- **Regression in existing command flow:** run focused server/client tests,
  TypeScript/lint checks for changed packages, and `git diff --check`.
- **UI contract drift:** verify the Accept action sends the proposal identity
  expected by the server and preserves current display behavior.

## 8. Rollback

Revert the single CR071 application change to restore the current approval
flow while retaining all existing command authorization behavior.

## 9. Handoff

Planning should confirm the smallest safe storage/lifecycle mechanism and the
exact client/server interface before implementation. Escalate if reliable
proposal ownership requires a new persistence schema, broad chat-state changes,
or a change to the authorization policy.
