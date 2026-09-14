# CR068 Alignment Contract

- Canonical application commit: `5c985a89ed63e28ab7b5d1bf08a4bb2c0074df80`
  (`chore: add prefill diagnostic logging`).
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
  formation behavior. Remove this instrumentation in a follow-up once the
  live failure boundary is identified.
- Integration touchpoints: daily-memory formation connection selection,
  `ConnectionDefaultProvider`, the shared NanoGPT/OpenAI-compatible provider
  handoff, and focused prefill regression coverage.
- Validation evidence: focused diagnostic regression, server TypeScript/lint,
  server build, Prettier and `git diff --check` passed before integration;
  independent review found the logs redacted and adequate.

