# CR052 alignment contract

## Canonical unit

- Candidate commit: `da0524bf9912ccff360da0ebc8e942979a6369f8`.
- Source commits: `9605197c9`, `38cc138ab`.
- Baseline: `1a299369ac7025028c3ce1b80cc59f47b7b0691b`.
- Dependencies: CR044; CR053 depends on this unit.

## Replay invariants

- Character Briefing tool-bearing rounds stream only for the selected NanoGPT
  provider.
- Provider identity comes from the selected resolved connection, not a wrapped
  fallback provider.
- Existing OpenAI-compatible streamed tool-call assembly remains in use; the
  final tool-free structured round remains non-streaming and other providers
  retain their existing policy.

## Touchpoints and validation

Touchpoints are resolved agent connection metadata, Character Briefing's
sequential tool-round request options, and provider streaming selection.
Focused regression and the primary production build passed; diff checks passed.

## Coupling / uncertainty

CR053 assumes this provider-specific streaming boundary. CR054 and CR055 must
replay after CR052 where their briefing request behavior overlaps.
