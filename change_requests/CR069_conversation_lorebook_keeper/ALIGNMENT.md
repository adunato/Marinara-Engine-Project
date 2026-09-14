# CR069 Alignment Contract

- Canonical application commit: `89e5a8ea186395296ad397bc8a9f1ef875144813`
  (`feat(cr069): expose lorebook keeper in conversation`).
- Base: nested application `main` at `85ae89d9ef3c94075933673350a3defb8c01487b`,
  immediately before CR069 integration. CR069 has no CR dependencies and has
  no independent upstream or remote publication.
- Dependency and replay order: replay after the recorded nested `main` base;
  the patch is a single linear application commit.
- Behavior to preserve: the existing built-in `lorebook-keeper` is admitted in
  Conversation and Roleplay. Its post-response extraction, input context,
  cadence, structured output, lorebook targeting and persistence, locked-entry
  protection, deduplication, and chat-level write-approval semantics remain
  unchanged. Game retains its separate session-end keeper path.
- Design choice: Conversation admission is extended at the shared mode policy,
  with legacy package metadata normalized at the host registry boundary and
  client catalog/professor knowledge updated to advertise the supported mode.
  No Conversation-specific keeper implementation or Character Briefing change
  is intended.
- Integration touchpoints: shared chat-mode agent policy, capability-agent
  registry normalization, client built-in-agent catalog, Professor Mari's
  official agent knowledge, and focused Conversation admission regression.
- Validation evidence: focused Conversation Lorebook Keeper regression, shared
  build, primary-checkout `pnpm build`, and `git diff --check` passed. No
  database, release, or E2E validation was required for this policy/catalog
  change.
