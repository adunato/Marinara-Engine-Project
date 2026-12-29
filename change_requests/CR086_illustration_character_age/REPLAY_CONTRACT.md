# CR086: Character age in Game Mode illustrations

Status: Implemented and merged into local fork `main`. Approved by the user on 2026-12-29.

## Problem

The AI that writes the picture description was never told to state the character's age, so the image service could draw someone too young or too old.

## Canonical change

- Marinara-Engine `cb89eb7e56` on `change/CR086-illustration-character-age` (published), merged into local `main` as `aa65549525`. Remote `origin/main` stays parked. Depends on CR085.

## Behavior to retain

In the default text of `GAME_NARRATION_SUMMARIZER` (`packages/server/src/services/prompt-overrides/registry/game-assets.ts`):

- A description with a character opens with their name, age and "child" (under 18), "woman" or "man" (18 or older).
- Age and gender come from the supplied appearance details first, then the narration. An age that is not given is never invented.
- The body and clothing fit the age. A child is always fully clothed and shown in a non-sexual, age-appropriate way.
- The text must not name `character_appearance_context`, because that block is not always sent.

Not covered: characters have no separate age field. A saved custom version of this prompt replaces the default. Storyboards are unchanged.

## Proof

- `storyboard-prompts`, `illustration-subject` and `prompt-building` regressions 3/3, server type check, Prettier and full build pass.
- No test checks the model's behaviour. Manual check pending (user).
