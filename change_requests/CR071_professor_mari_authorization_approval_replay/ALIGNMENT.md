# CR071 Alignment Contract

- **Canonical application commit:** `b1e8432a4b52bea58174b08e20c4f13dc42ea139`
  (`fix: replay Professor Mari approval payloads`).
- **Original base:** nested application `main` at `8b21556e7`, the clean
  pre-alignment tip used by the CR071 worktree.
- **Dependencies/replay order:** no CR dependency. Replay after the current
  nested `main` alignment baseline; do not merge this branch as a second
  parent or add unrelated alignment commits to the CR unit.
- **Integration status:** prepared but not locally integrated. Nested `main`
  is currently `1981883328c14a075116a3140253bb2516f236cc`, which diverged from
  the CR base; fast-forward integration is not available. Rebase/adapt the
  single CR commit onto that tip in a dedicated worktree before a later local
  integration.

## Behavior to preserve

Professor Mari Accept must execute the exact server-owned mutation proposal
that produced the visible approval action. The command and authorization
provenance must not be reconstructed by a follow-up model turn. Proposal
references remain scoped to the owning user/conversation/workspace, expire or
consume safely, and replay through the existing validation and mutation path.
Direct authorized commands and non-mutating turns remain unchanged; duplicate,
stale, mismatched, or cross-context Accept attempts fail closed.

## Architecture and touchpoints

The change is a single Professor Mari approval-lifecycle unit spanning the
server service and route, shared workspace types, and the Home Professor Mari
Accept control. The server retains the validated deferred payload and resolves
the opaque proposal reference before executing it; the client submits only the
reference and current scope. Do not infer a new authorization bypass, command
schema, or persistence model from this patch.

## Validation evidence

The CR worktree passed focused shared, server, and client builds. The broad
`pnpm check` remains affected by pre-existing repository baseline failures.
No focused Playwright/E2E run or live manual run was performed; no server
launcher was left running. Independent review was unavailable in this run.
