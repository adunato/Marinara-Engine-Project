# CR059 Implementation Plan - Extended Current-Day Cross-Chat Awareness

_Status: Approved for implementation._

## 1. Prerequisites

- The CR059 HLD is approved by the user's direct implementation instruction.
  Use the resolved baseline: Conversation-only automatic discovery; explicit
  Conversation/Roleplay/Game sources for Roleplay and Scene; messages-only
  payload; deterministic whole-message/source overflow degradation with
  diagnostics/warnings; actual current ownership/access boundaries; and no
  source-reorder UI in version one.
- Base the application branch on the maintained nested `main` and use the
  dedicated branch `change/CR059-extended-current-day-cross-chat-awareness`.
- Create the required temporary nested application worktree before editing
  application files; keep parent CR documentation in this repository.
- Read current application contribution guidance and
  `Marinara-Engine/packages/client/.instructions.md` before client edits.
- Inspect the current awareness and generation-context paths, current source
  relation/schema state, chat ownership/access checks, logical-day helpers,
  profile/privacy infrastructure, and normal-versus-regeneration routing.
  Historical CR010/014/036 implementations are references only and must not
  be assumed to exist.
- Agree whether focused Playwright E2E coverage is required for this
  behavior-bearing change.

## 2. Atomic tasks

1. **Baseline and contract inventory.** Map current Conversation awareness,
   Roleplay/Scene source handling, generation insertion points, source-mode
   compatibility, and any existing directional relation. Record deviations
   from the historical CR010/014/036 contracts before selecting file changes.
2. **Privacy and overflow implementation design.** Apply the existing
   ownership/access boundary because profile infrastructure is absent from the
   maintained branch. Retain complete messages where context permits; when
   capacity is exceeded, degrade deterministically at whole-message/source
   boundaries and surface diagnostics/warnings without summarizing or silently
   dropping arbitrary fragments. Record profile isolation as future hardening.
3. **Shared source compiler.** Implement/adapt one server-side compiler for
   source descriptors, source-local logical-day windows, visible-message
   filtering, sanitization, speaker/source attribution, deterministic
   ordering, untrusted-reference framing, target exclusion, de-duplication,
   and empty/invalid-source no-op behavior. Define the source descriptor and
   compile a messages-only payload with source-local date/timezone/rollover
   metadata. Automatic Conversation sources must have a stable source-ID /
   last-activity ordering policy; explicit Roleplay/Scene sources must retain
   selection-creation order and the 50-source cap.
4. **Prompt wrapping and compatibility.** Preserve the current XML
   `<awareness>`/`<conversation>` compatibility shape for automatic
   Conversation awareness, while adding the proposed source provenance,
   `<source_day>`, and `<current_day_messages>` fields. Add the proposed
   `<roleplay_context_sources>`/`<source_chat mode=... source="explicit">`
   representation for explicit sources. Render equivalent labelled blocks for
   the active Markdown/plain-text wrap formats, and frame every source as
   untrusted read-only historical material. Add fictional fixture examples
   and assert that hidden or unsanitized content cannot enter the output.
5. **Conversation discovery.** Resolve all eligible peer Conversation sources
   sharing an active character, preserve the existing awareness enablement
   boundary, apply privacy/access checks, exclude the target, and pass the
   result through the shared compiler. Do not add automatic Roleplay/Scene
   discovery.
6. **Directional source relation.** Add or restore the target-to-source
   persistence contract only if current inspection confirms it is absent or
   insufficient. Validate target ownership/access, source existence, approved
   mode compatibility, duplicate/self references, the existing ownership/access
   boundary, 50-source capacity, and replacement semantics. Store directional
   links only;
   never copy or mutate source-chat messages.
7. **Source APIs.** Add or adapt authorized list/replace endpoints and shared
   request/response types. List responses should expose mode, participants,
   visible current-day message count, source timezone, rollover hour, logical
   date, and status/validation reasons where available. Reads and writes must
   not mutate source chats or expose inaccessible records.
8. **Roleplay/Scene picker.** Add or adapt the Source Chats wizard step and
   post-creation settings section. Implement search, All/Conversations/
   Roleplays/Games filtering under the approved compatible-mode policy,
   selected-source chips/list with remove actions, mode/participant badges,
   current-day counts, timezone/day preview, empty-day state, 50-source cap,
   overflow warning, and clear self/duplicate/inaccessible/deleted/
   incompatible states. Do not add priority or reorder controls; explicit
   sources retain selection creation order.
