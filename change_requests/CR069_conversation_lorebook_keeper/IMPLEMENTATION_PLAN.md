# CR069 Implementation Plan - Conversation Lorebook Keeper

_Status: Approved; implementation-ready._

## 1. Prerequisites and authority

- Re-confirm nested application `main` and create the dedicated worktree and
  branch `change/CR069-conversation-lorebook-keeper`.
- Read application contribution guidance before editing application files.
- Inspect the existing mode policy/capability catalog and its focused tests.
- Preserve the existing Lorebook Keeper prompt, scheduler, context assembly,
  structured response handling, lorebook writes, and approval behavior.
- The user's direct implementation instruction supplies approval; no separate
  planning pause is required.

## 2. Atomic implementation tasks

1. Trace the built-in agent admission path and identify the authoritative
   Conversation mode policy/catalog entry and regression surface.
2. Add `lorebook-keeper` to Conversation admission at that existing seam,
   without changing any other mode's admission.
3. Add or update a focused regression proving Conversation admission, retained
   Roleplay admission, and unchanged exclusions for Game/other modes as
   applicable to the existing policy matrix.
4. Inspect the focused diff, run the targeted policy/catalog check, and run
   `git diff --check`; report any evidence that the shared keeper contract must
   expand before making further edits.

## 3. Expected affected files

Exact paths must be confirmed during implementation. Expected scope is:

- The shared mode-policy and/or built-in agent capability catalog that currently
  excludes Lorebook Keeper from Conversation.
- The focused shared/server regression covering built-in agent mode admission.

No client, database, lorebook persistence, prompt, Character Briefing, release,
or unrelated generation files are expected.

## 4. Verification and acceptance cases

- Conversation mode admits the existing `lorebook-keeper`.
- Roleplay mode remains admitted.
- Game and other non-target modes remain unchanged.
- The existing keeper post-response path is still selected; no duplicate or
  alternate execution path is introduced.
- Focused policy/catalog regression passes.
- `git diff --check` passes.

## 5. Rollback

Revert only the CR069 application commit, restoring the prior Conversation
admission matrix. Preserve all existing Lorebook Keeper and Character Briefing
behavior.

## 6. Handoff and escalation

After implementation, hand off to review and validation. Escalate any need to
change keeper extraction, cadence, target resolution, persistence, approval,
or Character Briefing behavior as a material scope conflict.
