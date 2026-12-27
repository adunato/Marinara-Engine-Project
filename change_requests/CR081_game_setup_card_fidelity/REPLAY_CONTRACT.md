# CR081: Game Setup Card Fidelity

Status: Implemented and merged into local fork `main` (2026-12-27). Approved by the user on the same date.

## Problem

Creating a game asks the model for a short profile of each character, stored with the game and sent next to the character card on every turn. The prompt asked for "creative content" and an "optional flaw/temptation", with no rule about the card, so a profile could contradict it. Example: one had Beth joking when tense or hurt, while her card says the jokes stop. A first version told the model to copy from the card; that removed the contradiction but only duplicated the card, so the user rejected it.

## Canonical change

- Marinara-Engine `498f841dc2` and `0a3807a912` (superseded wording) and `4d3d8b28db` (final wording) on `change/CR081-game-setup-card-fidelity` (published), merged into local `main` as `308a2efb6c`, `64b1072997` and `593a5e899c`. Remote `origin/main` stays parked.

## Behavior to retain

In `buildSetupPrompt`, `packages/server/src/services/game/gm-prompts.ts`:

- Every profile field stays and complements the card: it says what is new in this story (role, advantages, problems, goals) and never repeats or changes the card's personality, speech, background or looks.
- Strengths are advantages of the character's position; weaknesses are what makes this story harder for them. Neither describes personality.
- Voice is only what they call the player and others in this story, not how they talk.
- The wording stays generic, with no setting-specific examples.
- Temptation is an offer or shortcut in the story, not a flaw.

Fields, structure and parsing are unchanged. The prompts for recruiting or regenerating a character and for ending a session are unchanged. Existing games keep their saved profiles.

## Proof

- 7/7 focused game prompt and setup regression files, server type check, Prettier and a full build pass.
- No test checks the model's behaviour. Manual check pending (user): create a game and compare the generated profiles with the cards.