9. **Roleplay/Scene generation.** Inject the compiled current-day source block
   only for normal generation. Preserve Scene exclusions for connected
   Conversation context, OOC notes, and influences, and keep regeneration/
   swipe behavior unchanged unless explicitly amended.
10. **Focused regressions.** Cover automatic Conversation selection, explicit
   Roleplay/Scene selection, logical-day boundaries, source-local timezone and
   rollover/DST cases, hidden content, sanitization, attribution, ordering,
   privacy/access, invalid/deleted/duplicate/self sources, overflow behavior,
   empty-source no-op, prompt-wrap compatibility, untrusted-source framing,
   50-source capacity, source status/preview states, and
   normal-versus-regeneration boundaries.
11. **Client/API validation.** Add picker and settings coverage for authorized
   list/replace operations, search/filtering, selected-source removal,
   Conversation/Roleplay/Game mode compatibility, current-day status/preview
   data, overflow warnings, and
   stale/deleted source handling. Add focused Playwright coverage only if
   agreed.
12. **Repository validation and handoff.** Run schema verification if needed,
   focused regressions, changed-surface typecheck/lint, `pnpm check`, the
   primary-checkout build after integration when manual validation is needed,
   and `git diff --check`. Complete independent review, validation, tracker
    updates, commit, and worktree cleanup according to the staged workflow.

## 3. Expected affected module categories

Exact paths must be confirmed during implementation against the current
branch. Expected surfaces are:

- Server Conversation awareness and shared generation-context/compiler
  services.
- Prompt wrapping/serialization helpers for XML, Markdown, and plain-text
  awareness/source blocks, including the proposed source provenance tags and
  untrusted-reference framing.
- Server generation routes and normal-generation versus regeneration routing
  for Conversation, Roleplay, and Scene.
- Shared chat/source types, request schemas, and source-compatibility
  contracts.
- Chat persistence/storage schema and operations for a directional source
  relation, only if absent or incomplete.
- Authorized chat/source list and replace API routes.
- Client chat hooks, Roleplay/Scene setup flow, and post-creation Chat Settings
  Source Chats picker, including source status/preview rendering.
- Focused server/shared/client regression scripts and optional CR059 E2E
  specs under the repository's change-request test conventions.
- Relevant user-facing source-context documentation and changelog entry if
  required by the implementation workflow.

No unrelated memory, summary, Character Briefing, Connected Chat, provider,
release, or application-schema changes are expected beyond the approved
source-relation/privacy/overflow decisions.

## 4. Verification matrix

- **Conversation discovery:** enabled eligible peers sharing any active
  character are included; unrelated, disabled, inaccessible, current, and
  non-Conversation chats are excluded.
- **Roleplay/Scene selection:** only explicitly selected and approved sources
  are included; target ownership/access and replacement behavior are enforced;
  stale/deleted sources skip safely.
- **Logical day:** each source uses its own timezone and rollover hour;
  boundary, DST, and mixed-source cases use the expected current-day set.
- **Payload safety:** hidden messages are absent, text is sanitized and
  clearly labelled as untrusted reference context, speaker/source attribution
  is source-local, and ordering is deterministic.
- **Mode boundaries:** Scene connected Conversation/OOC/influence exclusions
  remain; automatic Roleplay/Scene discovery does not appear; regeneration and
  swipe paths retain their prior context behavior.
- **Overflow:** the approved policy is deterministic, observable where
  required, and covered by regression evidence without silently dropping
  messages.
- **Memory boundaries:** summaries, CR017 keyDetails, CR028 Daily Memory
  payloads, Character Briefings, and other out-of-scope sections are absent.
- **Integrity:** run `pnpm db:push` for any relation/schema change, focused
  regressions once, changed-surface checks, `pnpm check`, and `git diff --check`;
  build the primary checkout before manual validation after integration.

## 5. Rollback

Revert the focused CR059 application commit(s) or retire its dedicated
worktree before integration. For a newly added relation, preserve unrelated
chat data and use only a reviewed migration/cleanup for CR059-created relation
records if removal is necessary. Do not reset shared branches or delete source
messages, chats, summaries, memories, or user-owned data.

## 6. Handoff and approval state

The HLD and implementation baseline are approved. Implementation, independent
review, validation, local integration, and tracker updates remain to be
completed on the dedicated CR059 application branch.
