# CR067 Alignment Contract

- Canonical application commit: `8bf69d00d19911550105e5dd24182d398c9a316c`
  (`fix: persist global connection prefills`).
- Base: nested application `main` at `641bd83f530cdba5dd894ed6e7797d65f76670cf`,
  which already contains CR066's centralized all-call injection wrapper.
- Dependency and replay order: replay CR066 before CR067. CR067 is a focused
  persistence correction and has no independent upstream or remote publication.
- Behavior to preserve: the connection editor persists
  `assistantPrefill` and `assistantReasoningPrefill` alongside
  `applyToAllLlmCalls`; absent fields remain empty for older connections. The
  existing connection-default wrapper then supplies the persisted values to
  every compatible registry-routed chat/completion call when enabled, while
  disabled connections and non-chat interfaces remain unchanged.
- Design choice: keep the injection centralized in the CR066 wrapper; this
  patch repairs the connection-editor serialization boundary rather than
  scattering changes across scene, briefing, or memory workflows.
- Integration touchpoints: client connection editor state/load/save/reset and
  the existing connection default-parameter contract consumed by the server
  wrapper.
- Validation evidence: focused prefill persistence/injection regression,
  `pnpm version:check`, and `git diff --check` passed before integration.

