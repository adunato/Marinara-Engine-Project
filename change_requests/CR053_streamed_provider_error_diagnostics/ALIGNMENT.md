# CR053 alignment contract

## Canonical unit

- Candidate commit: `49ae22bbc6af19242920cfc853ab604571fddc43`.
- Source commits: `5f0ab6499`, `fcaafd818`.
- Baseline: `1a299369ac7025028c3ce1b80cc59f47b7b0691b`.
- Dependencies: CR052; CR054 and later briefing units consume the resulting
  failure boundary.

## Replay invariants

- Embedded streamed terminal errors are extracted tolerantly and surfaced as a
  typed stream-termination error when no assistant content/tool call exists.
- Diagnostics are bounded, sanitized, and allowlisted for Phoenix; prompts,
  tool data, memory contents, credentials, and arbitrary payloads never enter
  diagnostics.
- HTTP failures and HTTP-200 embedded stream failures remain distinct, retry
  policy is unchanged, and partial successful output keeps existing handling.
- Failed briefing publication remains atomic and cannot replace a valid
  briefing with partial output.

## Touchpoints and validation

Touchpoints are the OpenAI-compatible stream parser, provider error mapping,
Phoenix error recording, and Character Briefing publication. Focused parser,
Phoenix, and atomic-publication regressions passed; primary production build
passed.

## Coupling / uncertainty

The unit depends on CR052's NanoGPT streaming boundary but must not absorb the
separate CR027 raw-stream tracing scope.
