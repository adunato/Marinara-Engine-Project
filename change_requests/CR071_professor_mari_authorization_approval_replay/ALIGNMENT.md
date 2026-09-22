# CR071 Alignment Contract

- **Canonical application commit:** `501e88def` (`fix: replay Professor Mari approval payloads`).
- **Replay base:** Adunato `origin/main` at `6ac53cf838fc47db977fc1c8a204f92150f99599`,
  which superseded the earlier local CR071 integration. The canonical change was
  reapplied as a single commit on `change/CR071-professor-mari-authorization-approval-replay-rebaseline`.
- **Dependencies/replay order:** no CR dependency. Replay after the current
  fork `main` baseline; do not merge this branch as a second parent or add
  unrelated retained fork commits to the CR unit.
- **Integration status:** rebaseline-ready on the dedicated replay branch;
  nested local `main` remains unchanged at `fe0798346` and no remote ref or
  push changed. The next safe boundary is an authorized fork-main integration
  of `501e88def` after the retained CR stack is reconciled.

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
client submits only the reference and current scope. The rebaseline retains
the existing mutation-category/signature authorization checks, so replay feeds
that context into the same validation/execution path; the server-owned
approval ID is the authority for the deferred proposal and no model turn is
needed.

## Validation evidence

The replay CR worktree passed `pnpm build` (shared, server, and client
production builds) and `git diff --check`. The changed-file Prettier check
reports the existing repository formatting drift in these legacy files; no
focused Playwright/E2E or live run was performed.
No focused Playwright/E2E run or live manual run was performed; no server
launcher was left running. Independent review was unavailable in this run.
