# CR069 - Conversation Lorebook Keeper

_Status: Implementation approved; planning complete; implementation-ready._

## 1. Problem

The built-in Lorebook Keeper already performs post-response durable-fact
extraction and writes through the existing lorebook targeting, persistence, and
chat-level approval flow for Roleplay. Conversation mode does not currently
admit this agent, even though the shared pipeline can provide its required
conversation context.

## 2. Goals

- Make the existing built-in `lorebook-keeper` available in Conversation mode.
- Preserve its current post-response scheduling, input construction, structured
  output contract, lorebook targeting, locked-entry handling, deduplication,
  persistence, and chat-level write-approval behavior.
- Leave existing Roleplay availability and behavior unchanged.

## 3. Scope and non-goals

### In scope

- The mode policy and/or agent capability catalog that controls built-in
  Lorebook Keeper admission.
- A focused regression proving Conversation admission and preserving the
  existing mode boundary.

### Out of scope

- Changes to the Lorebook Keeper prompt, extraction rules, input context, or
  cadence.
- Changes to lorebook entry schemas, targeting aliases, persistence,
  deduplication, locked-entry behavior, or approval UX.
- Character Briefing migration, replacement, deterministic injection, or other
  changes to Character Briefing.
- Enabling the keeper in Game or any other mode not covered by this request.

## 4. Base and branch intent

- Application base: nested application `main`; implementation must re-confirm
  the exact base before creating its worktree.
- Planned application branch: `change/CR069-conversation-lorebook-keeper`.
- Application implementation must use a dedicated nested application worktree.
- The user's direct instruction authorizes implementation and local validation;
  no remote push, pull request, release, or upstream alignment is authorized.

## 5. Proposed solution

Extend the existing built-in agent mode policy/capability admission so
`lorebook-keeper` is included for Conversation. Reuse the current post-response
execution path and all existing shared lorebook write handling. Do not add a
Conversation-specific prompt or persistence path, and do not broaden admission
to Game or unrelated modes.

## 6. Invariants and acceptance expectations

- Conversation mode recognizes and can schedule the existing
  `lorebook-keeper` using its current post-response trigger.
- The keeper receives the same established inputs and emits the same JSON
  update contract in both supported modes.
- Existing targeting, exact-entry matching, locked-entry protection,
  deduplication, persistence, and chat-level approval semantics are unchanged.
- Roleplay behavior remains unchanged.
- Game and other non-target modes remain unchanged.
- No Character Briefing behavior changes.

## 7. Risks and validation

- **Policy overreach:** a focused mode-policy/catalog regression must prove that
  only Conversation is newly admitted and existing exclusions remain intact.
- **Pipeline divergence:** verify the new admission reaches the existing
  post-response keeper path without adding a separate implementation.
- **Unintended behavior changes:** review the focused diff and run the smallest
  relevant policy/catalog test; no database or release validation is expected.

## 8. Rollback

Revert the single CR069 application commit to remove Conversation admission;
Roleplay Lorebook Keeper behavior and all shared lorebook handling remain
unchanged.

## 9. Handoff

Implementation may proceed directly on the planned branch, followed by focused
validation and review. Any need to modify extraction, cadence, lorebook write
semantics, or Character Briefing is a scope conflict that must be reported
before expanding this CR.
