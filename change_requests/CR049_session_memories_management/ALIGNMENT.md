# CR049 alignment contract

## Canonical unit

- Candidate commit: `ece7ab21e62af172e35bf9a7b59a9b16404b1139`.
- Source commit: `ab017e344e0428f9a8c9d90b1d0c18632becf6ad`.
- Baseline: `1a299369ac7025028c3ce1b80cc59f47b7b0691b`.
- Dependencies: none; replayed after the shared compatibility unit in the
  proven candidate order.

## Replay invariants

- Character Editor has an independent Session Memories tab for roleplay
  session-summary entries, with list, edit, delete, clear-all, and explicit
  confirmation behavior.
- A per-character setting gates only creation of new session summaries.
- Card-extension keys and existing session-memory entries are preserved; this
  feature does not alter Daily Memories, retrieval, prompts, scene planning,
  or automatic migration.

## Touchpoints and validation

Touchpoints include the Character Editor tab/state, narrow server mutation and
session-summary persistence path, and the character setting. Production build,
changed-file formatting, client lint, and server checks passed; no E2E was
added.

## Coupling / uncertainty

Session Memories remain distinct from CR042 database-backed Daily Memories and
from generic memory recall. Preserve that boundary when replaying.
