# CR076 — Implementation plan

Status: Implementation in progress (2026-10-09)
Depends on: None
Change type: Persisted chat state, server activity controls, awareness filtering, and client behavior

## Prerequisites

- HLD approved by the user on 2026-10-09.
- Follow the approved file-level contract in `LLD.md` and its same-database transaction, scheduler, generation-dependency, and awareness-provenance invariants.
- Implement in the dedicated nested application worktree `Marinara-Engine/CR076_archive_chats_worktree` on `change/CR076-archive-chats`, based on local nested `main` at `db33f8e7f3a3ae73813273474d8b6e4c2231347a`. Keep all product changes in that worktree.
- Read `Marinara-Engine/packages/client/.instructions.md` before client edits.

## Ordered tasks

1. Implement the shared lifecycle service and archive/restore routes; normalize legacy records (`archivedAt: null`, private `lifecycleEpoch: 0`), increment the epoch only on actual archive/restore transitions in the ordered transaction, retain backup fields, and ensure transcript imports create active chats without exposing the epoch in the public `Chat` payload.
2. Audit every message/activity writer, including Game, Scene, Encounter, Avatar, spatial, checkpoint, gallery, and capability persistence paths; guard create, batch, capability, and final generation writes through the same-database transaction boundary. Secondary routes carry the target admission snapshot to final operations. Reject requests before presence/status/activity side effects; cancel active generation, registered dependent generation, and indexed server/client timers, then recheck at dispatch. Preserve metadata-queue-before-lifecycle lock order when forwarding source IDs.
3. Return awareness source provenance and propagate immutable target/source lifecycle tokens through target-scoped async-local contexts. Capture each source token before reading content. Abort dependent generation on archive and reject stale tokens at stream publication and final writes, even after restore. For Daily Memory, capture source-only tokens before formation and gate both final memory writes and successful-formation bookkeeping. Filter explicitly source-attributed memories while preserving existing behavior for records without a source-chat attribution.
4. Add archive/restore controls and subdued archived-list presentation. Keep Conversation, Roleplay, and Game chats readable while disabling chat mutations; restoration re-enables future activity without replaying missed triggers.
5. Add the concise user guide at `docs/chats/archive-restore.md` and the focused core/awareness regressions identified in `LLD.md`. Run the listed checks and inspect the full writer audit/diff.
6. Commit the application change on the CR branch and report the exact validation performed. Do not push or publish.

## Expected files and areas

The detailed expected files and responsibilities are listed in `LLD.md`. The writer audit must add any additional direct-write file to that inventory before it is changed. Expected areas include:

- Shared chat type and defaults, and server chat storage/schema and routes.
- Server lifecycle storage, autonomous candidate selection and scheduler timers, conversation request/generation lifecycle, all message/activity writers, and awareness context services.
- Character Daily Memory formation, retrieval, storage, and preview paths that carry source-chat attribution.
- Game, Scene, Encounter, turn-game, Avatar, spatial-context, checkpoint, gallery, and chat-attributed storage paths listed in `LLD.md`.
- Client chat list/sidebar and chat send/generation/autonomous effects.
- Focused server/client regression scripts or tests and, if agreed, a CR-specific Playwright spec.
- Backup/restore and import paths that serialize chat records.
- `docs/chats/archive-restore.md` for the user-facing archive/restore behavior.

Do not change Professor Mari's separate lifecycle under this CR.

## Verification

- Run `scripts/regressions/chat-archive.regression.ts` and `scripts/regressions/chat-archive-awareness.regression.ts` for the cases listed in the HLD, including epoch idempotence, stale-write/SSE rejection after archive and restore, and source-scope race scenarios.
- Run `pnpm check` from `Marinara-Engine/` for the substantive cross-cutting change.
- Run `git diff --check` in the application worktree.
- After behavior-bearing implementation, discuss focused Playwright E2E validation with the user and proceed if agreed.
- No database push is assumed: the current chat persistence is file-backed. Reassess only if the LLD finds otherwise.

## Rollback

Revert the focused CR076 application commit. The additive optional field leaves existing chat records readable; if rollback follows deployment with archived records present, confirm the prior version tolerates unknown serialized properties or include a focused compatibility cleanup in the rollback procedure.
