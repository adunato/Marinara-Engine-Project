# CR068 Alignment Contract

- Canonical application commits: `5c985a89ed63e28ab7b5d1bf08a4bb2c0074df80`
  (`chore: add prefill diagnostic logging`), followed by
  `89bd5a994a59da48655d8f416a2618d88749c073`
  (`fix: trace final prefill payloads`).
- Base: nested application `main` at `8bf69d00d19911550105e5dd24182d398c9a316c`,
  which includes CR066 and CR067's centralized all-call prefill behavior.
- Dependency and replay order: replay CR066, then CR067, before CR068. CR068
  is temporary diagnostic instrumentation and has no independent remote or
  upstream publication.
- Temporary behavior to preserve while diagnosing the live issue: emit
  content-safe console metadata at formation connection selection, connection
  default-provider entry/exit, and concrete provider handoff. Logs may report
  provider/model or connection identity, enabled state, prefill presence and
  lengths, message counts, tail role, and content length; they must never print
  prompt, prefill, memory, response, credential, or API-key contents.
- Design choice: diagnostics surround the existing centralized injection and
  provider handoff without changing request messages, provider options, or
  formation behavior. Phoenix tracing is intentionally layered after
  connection-default injection so its input messages include the final logical
  prefill assistant message and reasoning metadata. This records the final
  logical payload, not necessarily provider-specific wire serialization.
- Integration touchpoints: daily-memory formation connection selection,
  `ConnectionDefaultProvider`, the shared NanoGPT/OpenAI-compatible provider
  handoff, and focused prefill regression coverage.
- Validation evidence: focused diagnostic regression, server TypeScript/lint,
  server build, Prettier and `git diff --check` passed before integration;
  independent review found the logs redacted and adequate.
