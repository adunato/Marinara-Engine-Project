# CR075 — Implementation plan

Status: Approved for direct implementation
Depends on: CR074 diagnostics; direct user authorization to fix and integrate the behavior
Change type: Server behavior and focused regression coverage; no schema or API change

## Prerequisites

- Use dedicated nested application worktree `change/CR075-character-memory-regeneration-promotion`, based on local nested `main` at `fcd807869fa6389977578933f9426d991e0f44c1`.
- Keep product changes in the dedicated worktree.

## Ordered tasks

1. Add a storage compare-and-swap operation that validates character/day ownership, expected active run, replacement run ownership, and finalized status within one transaction.
2. Update regeneration to inspect the persisted replacement run status, promote only complete/empty, and delete the previous run only after successful promotion.
3. Add focused regression coverage for status selection, preservation on failed/partial results, concurrent promotion, and active-only retrieval.
4. Inspect the focused diff and run the listed checks.
5. Commit the application change and report the exact validation performed; do not push or publish.

## Expected files

- `packages/server/src/services/character-daily-memories/formation.service.ts`
- `packages/server/src/services/storage/character-daily-memories.storage.ts`
- `scripts/regressions/character-daily-memory-regeneration-promotion.regression.ts`
- `package.json` only if registering the regression in the focused command

## Verification

- Run the new focused regression.
- Run server TypeScript/lint and `git diff --check`.

## Rollback

Revert the focused CR075 application commit. No schema, API, or historical-memory migration is introduced.
