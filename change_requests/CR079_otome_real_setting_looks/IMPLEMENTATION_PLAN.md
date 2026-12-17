# CR079: Implementation Plan

## Prerequisites

- HLD approved, including its three user decisions.
- Fork `adunato/Marinara-Agents` at `Marinara-Engine-Project/Marinara-Agents/`, `main` = `19b421d56` (CR078).
- Build dependencies as in CR077 (`npm ci` in the worktree; the feature builder reads the Engine's `node_modules`).

## Tasks

1. Create branch `change/CR079-otome-real-setting-looks` from fork `main` in a temporary worktree.
2. `packages/otome-forge/src/engine/packages/server/src/services/otome-forge/prompts.ts`: change the look framing and look negative as described in the HLD.
3. `.../otome-forge/art/cutout.ts` and `.../client/src/features/otome-forge/hooks/use-sprite-display.ts`: change the requested cleanup engine.
4. Update the affected Otome Hearth tests.
5. Bump the Otome Hearth patch version, add a changelog entry, rebuild with `node scripts/build-feature-packages.mjs otome-forge`, then run `node scripts/build-fork-catalog.mjs`.
6. Run the validation listed in the HLD.
7. Commit, merge into fork `main`, push, remove the worktree; record `ALIGNMENT.md` and the tracker.

## Files affected

- `packages/otome-forge/src/engine/packages/server/src/services/otome-forge/prompts.ts`
- `packages/otome-forge/src/engine/packages/server/src/services/otome-forge/art/cutout.ts`
- `packages/otome-forge/src/engine/packages/client/src/features/otome-forge/hooks/use-sprite-display.ts`
- Otome Hearth tests touching look framing and the cut-out engine
- Generated: `packages/otome-forge/**`, `artifacts/*.zip`, `catalog/**`, `fork-catalog/**`

## Verification

See the HLD's Validation section.

## Rollback

Revert the CR commit on fork `main`, rebuild and regenerate `fork-catalog/`, then reinstall the previous Otome Hearth version from the fork catalogue.
