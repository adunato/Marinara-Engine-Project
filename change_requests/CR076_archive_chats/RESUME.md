# CR076 — Resume Checkpoint

Status: Paused at the user's request (2026-10-09). Implementation is incomplete and not validated.

## Saved application state

- Worktree: `Marinara-Engine/CR076_archive_chats_worktree`
- Branch: `change/CR076-archive-chats`
- Base: `db33f8e7f3a3ae73813273474d8b6e4c2231347a`
- WIP checkpoint: `96c5c4912fd30505c63ad17ced422cfe46533704` (`WIP: checkpoint CR076 archive chats`)
- The user guide and current partial implementation are included in this checkpoint. The worktree is intentionally retained. There is no local-main integration or push authorization.

## Validation state and blocker

Earlier focused checks passed: `chat-archive.regression.ts` (1/1), `autonomous-scheduler-gate.regression.ts` (1/1), and `autonomous-check-storage.regression.ts` (1/1). The latest `generate-agent-abort.regression.ts` run failed its stale-admission assertion: the stale target snapshot did not reject `/api/generate`; the route instead returned `400 {"error":"No API connection configured for this chat"}`. This indicates the captured lifecycle snapshot is not reaching the injected Fastify route context, or admission propagation is otherwise ineffective. Treat this as a blocker. The game archive regression, Prettier, and diff checks passed before the last wrapper-related changes, so they do not establish the current state. Full server typechecking and `pnpm check` have not completed; baseline validation remains pending.

No tests or application commands were run during this save-and-pause step. No task-started server or long-running process is known to remain active.

## Exact resume sequence

1. Diagnose the failing Fastify/AsyncLocalStorage admission propagation with the Debugger workflow and evidence from the failed route regression; do not treat this as a validation-only issue.
2. Implement and audit bounded route scope entry (`runWithChatSourceScope` or an equivalent request-lifetime wrapper), including secondary-route target snapshots, nested and detached work, and isolation between concurrent requests.
3. Confirm old target/source epoch tokens remain rejected after archive then restore, and that SSE publication remains latched off for the stale run. Verify Daily Memory final writes and success bookkeeping, scheduler dispatch, game/scene/encounter/avatar writers, and source-token capture before source content reads.
4. Rerun focused archive, awareness, game, scheduler, stale-route, and race regressions. Only after the cross-cutting owners are stable, resume the pending server/client integrity checks and repository `pnpm check`, recording any baseline limitation accurately.
5. Ask the user whether to add focused Playwright E2E coverage before proceeding with that optional work. No E2E has been agreed or run.
6. After validation and independent review, canonicalize the app history, complete `ALIGNMENT.md` with the canonical commit and evidence, then obtain explicit authority before local-main integration or any push. Keep the dedicated worktree until its authorized lifecycle is complete.

## Documentation state

The HLD and plan are approved; the LLD is the implementation contract. Tracker remains `active implementation`. The draft alignment record is intentionally incomplete until validation and canonicalization.
