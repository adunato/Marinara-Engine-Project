# CR070 Alignment Contract

- **Canonical application commit:** `6ac53cf838fc47db977fc1c8a204f92150f99599`
- **Base:** nested fork `main` at CR069 commit `89e5a8ea186395296ad397bc8a9f1ef875144813`
- **Dependencies/replay order:** Replay after CR069; no other CR dependency.
- **Integrated destination:** nested application `main` (fast-forward).

## Behavior to preserve

Conversation settings must expose the existing Lorebook Keeper control and
reuse its established toggle, setup, backfill, persistence, and callback
behavior. Roleplay behavior and CR069 runtime admission remain unchanged.
Game and other unsupported modes must not gain this settings control.

## Architecture and touchpoints

The change is client-only. The Conversation settings renderer in
`packages/client/src/components/chat/ChatSettingsDrawer.tsx` shares the
existing built-in-agent presentation/state path; the English locale supplies
the user-facing label, and the focused regression guard is under
`scripts/regressions/conversation-lorebook-keeper-settings.regression.ts`.
Do not infer a new runtime agent, prompt, cadence, targeting, persistence, or
Character Briefing contract from this patch.

## Validation evidence

The canonical branch passed the focused Conversation settings regression,
Prettier verification for changed files, and `git diff --check`. After local
integration, the primary nested checkout passed `pnpm build`; the build
reported only the existing non-fatal circular-chunk warning.
