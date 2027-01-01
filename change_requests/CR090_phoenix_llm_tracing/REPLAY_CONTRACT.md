# CR090: Phoenix tracing on v2.5.3

Status: Implemented and merged into local fork `main`. Approved by the user on 2027-01-01.

## Problem

CR027 let the user inspect every model request in Arize Phoenix. It was parked with the older fork stack when `main` was reset to v2.5.3, so current `main` sends no traces.

## Canonical change

`ab55895587` on `change/CR090-phoenix-llm-tracing` (published), based on `main` `fb7a35e30b`, merged into local `main` as `ef55be1922`. Remote `origin/main` stays parked. Replays CR027 `35897b4c0e`; replay this commit instead of CR027's.

## Behavior to retain

- Off by default. `PHOENIX_LLM_TRACING_ENABLED`, an API key or a non-default collector address turns it on; changes need a restart.
- Text requests are traced with the final merged connection parameters. Embeddings and the on-device model are not.
- Attachment bodies, connection headers and API keys stay out of traces. Prompts and replies are in them.
- Phoenix being unavailable never breaks a request.
- The tracing wrapper sits directly around the real provider and hands it the connection's custom headers. Dropping that hand-over silently breaks connections that use them.
- The Phoenix container publishes its ports on all network interfaces, by the user's choice on 2027-01-01, so their existing container is reused (`178aa6005f`, merged as `2c8cbd256a`). It has no login.
- Phoenix is started with `--no-recreate` (`5807419a4e`, merged as `70290533e3`): a newer Docker Compose otherwise replaces the container even when its settings match.

## Not included

- The archived raw-stream capture, CR053 stream-error details, CR068 prefill tracing and CR074 span identifiers.

## Proof

- `scripts/regressions/server/phoenix-tracing.regression.ts` covers the behavior above against a fake model server and a fake collector.
- All `pnpm check` guards, lanes and builds pass. 25 of 26 related regressions pass; `sandbox-secrets` needs Windows symlink permission and fails the same on `main`.
- Not tried against a real Phoenix container or in the running app. Manual check pending (user).
