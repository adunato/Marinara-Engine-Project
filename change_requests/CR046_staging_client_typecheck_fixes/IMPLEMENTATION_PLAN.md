# CR046 Implementation Plan — Staging Client TypeScript Build Fixes

## Status

Planning. This plan scopes the later application work and does not create an
application worktree or modify the nested `staging` checkout.

## Prerequisites

- Confirm local `staging` resolves to `cac782f1b06539c2c354f864ed0acc4bfd410b7c`.
- Create the dedicated temporary worktree and branch
  `change/CR046-staging-client-typecheck-fixes` from `staging` during the
  Worktree stage.
- Read the client instructions before editing client files.
- Preserve all unrelated worktree changes and keep the primary application
  checkout untouched.

## Atomic tasks

1. Create/adopt the isolated CR046 worktree from the staging base.
2. Update `ChatModeIconProps` in `packages/client/src/components/chat/ChatModeIcon.tsx`
   to preserve the `LucideProps` contract while adding the required `mode` prop;
   verify all existing icon call sites remain valid.
3. Annotate the two select `onChange` callbacks in
   `packages/client/src/components/chat/EncounterModal.tsx` with the actual
   `HTMLSelectElement` change event type.
4. Annotate the document pointer/keyboard handlers and button `ref` callback in
   `packages/client/src/components/chat/QuickReplyMenu.tsx` with the DOM types
   required by their APIs.
5. Annotate the drag, pointer, and related callbacks in
   `packages/client/src/components/layout/ChatSidebar.tsx` and
   `packages/client/src/components/panels/ConnectionsPanel.tsx` without
   changing event handling behavior.
6. Run the focused client build and inspect the diagnostics; run `pnpm check`
   when the focused build is clean or when required to validate cross-package
   effects.
7. Run `git diff --check`, review the final diff for scope, and commit the
   application changes on the CR branch.

## Planned application areas

- `packages/client/src/components/chat/ChatSettingsDrawer.tsx`
- `packages/client/src/components/chat/HomeBrowserHub.tsx`
- `packages/client/src/components/chat/RecentChats.tsx`
- `packages/client/src/components/chat/EncounterModal.tsx`
- `packages/client/src/components/chat/QuickReplyMenu.tsx`
- `packages/client/src/components/layout/ChatSidebar.tsx`
- `packages/client/src/components/panels/ConnectionsPanel.tsx`
- `packages/client/src/components/chat/ChatModeIcon.tsx`

## Verification

- Confirm the CR branch is based on the intended staging commit.
- Run the client build (`pnpm --filter @marinara-engine/client build`) and
  confirm it exits successfully with no listed TypeScript diagnostics.
- Run `pnpm check` as the proportional cross-cutting baseline if available.
- Run `git diff --check` and inspect changed-file scope.
- Record any repository-wide unrelated baseline failure separately rather than
  weakening the TypeScript configuration.
- E2E is not planned: these are compile-time contract/annotation repairs with
  no intended behavior change. Add focused E2E only on explicit user request.

## Rollback

Before integration, remove the isolated CR046 worktree/branch or revert its
focused application commit. Do not reset, rewrite, or modify `staging`; the
source commits and CR044 implementation remain unchanged.
