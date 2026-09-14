# CR066 Alignment Contract

## Canonical application patch

- Candidate commit: `641bd83f530cdba5dd894ed6e7797d65f76670cf`
- Source application commit: `bee53d2d903c6a70ea2e590fb1db46e35b6df175`
- Base before source integration: `36413001222bb44675d5d9e9f85d3f215cfbd80e`
- Destination: local nested fork `Marinara-Engine/main`
- Integration method: final linear housekeeping replay into local nested
  `main`; no remote publication.

## Replay contract

Preserve the connection-scoped **Apply to all LLM calls** setting and its
default-off behavior. When enabled, append the configured Assistant Prefill
and supported Assistant Reasoning Prefill as one trailing partial assistant
continuation to every compatible registry-routed `chat` and `chatComplete`
request made through that connection. This includes main generation,
`/scene` planning and conclusion/automatic summary, Character Briefing
formation, daily character-memory formation, and other compatible message
callers. Keep embeddings and other non-chat interfaces unchanged.

Preserve the existing trimmed values, provider-specific serialization,
reasoning-provider capability list, connection isolation, and at-most-once
deduplication when the main generation path already supplied the same
continuation. An absent setting remains false and existing connection records
need no migration.

## Integration touchpoints

- Connection editor, persisted connection defaults, and English localization
- `ConnectionDefaultProvider` and provider-registry wrapping for centralized
  `chat`/`chatComplete` decoration
- Main generation compatibility and provider-specific payload serialization
- Focused connection-prefill regression coverage

## Validation evidence

- Focused connection-prefill regression passed, including enabled/disabled,
  provider payload, deduplication, and non-chat behavior coverage.
- Shared build, server/client TypeScript and lint, localization, changed-file
  formatting, and `git diff --check` passed during validation.
- Broad `pnpm check` remains limited by the repository's pre-existing
  formatting failures; no database, dependency, release, remote, or server
  changes are part of this CR.
