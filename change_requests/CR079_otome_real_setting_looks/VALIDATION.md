# CR079 validation

## Marinara-Engine

Canonical commit: `27f561911a`, based on `743be3a042`. Integrated into local nested `main`; only `change/CR079-otome-real-setting-looks` was pushed. Remote Engine `main` remains parked.

- `node --check scripts/install-backgroundremover.mjs`: passed.
- Focused argument checks: all 12 combinations of Windows/Linux/macOS, default/custom Torch index and skip-Torch override passed.
- Fresh installer in isolated `DATA_DIR`, using Python 3.12: passed. Installed `backgroundremover` 0.4.5, Torch 2.5.1+cpu and torchvision 0.20.1+cpu. No existing newer-Torch environment was used for a live downgrade test.
- `pnpm backgroundremover:install` in the primary Engine checkout: passed with the same versions. Runtime is `packages/server/data/background-remover/`.
- `pnpm build` in the primary Engine checkout: passed. Outputs are `packages/shared/dist/`, `packages/server/dist/` and `packages/client/dist/`.
- Primary built `removeSpriteBackgroundPng(existingLook, 35, "backgroundremover")`: passed. Returned `engine: "backgroundremover"`, 832 × 1216 PNG, 679,531 nearly transparent pixels and 312,969 nearly opaque pixels. Used an existing Otome look from the local gallery; the original real-setting experiment image was no longer in the workspace.
- Real built `spritesRoutes`, registered with Fastify and exercised through `inject`: `GET /api/sprites/cleanup/status` returned 200, `installed: true`, `source: "local"`, cleanup revision 2. No listening server was started for this check.
- Verified no `TORCH_FORCE_NO_WEIGHTS_ONLY_LOAD`, `BACKGROUNDREMOVER_COMMAND` or `BACKGROUNDREMOVER_PYTHON` override was set after runtime configuration loaded.
- Independent installer review: no substantive defects.

Marinara was stopped before the primary installation. Port 7860 was verified closed. The app remains stopped for handoff.

## Marinara-Agents

Canonical commit: `e2ff2538b98f42b45e10d8281d1dd0da2962a45b`, based on `19b421d56`. Fast-forwarded into fork `main`; both `main` and `change/CR079-otome-real-setting-looks` were pushed.

- Focused changed-behavior tests: 59/59 passed.
- Final cut-out regression after the routing refinement: 28/28 passed.
- `npm run test:otome-forge`: 1,086 passed and 3 failed. Failures are the pre-existing Windows assertions: `otome-forge-quiz.regression.ts` expects a POSIX path for `minigames/quiz.ts`; `otome-forge-reduced-effects.regression.ts` expects a POSIX path for `lib/reduced-motion.ts` and has a missing expected source-text match. CR078 recorded the same three failures. This is not a fully green suite.
- `npm run check`: passed (formatting and lint).
- `node scripts/test-catalog-lanes.mjs`: passed.
- `node scripts/validate-package-locales.mjs`: passed.
- `node scripts/tests/catalog-release-notes.regression.mjs`: passed.
- `node scripts/build-feature-packages.mjs otome-forge` and `node scripts/build-fork-catalog.mjs`: passed, with `MARINARA_ENGINE_ROOT` pointing to the primary Engine checkout for the build.
- `node scripts/validate-catalog.mjs`: passed with Git's existing `usr/bin` added to process-local PATH. The first attempt could not find `unzip`.

The regenerated fork v2 and v3 catalogues offer Otome Hearth 0.49.6 from `adunato/Marinara-Agents`. The final archive hash and size match both catalogues: SHA-256 `b648f1bb99672415bb40ab7202d29420f0877420517a117be67b07e3f81f98e3`, 3,463,207 bytes. Independent source review reports no remaining substantive defects after the routing and browser-fallback fixes.

Both dedicated worktrees under `C:/Users/danie/.codex/worktrees/cr079/` were clean and removed after validation and integration. The CR branches remain available locally and on origin.

## Follow-up and limits

- User validation remains: update Otome Hearth from the fork catalogue, repaint a character, and inspect its look, an expression, Home and reader sprites. Existing art is unchanged.
- The user chose to skip additional Playwright E2E validation (2026-12-17).
- Both application forks have GitHub issues disabled. CR079 remains tracked in the parent change-request documents. The troubleshooting translation update is recorded here because a fork translation issue could not be opened.
- Automatic approval review rejected deletion of `.tmp/cr079-remover-test/` and `.tmp/cr079-pip-cache/` without a more specific reason. Both temporary folders remain. Validation logs, argument/runtime probes and the sample cut-out are also under `.tmp/cr079-*`.
- Existing unrelated local changes were preserved.
