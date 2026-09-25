# CR073 — Implementation plan

Status: Approved for immediate investigation and implementation
Depends on: User's direct instruction to investigate and fix on local `main`
Change type: Behavior-bearing connection routing correction

## Prerequisites

- Use the dedicated worktree on `change/CR073-memory-formation-connection`, based on local nested `main` at `e342726db5cb06f35809def02b4d4edddc90cf09`.
- Read `packages/client/.instructions.md` before any client edit.
- Treat CR042's connection-resolution statement as historical design context, not proof of current behavior or the accepted fix.

## Ordered tasks

1. Trace the Character Memories connection selector's option/value and save/request path.
2. Trace server-side formation connection lookup through the provider call; distinguish LLM formation from embedding resolution.
3. Identify the first boundary where the selected connection ID diverges from persisted, resolved, or provider-used identity. Confirm expected fallback behavior from current code and relevant behavior evidence.
4. Correct the smallest responsible boundary so a valid selected connection is honored and intended fallback behavior remains intact.
5. Add a focused regression covering the diagnosed mismatch and relevant fallback case.
6. Integrate the verified commit into local nested `main`, update the CR tracker and replay record, then build the primary nested checkout if needed for the user's use.

## Expected files

Files are pending diagnosis. Likely surfaces include the Character Memories settings component/API, character-memory server service, connection registry/provider dispatch, and focused regression coverage. Do not assume any listed surface is defective until the trace demonstrates the mismatch.

## Verification

- Prove the tested selected connection ID matches the resolved/provider-used connection ID.
- Verify the confirmed missing/invalid-selection fallback behavior.
- Run the focused regression and proportionate changed-surface checks; do not add Playwright E2E unless separately agreed.
- Run `git diff --check` and verify the worktree is clean after commit.
- Integrate only into local nested `main`; do not push, publish, or alter remotes.

## Rollback

Revert the focused application commit from local nested `main`. Do not change persisted memory data or remote refs as part of rollback.
