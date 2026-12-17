# CR077 — Otome Hearth Choice Placement

Status: Approved for implementation (2026-12-17, user instruction)
Owner: Marinara-Agents fork (`adunato/Marinara-Agents`)
Scope: Otome Hearth scene generation rejects scenes whose final choice is placed one line past the end; fix in the add-on source and publish it through a fork catalogue

## Problem

Otome Hearth (`otome-forge` 0.49.3) writes each scene by asking the narration model for a JSON object: a `segments` array (the scene's lines) and an optional `choices` array. Each choice names, in `at`, the zero-based index of the line it follows. The segments carry no numbers, so the model has to count its own output to fill in `at`.

A chapter's last scene may end with one "big" choice, which the rules require on the very last line. Models often write the line count instead of the last index (`"at": 23` for lines 0–22). `forgeNormalizeChoiceBeat` in `sources/forge-kit/player-choices-server.mjs` rejects the whole scene for that. The repair turn makes the model rewrite the entire scene, which repeats the count, and after one repair the add-on shows "The model's reply wasn't in the expected format".

Observed on 2026-12-17 with `deepseek/deepseek-v4.1-flash-uncensored` (NanoGPT, non-thinking): the prologue's only scene, which is the chapter's terminal beat, failed every attempt. Server response: `choice 2's "at" is 23; it must be the zero-based index of a mainline segment, 0 to 22`.

Otome Hearth is not part of the Marinara-Engine repository. It is built from Pasta-Devs/Marinara-Agents and installed from that repository's catalogue, so the fix has to live in a fork of that repository.

## Goals

- A scene whose big choice is placed anywhere other than the last line is still accepted, with the choice on the last line.
- A choice placed exactly one past the last line is treated as the last line instead of rejecting the scene.
- Every other choice rule stays as strict as it is now.
- The fixed add-on installs into the user's Marinara through a catalogue the fork controls, while the fork stays easy to resync with Pasta-Devs.

## Proposed solution

### Source fix (forge-kit)

In `forgeNormalizeChoiceBeat`, before validating a choice's position:

- A big choice's position is set by the code: it is always the last mainline segment. The model's `at` for a big choice is ignored, so the big-choice position error can no longer occur.
- Any other choice whose `at` equals the segment count (one past the end) is read as the last segment.

Out-of-range values beyond that, non-integers, duplicates and every other rule keep their current errors. The prompt text is unchanged: it still asks for the right index, and the code now tolerates the predictable slip.

`sources/forge-kit/` is shared with Gacha Forge, so both packages pick up the fix. Both are rebuilt with the repository's own builders, and both get a patch version bump (Otome Hearth 0.49.3 → 0.49.4).

### Fork publication

Pasta-Devs' builders and validator hard-code artifact URLs under `raw.githubusercontent.com/Pasta-Devs/Marinara-Agents/main/artifacts/`. A fork catalogue built the normal way would point Marinara at Pasta-Devs' unpatched artifacts.

Add one fork-only script, `scripts/build-fork-catalog.mjs`. It copies the generated catalogue family (`catalog/v*/catalog.json`, `catalog/catalog.json` and their `notes.json`/`store.json` sidecars) into `fork-catalog/` at the same depth, and rewrites each package's artifact and documentation URLs to `adunato/Marinara-Agents/main`. `catalog/` itself stays byte-identical to what upstream's builders produce, so upstream validation passes and upstream syncs never conflict on it. The sidecars' relative paths (`../../store/...`) resolve the same way from `fork-catalog/v*/`.

The user points Marinara at the fork with `MARINARA_AGENT_CATALOG_URL=https://raw.githubusercontent.com/adunato/Marinara-Agents/main/fork-catalog/v2/catalog.json`. Marinara treats it as a custom catalogue and downloads artifacts from the listed URLs without host restrictions.

### Branch model

Same as Marinara-Engine: `upstream-main` mirrors `Pasta-Devs/Marinara-Agents` `main` (also published as `origin/upstream-main`), fork `main` is `upstream-main` plus retained CR patches, and work happens on `change/CR077-otome-choice-placement` in a temporary worktree.

## Risks

- **Shared code.** Gacha Forge changes too. The change only accepts scenes that were previously rejected, and its regression suite runs.
- **Mid-scene big choice.** A big choice placed earlier, with lines after it, now moves to the end. The prompt already forbids mainline lines after a big choice, so the outcome matches what the rules intend.
- **Sync upkeep.** Each upstream sync must rerun the builders and `build-fork-catalog.mjs`, or `fork-catalog/` goes stale. The user also receives every package update through the fork, so updates wait for a sync.
- **Executable package change.** Per Marinara-Agents rules, a change to executable package code needs explicit validation notes. They are recorded in `ALIGNMENT.md`.

## Validation

- New regression cases for both rules in the forge-kit player-choices tests, plus the existing Otome Hearth and Gacha Forge suites.
- Repository gates: `npm run check`, `node scripts/test-catalog-lanes.mjs`, `node scripts/validate-package-locales.mjs`, `node scripts/validate-catalog.mjs`, `node scripts/tests/catalog-release-notes.regression.mjs`.
- `fork-catalog/v2/catalog.json` entries resolve: the Otome Hearth artifact URL serves bytes matching the catalogue checksum once pushed.
- Manual (user): point Marinara at the fork catalogue, update Otome Hearth, restart, open the prologue and press Continue.
