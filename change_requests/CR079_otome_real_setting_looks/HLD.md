# CR079: Otome Hearth Real-Setting Looks

Status: Implemented and integrated (2026-12-17). Approved by user instruction on the same date. Otome Hearth 0.49.6 is published on the Agents fork; the Engine installer fix is integrated into local `main` and published on its change branch. The local remover is installed and verified. See `VALIDATION.md` for checks and remaining manual validation.
Owner: two repositories.
- Marinara-Agents fork (`adunato/Marinara-Agents`), for Otome Hearth.
- Marinara-Engine (nested app repository), for the AI background remover installer.

Scope:
- Otome Hearth paints character looks in a real setting instead of a flat chroma backdrop.
- Their cut-outs use Marinara's AI background remover.
- Marinara's remover installer installs a PyTorch that can load the remover's model.
- The remover is installed into the user's Marinara.

## Problem

Otome Hearth (`otome-forge`) paints every character look (portrait, outfit, side sprite, banner look) on a flat backdrop.
- `lookFraming` in `prompts.ts` appends `plain flat solid chroma <green|magenta|cyan> #XXXXXX background`.
- Every look call site passes `matte: true`.
- The add-on then asks Marinara to cut the person out with `engine: "builtin"` in `art/cutout.ts`. That is colour keying of the flat backdrop.

Evidence, gathered 2026-12-17. The setup was Krea 2 Turbo plus the Krea 2 Identity Edit LoRA, Beth's avatar and a fixed seed. The user judged quality.
- Otome's exact look prompt on its chroma backdrop: the person is degraded, faces included.
- The same prompt with the add-on's grey wording (`plain flat mid-grey background`): also degraded.
- The same prompt with the backdrop phrase replaced by `standing in a softly lit room, daylight from a window, background slightly out of focus`: good.
- Marinara's built-in colour keying on today's looks: poor.
- Marinara's AI remover on the real-setting look: good cut-out. The remover is `backgroundremover` (U²-Net), run through Marinara's own `removeSpriteBackgroundPng` with `engine: "backgroundremover"`.

Expressions are edits of the look, and their prompt preserves its background. They inherit the look's setting.

Marinara's remover is optional. It is installed by `pnpm backgroundremover:install` (`scripts/install-backgroundremover.mjs`). That script installs unpinned `torch`/`torchvision`, which today means 2.16.
- `backgroundremover` 0.4.5 loads `u2net.pth` with `torch.load` and no `weights_only` argument.
- PyTorch ≥ 2.6 defaults to `weights_only=True` and refuses that old-format checkpoint (`_pickle.UnpicklingError`, observed 2026-12-17).
- Marinara's managed-cache code reads that as a corrupt model, deletes it, re-downloads it, fails again, then falls back to colour keying. So a fresh install never works.

## Goals

- Character looks are painted in a real, softly lit setting, never on a flat backdrop.
- Their cut-outs come from Marinara's AI background remover.
- `pnpm backgroundremover:install` produces a remover that loads its model, with no extra settings.
- The user's Marinara has the remover installed.
- Nothing changes for other art: places, CGs, keepsakes, selfies, couple photos, stickers, kittens and figurines.

## Proposed solution

Paths in Part A are relative to `packages/otome-forge/src/engine/packages/` in Marinara-Agents.

### Part A: Otome Hearth (Marinara-Agents fork)

A1. **Look backdrop** (`server/src/services/otome-forge/prompts.ts`, `lookFraming`, ~line 6608).
- Return `full body, standing, neutral pose, standing in a softly lit room, daylight from a window, background slightly out of focus` for every look, whether or not `matte` is set.
- `lookMatte`/`MATTES` stay; stickers, kittens and figurines still use them.
- `LOOK_FRAMING` (the grey variant) becomes the same room phrase, or is removed if unused.

A2. **Look negative** (same file).
- The look path (~line 6765) stops adding `MATTE_NEGATIVE` (`cast shadow, floor shadow, gradient background, colour spill`).
- It also stops adding `busy background, scenery`.
- `LOOK_NEGATIVE` is shared with figurines (~line 7216), so split it: figurines keep the current list, and looks get the list without those two tags.

