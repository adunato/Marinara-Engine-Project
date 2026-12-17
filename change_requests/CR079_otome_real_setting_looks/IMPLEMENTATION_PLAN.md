# CR079: Implementation Plan

## Prerequisites

- HLD approved.
- Marinara-Agents fork at `Marinara-Engine-Project/Marinara-Agents/`, `main` = `19b421d56` (CR078). Build dependencies as in CR077: `npm ci` in the worktree; the feature builder reads the Engine's `node_modules`.
- Marinara-Engine nested `main` = `743be3a042`. The fork is parked: origin `main` is intentionally left elsewhere, so do not push nested `main`. Push only the change branch.
- Engine worktree convention: `Marinara-Engine/CR079_otome_real_setting_looks_worktree`.
- The user's Python is 3.12 (`py -3.12`); 3.13 is also present. Python 3.9–3.11 is not installed.

## Tasks

### Part A: Marinara-Agents

1. Create branch `change/CR079-otome-real-setting-looks` from fork `main` in a temporary worktree.
2. A1: in `prompts.ts`, make `lookFraming` return the room phrase for every look.
3. A2: give looks their own negative without `MATTE_NEGATIVE` and without `busy background, scenery`. Figurines keep the current `LOOK_NEGATIVE`.
4. A3/A4: in `art/cutout.ts` and `hooks/use-sprite-display.ts`, change `"builtin"` to `"backgroundremover"`, and update the comments.
5. A5: update the affected tests.
6. A6: bump the Otome Hearth patch version and add a changelog entry. Rebuild with `node scripts/build-feature-packages.mjs otome-forge`, then run `node scripts/build-fork-catalog.mjs`.
7. Run the Part A validation from the HLD.
8. Commit, fast-forward fork `main`, push `main` and the branch, then remove the worktree. Update `FORK.md`'s change table.

### Part B: Marinara-Engine

9. Create branch `change/CR079-otome-real-setting-looks` from nested `main` in `Marinara-Engine/CR079_otome_real_setting_looks_worktree`.
10. B1: pin torch and torchvision in `scripts/install-backgroundremover.mjs`, `torchInstallArgs`.
11. B2: add the line to `docs/TROUBLESHOOTING.md`.
12. Run the Part B validation from the HLD, using a scratch `DATA_DIR` outside the repository and removing it afterwards.
13. Commit, merge into nested `main`, push the change branch only, then remove the worktree.

### Part C: The user's Marinara

14. Stop Marinara if it is running.
15. In the primary `Marinara-Engine/`, run `PYTHON="$(py -3.12 -c 'import sys;print(sys.executable)')" pnpm backgroundremover:install`.
16. Run `pnpm build` in the primary checkout. Do the Part C check with `removeSpriteBackgroundPng` on `scratchpad/out/regex_test.png`, or any real-setting look, with no `TORCH_FORCE_NO_WEIGHTS_ONLY_LOAD`.
17. Leave no server running.

### Close

18. Write `ALIGNMENT.md` with both canonical commits and the replay intent, update the tracker row, and commit the parent docs.

## Files affected

**Marinara-Agents:**
- `packages/otome-forge/src/engine/packages/server/src/services/otome-forge/prompts.ts`
- `packages/otome-forge/src/engine/packages/server/src/services/otome-forge/art/cutout.ts`
- `packages/otome-forge/src/engine/packages/client/src/features/otome-forge/hooks/use-sprite-display.ts`
- Otome Hearth tests for look framing, look negative and the cut-out engine
- `scripts/build-feature-packages.mjs` and the Otome Hearth changelog
- Generated: `packages/otome-forge/**`, `artifacts/*.zip`, `catalog/**`, `fork-catalog/**`
- `FORK.md`

**Marinara-Engine:**
- `scripts/install-backgroundremover.mjs`
- `docs/TROUBLESHOOTING.md`

**User data (not committed):**
- `Marinara-Engine/packages/server/data/background-remover/`

## Verification

See the HLD's Validation section.

Implementation clarifications (2026-12-17):
- Worktrees used `C:/Users/danie/.codex/worktrees/cr079/Marinara-Engine` and `C:/Users/danie/.codex/worktrees/cr079/Marinara-Agents` so they could be attached to Codex. Both were committed, validated and removed.
- Scratch installer data stays inside the parent workspace's `.tmp/`, following its filesystem boundary. Automatic approval review blocked its deletion; see `VALIDATION.md`.
- The shared cut-out queue also serves flat-matte art. It now carries an optional engine choice, with matte URLs identified by the figurine, kitten and mixed sticker callers. These art types retain their existing cleanup behavior.
- Real-setting looks fail closed when the cleanup revision is unknown or too old, including after a browser status-request failure. They never request legacy `auto` cleanup.
- The original experimental real-setting image is unavailable. The runtime check uses an existing local Otome look, as the user allowed.
- Both forks have GitHub issues disabled. The existing CR documents remain the tracking source.

Exact completion evidence is recorded in `VALIDATION.md` and the replay contract in `ALIGNMENT.md`.

## Rollback

- **Part A:** revert the commit on fork `main`, rebuild, regenerate `fork-catalog/`, then reinstall the previous Otome Hearth version.
- **Part B:** revert the commit on nested `main`.
- **Part C:** delete `packages/server/data/background-remover/`. Marinara then falls back to built-in cleanup.
