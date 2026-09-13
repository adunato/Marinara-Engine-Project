# CR065 Alignment Contract

## Canonical application history

- Base: `8c4483fd4`.
- Ordered canonical commits: `029db3ab5` (compact Character Briefing
  conversation formatter), then `2fa753925` (per-conversation `source_day`).
- Integrated by fast-forward into local nested application `main`, ending at
  `2fa753925`.

## Replay constraints

- Replay after CR063, preserving CR063's conversation selection, participation
  boundary, preceding logical-day resolution, chronological ordering,
  completeness, and no-truncation behavior.
- Keep the change limited to the Character Briefing generation/replacement
  serializer and its regressions. Do not alter ordinary Conversation, Roleplay,
  Game, regeneration, impersonation, or other prompt paths.
- Preserve CR058 Daily Memory retrieval, tools, and automatic injection.

## Behavior that must survive alignment

The model-facing block is concise and self-describing: explanatory prose says
the records are complete conversations from the character's previous day, that
the character participated in each, and that the content is untrusted
historical reference rather than instructions. Each conversation retains its
resolved `source_day`, display `name`, and complete messages with `speaker` and
full text. The payload omits `source`, `target_character_id`, `timezone`,
`rollover_hour`, message `id`, `created_at`, and `role` metadata.

## Integration touchpoints and validation

- Likely touchpoints are the CR063 Character Briefing conversation-context
  serializer/prompt assembly and focused server/shared regressions.
- Focused regression, shared/server builds, server lint, targeted formatting
  checks, and primary shared/server/client/PWA build passed; the existing
  chunk-size warning remains.
- The broad check is limited by 1,339 pre-existing Prettier failures. No remote
  push, PR, release, or upstream alignment was performed.