A3. **Cut-out engine** (`server/src/services/otome-forge/art/cutout.ts`, ~line 99). Request `engine: "backgroundremover"` where it now requests `"builtin"` (revision ≥ 2).
- A missing or failing remover then returns an error, never a colour-keyed result.
- The add-on already records that as a failed cut-out, and Home shows the uncut look.
- Update the adjacent comment, which explains the flat-matte reasoning.
- Implementation clarification: this helper also cleans stickers, kittens and figurines. Route those matte images through their existing built-in/legacy-auto path; request AI only for looks and their expressions. If the host's cleanup revision is unavailable, fail a look cut-out instead of requesting `auto`.

A4. **Speaker-sprite cut-out** (`client/src/features/otome-forge/hooks/use-sprite-display.ts`, ~line 59). Same change from `"builtin"` to `"backgroundremover"`.
- Fail the cut-out when cleanup status is unavailable rather than requesting `auto`; the original look remains visible.

A5. **Tests.** Update the existing Otome Hearth tests that assert the look framing, the look negative and the cut-out engine.

A6. **Release.**
- Bump the Otome Hearth patch version in `scripts/build-feature-packages.mjs` and add a changelog entry.
- Rebuild with `node scripts/build-feature-packages.mjs otome-forge`.
- Regenerate `fork-catalog/` with `node scripts/build-fork-catalog.mjs`, as in CR077 and CR078.

### Part B: Remover installer (Marinara-Engine)

B1. **`scripts/install-backgroundremover.mjs`, `torchInstallArgs`.** Pin `torch<2.6` and `torchvision<0.21` in all three branches: CPU index, macOS, and a custom `BACKGROUNDREMOVER_TORCH_INDEX_URL`.
- Add a comment giving the reason: backgroundremover's `torch.load` and the `weights_only` default since 2.6.
- Leave `BACKGROUNDREMOVER_SKIP_TORCH` unchanged.
- Rerunning the installer over an existing venv downgrades torch, which repairs existing installs.

B2. **`docs/TROUBLESHOOTING.md`** (the backgroundremover section, ~line 270). Add one line: the installer pins PyTorch below 2.6 because newer versions cannot load the remover's model; run `pnpm backgroundremover:reinstall` to repair an older install.

### Part C: Install into the user's Marinara

C1. **Run the installer.** After Part B is merged into nested `main`, run `pnpm backgroundremover:install` in the primary `Marinara-Engine/` checkout.
- The user has Python 3.12 and 3.13, not 3.9–3.11, so pass `PYTHON=<path of py -3.12>`.
- torch 2.5.x has CPU wheels for 3.12.
- The install goes into Marinara's data folder (`packages/server/data/background-remover`).

C2. **Restart Marinara** if it is running, so its cleanup status sees the remover.

## Risks

- **Expressions** keep the room background, so their cut-outs also depend on the AI remover. CPU runs take seconds per image.
- **Uncut looks** now show a room wherever the add-on falls back to them: Home while a cut-out is pending or failed, and phone stickers.
- **Existing art** is unchanged. Each character must be repainted to benefit.
- **Cut-out quality** was checked on one look only. Hair and loose clothing edges vary.
- **Pinned PyTorch.** torch 2.5 stops receiving fixes. The pin can be lifted once `backgroundremover` passes `weights_only=False` or ships a new-format checkpoint.
- **Remover missing elsewhere.** Users of the fork add-on without the remover get no cut-outs: the uncut look is shown instead of a colour-keyed one.

## Validation

- **Part A.** Run the updated Otome Hearth tests and the otome suite. Run the repository gates used in CR077: `npm run check`, `node scripts/test-catalog-lanes.mjs`, `node scripts/validate-package-locales.mjs`, `node scripts/validate-catalog.mjs` and `node scripts/tests/catalog-release-notes.regression.mjs`.
- **Part B.** In a scratch `DATA_DIR`, the patched installer completes and `python -c "import torch; print(torch.__version__)"` reports 2.5.x. In Marinara-Engine, `pnpm check` or a focused lint of the script is enough.
- **Part C.**
  - Run Marinara's `removeSpriteBackgroundPng(<real-setting look>, 35, "backgroundremover")` from the primary checkout's built server, with no extra environment variables. It returns `engine: "backgroundremover"` and a transparent PNG.
  - `GET /api/sprites/cleanup/status` reports the remover as available.
- **Manual (user).** Update Otome Hearth from the fork catalogue, repaint a character, then check its look, an expression, Home and the reader sprites.
