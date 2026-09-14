# CR056 alignment contract

## Canonical unit

- Candidate commit: `64f15c3420038a2acbf4edb6562f04fdb2896ae2`.
- Source commit: `c1930c34b5f433356f25c69e623f0661aebb0b8d`.
- Baseline: `1a299369ac7025028c3ce1b80cc59f47b7b0691b`.
- Dependencies: CR044; candidate order places it after CR057.

## Replay invariants

- Applicable non-empty character Latest Briefings are additive context in
  Roleplay responses, with deterministic attribution and no duplicate target
  blocks.
- Empty/missing briefings add nothing; multiple resolved targets are handled
  without cross-character leakage.
- Existing Roleplay cards, summaries, session memories, scene/source context,
  trackers, emotions, and recent dialogue remain unchanged.

## Touchpoints and validation

Touchpoints are Roleplay prompt assembly, resolved character targets, and the
shared/latest-briefing context boundary. Focused Roleplay briefing regression
and shared-package build passed.

## Coupling / uncertainty

CR056 is independent of Daily Memory retrieval semantics, although the
candidate replays CR057 immediately before it due to the existing source
history. Preserve CR044 Conversation behavior.
