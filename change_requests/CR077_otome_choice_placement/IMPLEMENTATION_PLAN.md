# CR077 — Implementation Plan

## Prerequisites

- Fork `adunato/Marinara-Agents` cloned to `Marinara-Engine-Project/Marinara-Agents/` (ignored by the parent repo), with remote `upstream` = Pasta-Devs/Marinara-Agents.
- `upstream/main` = `origin/upstream-main` = local `upstream-main` = `origin/main` = `ed8a62e0f` at intake.
- Build dependencies: `npm ci` in the fork worktree; the feature builder reads the Engine's `node_modules` from `../Marinara-Engine` (override with `MARINARA_ENGINE_ROOT`).

## Tasks

1. Create branch `change/CR077-otome-choice-placement` from `main` in a temporary worktree.
2. `sources/forge-kit/player-choices-server.mjs`: in `forgeNormalizeChoiceBeat`, place a big choice on the last segment and read `at === segments.length` as the last segment, before the existing position checks.
3. Regression cases in the forge-kit player-choices tests: big choice at count, big choice mid-scene, small choice at count, and the unchanged rejection of `at > count`.
4. Bump Otome Hearth to 0.49.4 in `scripts/build-feature-packages.mjs`; bump Gacha Forge's patch version; add changelog entries in each package's existing form.
5. Rebuild: `node scripts/build-feature-packages.mjs otome-forge` and `node scripts/build-gacha-forge-package.mjs`.
6. Add `scripts/build-fork-catalog.mjs` and generate `fork-catalog/`.
7. Run the validation listed in the HLD.
8. Commit, merge into fork `main`, push `main` and the change branch, remove the worktree.

## Files affected

- `sources/forge-kit/player-choices-server.mjs`
- `tests/gacha-forge-player-choices.regression.mjs` (or the nearest forge-kit choices test)
- `scripts/build-feature-packages.mjs`, `packages/otome-forge/**` (generated), `packages/gacha-forge/**` (generated), `artifacts/*.zip`, `catalog/**` (generated)
- `scripts/build-fork-catalog.mjs`, `fork-catalog/**` (generated)

## Verification

See the HLD's Validation section.

## Rollback

Point `MARINARA_AGENT_CATALOG_URL` back at the official catalogue (unset it) and reinstall Otome Hearth from there, or revert the CR077 merge on fork `main` and rerun the fork catalogue script.
