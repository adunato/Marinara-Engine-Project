# CR027 alignment contract

## Canonical unit

- Candidate commit: `0d439fd5e2247094791a7d9d1ecdccb03df601e1`.
- Source commit: `80f688df25b691ab3dc602c0c33470d32bf6124b`.
- Baseline: `1a299369ac7025028c3ce1b80cc59f47b7b0691b`.
- Dependencies: none.

This retained unit is the standalone, opt-in Phoenix tracing integration. The
archived raw-stream enhancement is a separate historical scope and is not
assumed here.

## Replay invariants

- Phoenix registration, span creation, and attribute recording fail open.
- Existing provider request, streaming, error, and cancellation behavior stays
  unchanged when tracing is disabled or unavailable.
- Traces remain opt-in and are treated as sensitive because prompts and model
  responses may be present.

## Touchpoints and validation

Replay touches the configured-provider registry, Phoenix provider/dependency and
configuration documentation, and launcher/restart handling. The focused source
validation covered provider/server TypeScript and the Phoenix integration
checks; no external Phoenix service is required for static checks.

## Coupling / uncertainty

The archived CR027 raw-stream HLD and tracker contain older/different commit
references. Preserve this scope distinction when replaying and resolve the
historical documentation discrepancy before any future history replacement.
