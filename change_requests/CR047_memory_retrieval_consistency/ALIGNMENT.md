# CR047 alignment contract

## Canonical unit

- Candidate commit: `6e9ecaa8d05364b41a3161176adad32d2ef8f783`.
- Source commits: `f6d017398`, `934e07d6d`.
- Baseline: `1a299369ac7025028c3ce1b80cc59f47b7b0691b`.
- Dependencies: CR042 and CR044; CR057 and CR058 depend on this unit.

## Replay invariants

- Preview, Chat's existing custom tool, and Character Briefing use the same
  persisted Character Daily Memory retrieval policy and service boundary.
- Caller-specific query construction remains distinct: Chat uses the last
  configured visible messages, while Briefing retains its LLM-derived query.
- Preserve embedding-space validation, ranking, thresholding, active-memory
  filtering, no implicit result cap, and empty/unavailable behavior.
- Remove automatic generation-history retrieval/injection; explicit tool paths
  remain available and generic memory recall stays separate.

## Touchpoints and validation

Replay touches the daily-memory retrieval service/routes, Chat and Briefing
tool adapters, and conversation history preparation. Focused server tests cover
shared retrieval behavior, caller queries, scope, and the absence of duplicate
automatic retrieval; staging production build passed.

## Coupling / uncertainty

The unit must follow CR042/CR044 so their storage and tool contracts exist, and
must precede roleplay parity work.
