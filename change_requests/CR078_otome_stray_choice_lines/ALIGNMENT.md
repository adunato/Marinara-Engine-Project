# CR078 Otome Hearth stray choice lines: replay contract

Repository: `adunato/Marinara-Agents` fork (`Marinara-Agents/`). Builds on CR077.

## Problem (evidence)

Otome Hearth chapter 1, scene 1 (`beat/main-1/0`) failed with "The model's reply wasn't in the expected format".
The server answered 502 `bad-format`: "this beat has 6 choice points; use at most three". An earlier attempt reported 8.

The rejected reply was recovered from `Marinara-Engine/logs/server-debug.log` (debug level). The repair request
sent to the provider carries the first reply as its assistant message. Connection: NanoGPT,
`deepseek/deepseek-v4.1-flash-uncensored`.

The reply had 13 segments and one real small choice at 3 with three options. After that choice the model kept
writing the scene's ending inside `choices` as five plain lines (`{speaker, text, place|expression}`, no `options`).
Each line counted as a choice point. So the limit of three was not what was broken: the model put the scene's
last lines in the wrong array.

## Change

`packages/otome-forge/src/engine/packages/server/src/services/otome-forge/story/beats.ts`:

- New export `withTrailingLines(reply)`. A run of entries at the end of `choices` that are objects with a string
  `text` and no `options` is moved to the end of `segments`.
- `normalizeBeatReply` applies it first, before `unmasked`.
- The removed-lines note compares against the moved reply.
- A line between two choices has no clear position, so it stays where it is and is refused as before.

Otome Hearth 0.49.5, with a changelog entry. Gacha Forge is untouched.

## Validation

- Real reply, run through `normalizeBeatReply` with a minimal Beth context:
  - HEAD (0.49.4): refused with the exact live message.
  - Fix: accepted, 18 segments, choice small@3.
- New regression test "fork CR078: scene lines written into choices after the last choice end the mainline" in
  `tests/otome-forge-beats.regression.ts`. The file passes 74/74.
- `npm run check`, catalog lanes, locales, validate-catalog, release notes: pass. `npm run test:otome-forge`: 1084/1087; the 3 failures are the known Windows-path ones that fail on unchanged main.
- Canonical commit `19b421d56`.

## Replay

Reapply the `beats.ts` change and the test onto a refreshed upstream, rebuild otome-forge, then run
`node scripts/build-fork-catalog.mjs`. Drop the change if upstream adopts equivalent handling.
