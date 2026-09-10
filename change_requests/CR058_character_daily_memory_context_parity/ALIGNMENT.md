# CR058 alignment contract

## Canonical unit

- Candidate commit: `cbf6a09d472c7ff9ed1e424ab126031094af5a41`.
- Source commit: `b392527a0d82ae6edb19eba3821c73537521f4a8`.
- Baseline: `1a299369ac7025028c3ce1b80cc59f47b7b0691b`.
- Dependencies: CR042, CR047, and CR057.

## Replay invariants

- Eligible character-owned Daily Memories are automatically injected into both
  Conversation and Roleplay generation at the approved additive boundary.
- Each caller receives at most one automatic memory block; existing cards,
  summaries, trackers, emotions, recent dialogue, and other context sources
  remain unchanged.
- Daily Memories remain distinct from summaries, session memories, generic
  recall, and `extensions.characterMemories`.
- The explicit `search_character_daily_memories` tool remains available where
  its caller contract requires it, with caller-specific query construction.

## Touchpoints and validation

Touchpoints are Conversation/Roleplay history assembly and the shared Daily
Memory context formatter. Candidate/source final-tree equality was proven;
focused CR058 validation is recorded in the source change artifacts.

## Coupling / uncertainty

This is the terminal parity unit in the reconstructed stack and must replay
after CR057. Do not fold explicit tool availability into automatic injection.
