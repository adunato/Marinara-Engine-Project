# CR042 alignment contract

## Canonical unit

- Candidate commit: `8984443dc4a0f2cbc0edefdbf5127cc91d7c6040`.
- Source commits: `4ef545309`, `02a92c9c3`, `faa48ffc0`, `be9f92b91`,
  `49ddc81ef`, `71e9204b5`; folded fix `024da2b29`.
- Baseline: `1a299369ac7025028c3ce1b80cc59f47b7b0691b`.
- Dependencies: baseline only; CR044 and CR047 depend on this unit.

## Replay invariants

- Daily Memories are character-owned and shared across eligible Conversation-
  mode chats, including independent multi-character attribution.
- Formation uses completed timezone-aware handover windows, sequential source
  processing, idempotent retry, and atomic regeneration replacement.
- Settings, day/run/source/memory persistence, embeddings, ranking, and
  character-scoped APIs remain coherent; embedding failure is best effort and
  must not duplicate source formation.
- Retrieval is deterministic, character-scoped, independently grouped by
  character/date, and additive to existing summaries and memory recall.

## Touchpoints and validation

The unit spans shared contracts/schemas, character-memory tables/storage,
formation/embedding/retrieval/scheduler services, character routes, generation
history assembly, and the Character Editor Memories UI. Focused validation in
the source plan covers DST/window rules, formation and regeneration, embedding
degradation, ranking, scheduler catch-up, APIs, and context formatting.

## Coupling / uncertainty

CR044 and CR047 rely on these storage/retrieval contracts. The folded preview-
source fix is part of this canonical unit and must remain with it.
