# CR068 Alignment Contract

- Canonical application commits: `5c985a89ed63e28ab7b5d1bf08a4bb2c0074df80`
  (`chore: add prefill diagnostic logging`), followed by
  `89bd5a994a59da48655d8f416a2618d88749c073`
  (`fix: trace final prefill payloads`), then
  `85ae89d9ef3c94075933673350a3defb8c01487b`
  (`chore: remove prefill diagnostic logging`). The final retained behavior
  is Phoenix visibility of the post-wrapper logical prefill payload; the
  temporary console diagnostics are removed.
- Base: nested application `main` at `8bf69d00d19911550105e5dd24182d398c9a316c`,
  which includes CR066 and CR067's centralized all-call prefill behavior.
- Dependency and replay order: replay CR066, then CR067, before CR068. CR068
  has no independent remote or upstream publication.
- No diagnostic console logging is retained. The permanent behavior to preserve
  is that Phoenix traces the final logical message list after connection-default
  prefill injection, including reasoning metadata.
- Design choice: Phoenix tracing is intentionally layered after
  connection-default injection so its input messages include the final logical
  prefill assistant message and reasoning metadata. This records the final
  logical payload, not necessarily provider-specific wire serialization.
- Integration touchpoints: daily-memory formation connection selection,
  `ConnectionDefaultProvider`, the shared NanoGPT/OpenAI-compatible provider
  handoff, and focused prefill regression coverage.
- Validation evidence: focused diagnostic regression, server TypeScript/lint,
  server build, Prettier and `git diff --check` passed before integration;
  the cleanup commit removes all temporary diagnostic logging.
