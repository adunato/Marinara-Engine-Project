# CR070 - Conversation Lorebook Keeper Settings

_Status: Implementation approved; planning complete; implementation-ready._

## 1. Problem

CR069 admits the built-in Lorebook Keeper to Conversation mode at runtime, but
the Conversation settings surface does not render the existing Lorebook Keeper
control. Users therefore cannot enable or configure the capability from a
Conversation chat.

## 2. Goals

- Expose the existing Lorebook Keeper control in Conversation settings.
- Reuse the current toggle, setup, and backfill behavior already used by the
  supported settings surface.
- Preserve the CR069 runtime admission and all existing Roleplay behavior.

## 3. Scope and non-goals

### In scope

- The Conversation settings UI surface that lists configurable built-in
  agents.
- A focused client/UI regression proving the Lorebook Keeper control is
  available for Conversation settings.

### Out of scope

- Changes to Lorebook Keeper prompt, inputs, extraction, cadence, targeting,
  persistence, deduplication, locked-entry handling, or approval semantics.
- Changes to mode admission or any server/runtime behavior delivered by CR069.
- Character Briefing migration or replacement.
- Enabling or exposing the keeper in Game or other modes.

## 4. Base and branch intent

- Application base: nested application `main`; implementation must re-confirm
  the exact base before creating its worktree.
- Planned application branch: `change/CR070-conversation-lorebook-keeper-settings`.
- Application implementation must use a dedicated nested application worktree.
- The user's direct instruction authorizes implementation, local merge, and
  build; no remote push, pull request, release, or upstream alignment is
  authorized.

## 5. Proposed solution

Add the existing Lorebook Keeper settings card/control to the Conversation
settings rendering path, sharing the established state and callbacks rather
than introducing a Conversation-specific configuration model. If the current
component is generation-only, extract the smallest reusable presentation seam
needed to render it in both supported settings surfaces.

## 6. Invariants and acceptance expectations

- A Conversation user can see and enable the existing Lorebook Keeper from
  Conversation settings.
- Existing toggle, setup, backfill, and persisted settings behavior is reused.
- Roleplay settings and CR069 Conversation runtime admission remain unchanged.
- No duplicate agent registration or alternate execution path is introduced.
- Game and other unsupported modes remain unchanged.

## 7. Risks and validation

- **UI duplication or callback drift:** prefer reuse or a minimal shared
  component, then verify the control's existing callbacks remain wired.
- **Mode overexposure:** focused UI regression must confirm Conversation is
  shown without exposing the control in unsupported settings surfaces.
- **Regression:** run the focused client test/check and `git diff --check`; the
  primary application build is required after local integration per repository
  guidance.

## 8. Rollback

Revert the single CR070 application commit to remove the Conversation settings
control while retaining CR069's runtime admission and all existing keeper
behavior.

## 9. Handoff

Implementation may proceed directly on the planned branch. Any need to change
server admission, keeper behavior, persistence, or Character Briefing is a
scope conflict that must be reported before expanding this CR.
