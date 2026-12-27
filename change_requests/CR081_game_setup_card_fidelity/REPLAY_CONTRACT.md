# CR081: Game Setup Card Fidelity

Status: Implemented and merged into local fork `main` (2026-12-27). Approved by the user on the same date.

## Problem

Creating a game asks the model for a short profile of each character, stored with the game and sent next to the character card on every turn. The prompt asked for "creative content" and an "optional flaw/temptation", with no rule to respect the card, so a profile could contradict it. Example: one had Beth joking when tense or hurt, while her card says the jokes stop.

## Canonical change

- Marinara-Engine `498f841dc2` on `change/CR081-game-setup-card-fidelity` (published), merged into local `main` as `308a2efb6c`. Remote `origin/main` stays parked.

## Behavior to retain

In `buildSetupPrompt`, `packages/server/src/services/game/gm-prompts.ts`:

- The character card is the only authority on personality and speech; only the character's role and stake in the story may be new.
- Abilities are practical skills stated in the card, never personality or humour. Strengths and weaknesses come from the card.
- Voice copies the card's own description of how the character speaks.
- Temptation is something in the story, not a new personality flaw.

Fields, structure and parsing are unchanged. The prompts for recruiting or regenerating a character and for ending a session are unchanged. Existing games keep their saved profiles.

## Proof

- 7/7 focused game prompt and setup regression files, server type check, Prettier and a full build pass.
- No test checks the model's behaviour. Manual check pending (user): create a game and compare the generated profiles with the cards.
