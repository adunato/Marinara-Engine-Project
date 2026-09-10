# CR055 alignment contract

## Canonical unit

- Candidate commit: `89f6910d018b475c6d50f716a2d21a8194efdc43`.
- Source commit: `899d61a512eff54643481daf6a986d6735005664`.
- Baseline: `1a299369ac7025028c3ce1b80cc59f47b7b0691b`.
- Dependencies: CR044, CR052, and CR054.

## Replay invariants

- After a briefing tool round returns plain text, issue one dedicated
  tools-disabled structured final request before replacement validation.
- Preserve bounded tool rounds, provider-specific streaming policy,
  connection reasoning settings, and atomic replacement publication.
- A normal final response is not treated as a completed replacement until the
  final structured request validates successfully.

## Touchpoints and validation

Touchpoints are the Character Briefing sequential round loop, final request
options, structured parsing, and atomic persistence. Source evidence includes
request-metadata assertions for the tools-disabled final JSON round and focused
briefing regressions.

## Coupling / uncertainty

Tracker state says standalone while the implementation is integrated into the
fork. This conflict is recorded, not resolved here; correct it only during an
authorized replacement/update.
