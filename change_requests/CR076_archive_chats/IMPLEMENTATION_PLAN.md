# CR076 — Implementation plan

Status: Approved — implementation pending low-level design (2026-10-09)
Depends on: None
Change type: Persisted chat state, server activity controls, awareness filtering, and client behavior

## Prerequisites

- HLD approved by the user on 2026-10-09.
- Produce a low-level design before implementation. This cross-cutting change has generation and awareness races; the design must audit all writers and establish the archive/write serialization boundary and in-flight awareness invalidation behavior.
- After the LLD is complete, implement in the dedicated nested application worktree `Marinara-Engine/CR076_archive_chats_worktree` on `change/CR076-archive-chats`, based on local nested `main` at `db33f8e7f3a3ae73813273474d8b6e4c2231347a`. Keep all product changes in that worktree.
- Read `Marinara-Engine/packages/client/.instructions.md` before client edits.

## Ordered tasks

1. Add the optional `archivedAt` chat property and archive/restore API behavior. Preserve legacy records as active, return the updated chat, and keep archive/restore idempotent. Check list, search, backup/restore, and import serialization.
2. Audit every message and activity writer, autonomous candidate, server scheduler timer, client polling path, request side effect, and queued-work lifecycle. Implement the LLD's race-safe archive boundary; cancel or discard queued work/timers and reject requests before presence/status/activity mutation.
3. Exclude archived chats from awareness source selection and implement the LLD's invalidation, suppression, or restart rule for contexts prepared before archival.
4. Add archive/restore controls and subdued archived-list presentation. Keep archived chats readable while disabling send and generation controls; restoration re-enables future activity without replaying missed triggers.
5. Add focused regression coverage for persistence and compatibility, request ordering, writer races, client effects, awareness exclusion including in-flight context, and restore behavior. Inspect the focused diff and run the required checks.
6. Commit the application change on the CR branch and report the exact validation performed. Do not push or publish.

## Expected files and areas

The low-level design will confirm exact files after the writer audit. Expected areas include:

- Shared chat type and defaults, and server chat storage/schema and routes.
- Server autonomous candidate selection and scheduler timers, conversation request/generation lifecycle, all message/activity writers, and awareness context services.
- Client chat list/sidebar and chat send/generation/autonomous effects.
- Focused server/client regression scripts or tests and, if agreed, a CR-specific Playwright spec.
- Backup/restore and import paths that serialize chat records.

Do not change Professor Mari's separate lifecycle under this CR.

## Verification

- Run focused regressions for the cases listed in the HLD, including race scenarios that prove no post-archive message or activity commit.
- Run `pnpm check` from `Marinara-Engine/` for the substantive cross-cutting change.
- Run `git diff --check` in the application worktree.
- After behavior-bearing implementation, discuss focused Playwright E2E validation with the user and proceed if agreed.
- No database push is assumed: the current chat persistence is file-backed. Reassess only if the LLD finds otherwise.

## Rollback

Revert the focused CR076 application commit. The additive optional field leaves existing chat records readable; if rollback follows deployment with archived records present, confirm the prior version tolerates unknown serialized properties or include a focused compatibility cleanup in the rollback procedure.
