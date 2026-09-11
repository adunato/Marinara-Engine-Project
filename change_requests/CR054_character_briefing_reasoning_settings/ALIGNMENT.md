# CR054 alignment contract

## Canonical unit

- Candidate commit: `84b96c790709d69a2757c1fa0c3eb1b06d1b5aaa`.
- Source commit: `e1fa68f9dd29f64e5d77286a49c1ec5e8a5b6de2`.
- Baseline: `1a299369ac7025028c3ce1b80cc59f47b7b0691b`.
- Dependencies: CR044, CR052, and CR053; CR055 depends on this unit.

## Replay invariants

- Every sequential Character Briefing model request receives the selected
  connection's persisted `reasoningEffort`.
- Provider/model-aware resolution translates that value appropriately (for
  example, GLM/NanoGPT thinking enablement) without hardcoding briefing-wide
  thinking behavior.
- Request payloads, tool rounds, output parsing, and error/publication
  semantics remain otherwise unchanged.

## Touchpoints and validation

Touchpoints are connection resolution, briefing request-option construction,
and provider compatibility mapping. Focused reasoning-settings and GLM
compatibility regressions, server TypeScript/lint, diff checks, and the primary
checkout build passed.

## Coupling / uncertainty

The unit is briefing-specific and must remain separate from CR051's Professor
Mari fix. It follows CR052/CR053 because it modifies the same briefing request
sequence.
