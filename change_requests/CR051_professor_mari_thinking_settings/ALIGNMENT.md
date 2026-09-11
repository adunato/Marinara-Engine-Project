# CR051 alignment contract

## Canonical unit

- Candidate commit: `510417108d7def3dda84cf2898637bc9b2f0cfcc`.
- Source commit: `c0b4317f82a8b5f66b896921b810b8f41b65715f`.
- Baseline: `1a299369ac7025028c3ce1b80cc59f47b7b0691b`.
- Dependencies: shared provider connection-resolution contracts; no CR
  dependency.

## Replay invariants

- Professor Mari passes through the selected connection's configured thinking /
  reasoning value.
- Mari does not force `reasoningEffort: "none"` or explicitly enable/disable
  thinking; provider compatibility and response-format constraints remain.
- The selected connection's setting is the sole source of thinking behavior for
  Mari requests.

## Touchpoints and validation

Replay touches Professor Mari request-option construction and its focused
regression. Thinking-enabled/disabled cases, server TypeScript noEmit, and
diff checks passed; full-check formatter failures were pre-existing.

## Coupling / uncertainty

CR050 remains reserved and is not an owner of this narrow behavior. Keep this
unit independent of briefing-specific reasoning changes in CR054.
