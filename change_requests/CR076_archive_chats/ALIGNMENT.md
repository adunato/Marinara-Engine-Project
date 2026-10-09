# CR076 — Archive Chats Replay Contract

Status: Draft — implementation paused before validation and canonicalization.

## Base and dependency

- Base application commit: `db33f8e7f3a3ae73813273474d8b6e4c2231347a`
- CR dependencies: none
- Current WIP checkpoint: `96c5c4912fd30505c63ad17ced422cfe46533704` (not a validated canonical commit)
- Canonical application commit: pending

## Intended behavior

See the approved contract in `HLD.md` and file-level design in `LLD.md`. Archive state is reversible; archived chats remain readable and listed, but cannot produce new activity or supply awareness. Captured target/source lifecycle epochs invalidate stale writes and stream publication permanently across archive and restore. Restore admits future work only.

## Replay touchpoints

Expected touchpoints include shared chat types; server schema, lifecycle storage, routes, scheduler, generation, all audited message/activity writers, awareness and Daily Memory provenance; client list and read-only chat modes; focused regressions; and `Marinara-Engine/docs/chats/archive-restore.md`. The exact final file inventory must be reconciled after implementation and review.

## Validation evidence

Incomplete. Earlier focused checks and the latest failure are recorded in `RESUME.md`. In particular, stale target admission currently fails to reach `/api/generate` in the route regression. Do not replay or label this change validated until that defect is fixed and the approved checks pass.

## Canonical replay

Pending validated implementation, review, canonicalization, and exact final commit/base comparison. No local-main integration or remote push is authorized by this record.
