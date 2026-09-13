# CR063 Implementation Plan - Character Briefing and Automatic Shared Conversation Context

_Status: Implemented, validated, and integrated into local nested application `main` on 2026-09-13._

## 1. Prerequisites and approval gate

- Use local nested application `main`, which contains CR059 and CR062, and
  create `change/CR063-character-briefing-and-automatic-shared-conversation-context`
  only after the Character Briefing-only scope and CR059 selector/formatter
  reuse or extraction seam are approved.
- Read application contribution guidance and, before the client edit, read
  `Marinara-Engine/packages/client/.instructions.md`.
- Inspect the current CR059 selector/formatter and CR062 Character Briefing
  generation/replacement prompt assembly before selecting final files.
- Confirm that no implementation changes Conversation, Roleplay, Game,
  regeneration, impersonation, other model prompt paths, or Daily Memory
  services/tools/retrieval/injection.

## 2. Atomic implementation tasks

1. **Briefing editor layout.** Change the existing latest-briefing textarea
   default from eight to sixteen rows. Preserve controlled state, Save,
   Generate pre-save, toggle, localization, and multiline behavior.
2. **Character Briefing source selection.** In the Character Briefing
   generation/replacement service, resolve the concrete target character ID and
   reuse or extract CR059's authorized `chats.characterIds` membership and
   preceding logical-day/timezone selection. Honor the established
   `conversationStartForCharacterIds` participant/handover boundary: when
   target-character start markers exist, include only messages after the latest
   marker; pre-marker messages are not target participation. With no marker,
   retain ordinary eligibility. Filter hidden, empty, and unsupported-role
   messages; retain user, assistant, and narrator messages; order by
   `createdAt,id`; and deduplicate source Conversations. There is no current
   chat in this request.
3. **Tagged complete-context compiler.** Reuse or extract the CR059 formatter
   to emit one sanitized XML/Markdown/plain-text-compatible untrusted block
   with source Conversation, source day, message, role/speaker, and
   target-character attribution. Include every eligible message in full; add
   no CR063 size cap, token limit, truncation, or omission diagnostics.
4. **Briefing prompt integration.** Use the existing LLM request mechanism that
   generates or replaces the specific Character Briefing section. Attach the
   compiled block only at that Character Briefing service prompt assembly seam,
   at most once, and leave every other prompt assembler unchanged.
5. **Focused regressions.** Add/update server/shared/client tests for textarea
   rows, source membership and authorization, established logical-day and
   timezone/handover boundaries, filtering, deterministic ordering,
   deduplication, attribution, complete untruncated inclusion, sanitization,
   one-block insertion, no-target behavior, and unavailable sources.
6. **Prompt-boundary regressions.** Prove Character Briefing generation and
   replacement receive the new block, while Conversation, Roleplay, Game,
   regeneration, impersonation, and other model requests do not. Verify CR059
   and CR058 behavior remains unchanged.
7. **Validation and handoff.** Run focused checks, changed-surface
   lint/typecheck, `git diff --check`, and proportionate build/check commands.
   Decide with the user whether focused CR063 Playwright E2E is needed, then
   proceed through independent review, validation, ship, and tracker update.

## 3. Expected affected files

Exact paths must be confirmed after implementation inspection. Expected
surfaces are:

- `packages/client/src/components/characters/CharacterBriefingTab.tsx` and
  any existing Character Briefing localization/test files for the sixteen-row
  default.
- The existing CR059 Conversation selector/formatter and the Character
  Briefing service prompt-assembly module(s), likely under
  `packages/server/src/services/generation/`.
- Focused server/shared/client regression surfaces for the selector, formatter,
  Character Briefing request, and prompt-boundary cases.
- Optional E2E files belong under
  `tests/e2e/specs/change-requests/CR063/` only after agreement.

No Conversation, Roleplay, Game, regeneration, impersonation, generic prompt,
Daily Memory service/tool, provider settings, unrelated persistence, release
metadata, or broad database module should change.

## 4. Verification and acceptance cases

- **Layout:** the textarea renders with sixteen default rows; Save, Generate,
  toggle, and multiline content remain unchanged.
- **Selection/privacy:** only authorized Conversations whose
  `chats.characterIds` contains the concrete briefing target character are
  selected; source IDs are deduplicated; no-target requests receive none; and
  unavailable/inaccessible sources do not fail generation.
- **Day/filtering:** the established preceding logical-day and source-timezone
  window is applied, together with the `conversationStartForCharacterIds`
  participant/handover boundary: a single marker and the latest of multiple
  markers bound inclusion, while no marker retains ordinary eligibility;
  pre-marker messages are excluded. Hidden/empty/unsupported messages are
  excluded; user/assistant/narrator messages sort by `createdAt,id`.
- **Briefing prompt contract:** the specific Character Briefing
  generation/replacement request has at most one tagged, sanitized, untrusted
  block containing complete source/day/message/role/speaker and
  target-character attribution in the active wrap format.
- **Completeness:** all eligible message text is present in full; no CR063
  size cap, token limit, truncation, or omission diagnostic changes the
  request.
- **Prompt boundary:** Conversation, Roleplay, Game, regeneration,
  impersonation, and other non-briefing model requests contain no CR063 block.
- **Compatibility:** CR059 awareness and CR058 Daily Memory retrieval,
  injection, and explicit memory-tool behavior remain unchanged.
- **Integrity:** focused tests, changed-surface lint/typecheck, `git
  diff --check`, and the proportionate app check/build pass, with any
  pre-existing repository failures recorded rather than attributed to CR063.

## 5. Rollback

Revert the focused CR063 application commit(s), retire its temporary worktree,
and leave all source Conversations, Character Briefings, and Daily Memory
records intact. The textarea layout can be reverted independently. Rollback
must not modify Daily Memory services, tools, retrieval, injection, or other
non-briefing prompt paths. No destructive data migration is authorized.

## 6. Approval status and handoff

The Character Briefing-only scope and CR059 reuse/extraction seam were approved
by the user's direct instruction on 2026-09-13 ("go ahead. then merge into main
and build"). The application implementation completed as ordered commits
`9ab666412` and `8c4483fd4`, and was fast-forwarded into local nested `main`.
Focused regressions and the primary shared/server/client build passed. Broad
`pnpm check` remains limited by 1,337 pre-existing formatting failures. Push,
release, upstream alignment, and E2E coverage remain outside this change.

## 6. Completion and handoff

- **Canonical implementation:** `9ab666412` followed by `8c4483fd4`.
- **Integrated destination:** local nested `Marinara-Engine/main` at
  `8c4483fd4`; the dedicated CR worktree and branch were retired.
- **Scope confirmation:** the added context is confined to Character Briefing
  generation/replacement; ordinary prompts and CR058 Daily Memory behavior
  remain unchanged.
- **Residual validation note:** `pnpm check` is blocked by pre-existing
  repository formatting failures (1,337 files). No database schema change was
  present, so `pnpm db:push` was not applicable.
