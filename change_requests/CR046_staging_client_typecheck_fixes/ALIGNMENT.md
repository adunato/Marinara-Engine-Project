# CR046 alignment contract

## Canonical unit

- Candidate commit: `b7c65c84fc0737996028fd1d8079b1be816c22e9`.
- Source commit: `2c43888de3c436fe3e2fba8409f7e7dec61404b5`.
- Baseline: `1a299369ac7025028c3ce1b80cc59f47b7b0691b`.
- Dependencies: staging client state after CR045; compatibility prerequisite
  for the later staging-derived units.

## Replay invariants

- Restore a clean strict TypeScript client build by correcting the
  `ChatModeIcon` prop contract and annotating affected UI callbacks.
- Preserve runtime behavior and public API semantics; this is a type/build
  repair only.
- Do not introduce database, release, dependency, persistence, or unrelated
  client behavior changes.

## Touchpoints and validation

Touchpoints include ChatModeIcon and sidebar/connections, Encounter, and
QuickReply callback sites. Client build, TypeScript, changed-file lint, and
diff checks passed; repository-wide formatter drift remained pre-existing.

## Coupling / uncertainty

The repair is tied to the staging tree assembled by CR045 and should be
replayed before dependent client/server compatibility work.
