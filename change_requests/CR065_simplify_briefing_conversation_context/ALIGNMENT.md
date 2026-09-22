# CR065 Alignment Contract

## Retention decision

CR065 is historical evidence only and is intentionally omitted from the
briefing-free candidate `housekeep/2026-09-22-6ac53cf8` at `8b21556e7`.
Its application commits `029db3ab5` and `2fa753925` are not retained replay
units because they only change Character Briefing conversation context and its
source-day follow-up.

The candidate cleanup commit `79dfe1d0f` removes the CR065 formatter, context
plumbing, source-day briefing path, and briefing-specific regressions. The
generic CR059 cross-chat source-day behavior and CR064 daily-memory day
grouping remain retained independently.

## Replay boundary

Do not replay CR065 when reconstructing the current candidate. CR063 is also
omitted; neither CR is a dependency of retained Conversation, Roleplay, Game,
scene, prefill, or daily-memory behavior after the rebaseline.

## Evidence

- Fixed baseline: `1a299369ac7025028c3ce1b80cc59f47b7b0691b`.
- Candidate tip: `8b21556e7`.
- Candidate application builds passed; focused retained daily-memory
  regressions passed.
