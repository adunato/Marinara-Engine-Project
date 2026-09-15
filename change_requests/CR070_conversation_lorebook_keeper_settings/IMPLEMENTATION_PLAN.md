# CR070 Implementation Plan - Conversation Lorebook Keeper Settings

_Status: Approved; implementation-ready._

## 1. Prerequisites and authority

- Re-confirm nested application `main` and create the dedicated worktree and
  branch `change/CR070-conversation-lorebook-keeper-settings`.
- Read application contribution guidance and the client instructions before
  editing client files.
- Inspect the existing Lorebook Keeper settings card/control and the
  Conversation settings renderer.
- Preserve CR069's mode admission and the existing keeper toggle, setup,
  backfill, persistence, and callback contracts.
- The user's direct implementation instruction supplies approval; no separate
  planning pause is required.

## 2. Atomic implementation tasks

1. Trace the existing Lorebook Keeper settings control and identify the
   Conversation settings surface that omits it.
2. Render the existing control from Conversation settings, extracting a small
   shared component only if necessary to avoid duplicating behavior.
3. Add or update a focused client/UI regression proving the control is visible
   and usable in Conversation settings while unsupported modes remain
   unchanged.
4. Inspect the focused diff, run the targeted client check, and run
   `git diff --check`.
5. After local integration into the primary nested checkout, run the required
   production build before handoff.

## 3. Expected affected files

Exact paths must be confirmed during implementation. Expected scope is:

- The Conversation settings component or drawer that renders built-in agent
  controls.
- The existing shared Lorebook Keeper settings component, if a minimal render
  refactor is required.
- A focused client/UI regression covering the settings visibility and mode
  boundary.

No server, shared mode-policy, database, lorebook persistence, prompt,
Character Briefing, release, or unrelated generation files are expected.

## 4. Verification and acceptance cases

- Conversation settings display the Lorebook Keeper control.
- Existing control actions still update the established persisted settings.
- Roleplay settings remain unchanged and continue to expose the control.
- Game and other unsupported settings surfaces do not expose the control.
- Focused UI/client regression passes, `git diff --check` passes, and the
  primary-checkout production build passes after integration.

## 5. Rollback

Revert only the CR070 application commit, restoring the prior settings
rendering while preserving CR069 runtime admission.

## 6. Handoff and escalation

After implementation, hand off to review/validation as required. Escalate any
need to modify mode admission, Lorebook Keeper execution, extraction, cadence,
targeting, persistence, approval, or Character Briefing behavior as a material
scope conflict.
