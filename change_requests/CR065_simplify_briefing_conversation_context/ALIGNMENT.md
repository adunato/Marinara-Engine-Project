# CR065 Alignment Contract

## Canonical application history

- Candidate base: CR063 candidate `e6e396a6db396de5f88281528b9c90516ded5852`.
- Ordered candidate commits: `0fef5bfc700f8be7a7f57e54da4679bfc02438d2` (compact
  Character Briefing conversation formatter), then `61d47b53874fde223d03cb10969cf1fe347693fa`
  (per-conversation `source_day`).
- Source application commits: `029db3ab5` and `2fa753925`.
- Integrated in the final linear housekeeping replay; local nested `main` is
  `641bd83f530cdba5dd894ed6e7797d65f76670cf`.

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
