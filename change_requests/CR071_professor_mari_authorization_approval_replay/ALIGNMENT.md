# CR071 Alignment Contract

- **Canonical application commit:** `fe0798346` (`fix: replay Professor Mari approval payloads`).
- **Original base:** nested application `main` at `8b21556e7`, the clean
  pre-alignment tip used by the original CR071 worktree. The canonical commit
  was replayed onto aligned nested `main` at `1981883328c14a075116a3140253bb2516f236cc`.
- **Dependencies/replay order:** no CR dependency. Replay after the current
  nested `main` alignment baseline; do not merge this branch as a second
  parent or add unrelated alignment commits to the CR unit.
- **Integration status:** merged into local nested `main` by fast-forward at
  `fe0798346`. No remote ref or push changed.

## Behavior to preserve

Professor Mari Accept must execute the exact server-owned mutation proposal
that produced the visible approval action. The command must not be
reconstructed by a follow-up model turn. Proposal references remain scoped to
the owning conversation/connection, expire or consume safely, and replay
through the existing command validation and mutation path. Direct commands and
non-mutating turns remain unchanged; duplicate, stale, mismatched, or
cross-context Accept attempts fail closed.

## Architecture and touchpoints

The change is a single Professor Mari approval-lifecycle unit spanning the
server service and route, shared workspace/message types, and the Home
Professor Mari Accept control. The server retains the validated deferred
payload and resolves the opaque proposal reference before executing it; the
client submits only the reference and current scope. The aligned baseline no
longer contains the retired model-supplied authorization-text gate, so this
replay does not reintroduce that gate or alter command schemas; the server-owned
approval ID is the authority for the deferred proposal.

## Validation evidence

The rebased CR worktree passed `pnpm build` (shared, server, and client
production builds). The broad
`pnpm check` remains affected by pre-existing repository baseline failures.
No focused Playwright/E2E run or live manual run was performed; no server
launcher was left running. Independent review was unavailable in this run.
