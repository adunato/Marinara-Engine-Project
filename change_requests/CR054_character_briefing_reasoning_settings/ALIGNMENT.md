# CR054 alignment contract

## Canonical unit

- Candidate commit: `d651b54b86c07c6578f2aef16d4e36f26063b4c4`.
- Source commits: `e1fa68f9dd29f64e5d77286a49c1ec5e8a5b6de2`, `899d61a51`;
  includes the folded CR055 finalization regression.
- Baseline: `1a299369ac7025028c3ce1b80cc59f47b7b0691b`.
- Dependencies: CR044, CR052, and CR053. CR055 is a folded follow-up in this
  canonical unit, not a separate replay dependency.

## Replay invariants

- Every sequential Character Briefing model request receives the selected
  connection's persisted `reasoningEffort`.
- Provider/model-aware resolution translates that value appropriately (for
  example, GLM/NanoGPT thinking enablement) without hardcoding briefing-wide
  thinking behavior.
- Request payloads, tool rounds, output parsing, and error/publication
  semantics remain otherwise unchanged. After a plain-text tool-round result,
  the folded finalization follow-up issues one tools-disabled structured final
  request before replacement validation and preserves atomic publication.

## Touchpoints and validation

Touchpoints are connection resolution, briefing request-option construction,
provider compatibility mapping, final no-tools request options, structured
parsing, and atomic persistence. Focused reasoning-settings, GLM compatibility,
and finalization regressions, server TypeScript/lint, diff checks, and the
primary checkout build passed.

## Coupling / uncertainty

The unit is briefing-specific and must remain separate from CR051's Professor
Mari fix. It follows CR052/CR053 because it modifies the same briefing request
sequence. CR055's directory remains retained for its original contract/test
record, but its implementation is replayed here.
