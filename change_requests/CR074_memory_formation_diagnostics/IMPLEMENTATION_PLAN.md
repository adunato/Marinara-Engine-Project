# CR074 — Implementation plan

Status: Approved for direct implementation
Depends on: User instruction to diagnose the reported memory-generation failure by adding diagnostics
Change type: Server observability; no behavior change

## Prerequisites

- Use dedicated nested application worktree `change/CR074-memory-formation-diagnostics`, based on local nested `main` at `e342726db5cb06f35809def02b4d4edddc90cf09`.
- Keep all product changes in the dedicated worktree.

## Ordered tasks

1. Add stage-scoped structured logs around the character daily-memory source and run lifecycle.
2. Add opaque character/run/source identifiers to the existing Phoenix model span.
3. Inspect the diff for content or character-name leakage and confirm behavior is unchanged.
4. Commit the application change and report the exact validation performed; do not push or publish.

## Expected files

- `packages/server/src/services/character-daily-memories/formation.service.ts`

## Verification

- Inspect the changed lines and run `git diff --check`.
- Do not run live generation or add E2E coverage as part of this diagnostics-only request.

## Rollback

Revert the focused diagnostics commit. It does not alter persisted memory data or remote refs.
