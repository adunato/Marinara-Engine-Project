# CR075 — Character Memory Regeneration Promotion

Status: Approved for direct implementation
Owner: Marinara Engine
Scope: Server-side promotion of finalized character daily-memory regeneration runs

## Problem

Regeneration executes a replacement run without activating it, then decides whether to promote it using the returned day status. That result can describe the previously active run instead of the replacement. A completed replacement can therefore remain inactive while the day continues to report the old failed status.

## Goals

- Decide promotion from the replacement run's persisted finalized status.
- Promote only `complete` and `empty` replacement runs.
- Preserve the current active run when replacement formation fails or is partial.
- Avoid replacing a newer active run when concurrent regenerations race.
- Keep the active run pointer and day status synchronized.

## Proposed solution

Read the finalized replacement run after formation. Add a narrow storage operation that transactionally validates the day ownership, expected predecessor active run, replacement run ownership, and finalized replacement status before changing the active pointer and day status together. Return the current day without deleting anything when the predecessor compare-and-swap loses. Delete the prior run only after successful promotion.

## Invariants

1. The day status always reflects its active run after promotion.
2. Failed or partial replacement runs do not displace the active run.
3. A promotion can only replace the active run observed before regeneration.
4. Existing routes, response shapes, and historical records remain unchanged.

## Risks

- If removal of the superseded run fails after promotion, the new active run remains valid while stale unreferenced records may remain.
- Concurrent regeneration may complete successfully but lose promotion because another run already changed the active pointer; that run remains stored but inactive.

## Validation

- Add focused storage and formation regression coverage for successful complete/empty promotion, failed/partial preservation, and competing promotion.
- Verify active-only memory retrieval follows the promoted run and day status.
- Run the focused regression, server lint/typecheck, and `git diff --check`.
