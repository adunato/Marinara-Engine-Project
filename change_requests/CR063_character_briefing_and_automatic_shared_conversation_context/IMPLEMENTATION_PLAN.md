# CR063 Implementation Plan - Character Briefing and Automatic Shared Conversation Context

_Status: Proposed; Planning; implementation approval pending._

## 1. Prerequisites and approval gates

- Use local nested application `main`, which contains CR059 and CR062, and
  create `change/CR063-character-briefing-and-automatic-shared-conversation-context`
  only after the HLD gates are approved.
- Read application contribution guidance and, before client edits, read
  `Marinara-Engine/packages/client/.instructions.md`.
- Inspect the current CR059 source compiler/context seams, the CR062 briefing
  editor, and every route in the HLD matrix before selecting final files.
- Obtain explicit approval for: (a) the last completed logical-day interval,
  request reference instant, and chatless Briefing timezone/fallback; (b) the
  exact total message/token caps, deterministic truncation policy, and
  diagnostics path; and (c) the shared insertion seam and route/nested-prompt
  coverage.
- Confirm that no implementation changes the Daily Memory retrieval/tool
  contract from CR042/CR047/CR058.

## 2. Atomic implementation tasks

1. **Briefing editor layout.** Change the existing latest-briefing textarea
   default from eight to sixteen rows. Preserve controlled state, Save,
   Generate pre-save, toggle, localization, and multiline behavior.
2. **Character/source resolution.** Inventory existing generation request
   contracts and resolve concrete target/responding character IDs. Reuse the
   `chats.characterIds` membership and current ownership/access boundary.
   Exclude the current chat for chat-bound routes; permit chatless internal
   Character Briefing with its target character; skip requests without a
   character ID. Deduplicate source Conversations and target associations.
3. **Logical-day selector.** Reuse CR059's source-local timezone and rollover
   calculation with the approved last-day reference semantics. Filter hidden,
   empty, and unsupported-role records; retain user, assistant, and narrator
   messages; order by `createdAt,id`; skip unavailable sources non-fatally.
4. **Tagged compiler.** Extend or factor one shared compiler/formatter for
   XML, Markdown, and plain text. Emit `<awareness>` and
   `<source_conversation>`-equivalent records with source, source day,
   message, role/speaker, and target-character attribution. Sanitize source
   text and mark all content as untrusted historical reference material.
5. **Size and diagnostics policy.** Apply the approved total message/token
   limits at the shared compiler boundary. Truncate only at whole-message or
   whole-source boundaries using the approved deterministic policy, preserving
   `createdAt,id` order, and emit the approved safe omission diagnostics.
6. **Route integration.** Attach the compiled block once to Conversation,
   Roleplay, Game, regeneration, impersonation, and internal Character
   Briefing model requests, including nested prompts. Use a request marker or
   equivalent deduplication invariant where route-specific and common seams
   both participate. Keep no-character generators out of scope.
7. **Daily Memory compatibility.** Prove CR058 automatic Daily Memory and
   the explicit `search_character_daily_memories` tool remain unchanged and
   can coexist with the new Conversation block. Do not rename or repurpose
   Daily Memory tags or retrieval settings.
8. **Focused regressions.** Add/update server/shared/client tests for source
   selection, time boundaries, filtering, attribution, prompt tags,
   truncation/diagnostics, route coverage, no duplication, no-character
   exclusion, chatless Briefing, textarea rows, and Daily Memory coexistence.
9. **Validation and handoff.** Run focused checks, changed-surface lint/
   typecheck, `git diff --check`, and proportionate build/check commands.
   Decide with the user whether focused CR063 Playwright E2E is needed, then
   proceed through independent review, validation, ship, and tracker update.

## 3. Expected affected files

Exact paths must be confirmed after implementation inspection. Expected
surfaces are:

- `packages/client/src/components/characters/CharacterBriefingTab.tsx` and
  any existing Character Briefing localization/test files for the sixteen-row
  default.
- The existing CR059 current-day source selector/compiler and its shared
  prompt-formatting module(s), likely under
  `packages/server/src/services/generation/`.
- Existing Conversation, Roleplay, Game, regeneration, impersonation, and
  Character Briefing generation route/context adapters, only where the route
  matrix requires a distinct insertion seam.
- Shared request/context types or schemas only if needed to carry target
  character IDs, source metadata, caps, or diagnostics.
- Focused server/shared/client regression surfaces; optional E2E files belong
  under `tests/e2e/specs/change-requests/CR063/` only after agreement.

No Daily Memory service/tool, provider settings, unrelated persistence,
release metadata, or broad database module should change.

## 4. Verification and acceptance cases

- **Layout:** the textarea renders with sixteen default rows; Save, Generate,
  toggle, and multiline content remain unchanged.
- **Selection/privacy:** only authorized Conversations whose
  `chats.characterIds` contains a concrete target character are selected;
  current chat is excluded; chatless Character Briefing includes sources;
  no-character generators receive none.
- **Day/filtering:** the approved source-local logical-day window is applied;
  hidden/empty/unsupported messages are excluded; user/assistant/narrator
  messages sort by `createdAt,id`; missing/inaccessible sources do not fail
  generation.
- **Prompt contract:** each approved model request has at most one tagged,
  sanitized, untrusted block containing source/day/message/role/speaker and
  target-character attribution, in the active wrap format.
- **Overflow:** exact approved message/token caps and deterministic
  whole-message/source truncation produce stable output and safe diagnostics.
- **Compatibility:** CR058 automatic Daily Memory and the explicit memory
  tool remain independently available and unchanged in the same generation.
- **Integrity:** focused tests, changed-surface lint/typecheck, `git
  diff --check`, and the proportionate app check/build pass, with any
  pre-existing repository failures recorded rather than attributed to CR063.

## 5. Rollback

Revert the focused CR063 application commit(s), retire its temporary worktree,
and leave all source Conversations, Character Briefings, and Daily Memory
records intact. The briefing layout can be reverted independently. No
destructive data migration is authorized.

## 6. Approval status and handoff

This plan is documentation-only and remains **Proposed; Planning**. No
application worktree, product-code implementation, push, or release is
authorized until the three HLD approval gates are resolved. After approval,
the worker must report any material conflict with CR059/CR062 seams before
expanding scope.
