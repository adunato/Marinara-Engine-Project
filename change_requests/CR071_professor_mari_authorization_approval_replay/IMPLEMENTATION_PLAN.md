# CR071 Implementation Plan - Professor Mari Authorization Approval Replay

_Status: Proposed; planning required._

## 1. Prerequisites and authority

- Obtain approval of the CR071 HLD and confirm nested application `main` as
  the implementation base.
- Create the dedicated worktree and branch
  `change/CR071-professor-mari-authorization-approval-replay`.
- Read application contribution guidance and the client instructions before
  editing client files.
- Trace the existing Professor Mari deferred-command, authorization, Accept
  action, and mutation execution paths before selecting the storage seam.

## 2. Atomic implementation tasks

1. Identify the server-owned lifecycle for a command that is converted into an
   Accept proposal, including the originating user/chat/session identity.
2. Add a minimal pending-approval envelope/reference that retains the exact
   validated mutation and required authorization context without exposing raw
   command state to the client.
3. Update the Accept handoff to resolve and execute that envelope server-side,
   preserving existing authorization and command validation checks.
4. Consume, expire, or invalidate pending approvals so duplicate, stale, and
   cross-context confirmations cannot execute a mutation.
5. Add focused regression coverage for character creation, approval replay,
   duplicate/stale confirmation, and a non-character mutation where the
   existing command surface supports it.
6. Inspect the focused diff and run targeted checks plus `git diff --check`.
   After local integration, run the primary application build as required.

## 3. Expected affected files

Exact paths must be confirmed during implementation. Expected scope is:

- Professor Mari server service handling command parsing, authorization, and
  deferred approval execution.
- Professor Mari chat client component/API handoff if the Accept action must
  carry a proposal reference.
- Focused server/client regression tests for approval lifecycle and mutation
  safety.

No database schema, unrelated agent, command schema, authorization policy, or
release metadata changes are expected unless planning proves a durable store is
required; that would be a scope decision to report before implementation.

## 4. Verification and acceptance cases

- A proposed character creation executes exactly once after Accept.
- The model is not required to regenerate the command or authorization quote.
- Duplicate Accept, stale Accept, and a confirmation from another chat/session
  do not execute the saved mutation.
- Existing authorization failures remain rejected.
- Ordinary direct mutations and non-mutating responses retain current behavior.
- Focused regressions, changed-package type/lint checks, and `git diff --check`
  pass; the primary-checkout production build passes after integration.

## 5. Rollback

Revert only the CR071 application commit and remove the pending-approval
handoff, restoring the prior behavior without changing command authorization
rules.

## 6. Handoff and escalation

Planning must decide whether the existing chat/session state is sufficient for
the pending envelope or whether a schema migration is necessary. Escalate any
need to weaken authorization, execute a regenerated command, broaden mutation
scope, or modify unrelated agent workflows.
