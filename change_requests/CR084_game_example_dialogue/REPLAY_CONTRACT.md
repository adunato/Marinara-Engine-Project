# CR084: Example Dialogue in Game Mode

Status: Implemented and merged into local fork `main`. Approved by the user on 2026-12-28.

## Problem

Game Mode sent each party card's description, personality, backstory and appearance, but never its example dialogue. The model read about how a character talks without seeing it, and kept writing polished self-analysis even after the CR083 dialogue rules. The player's persona already had its example dialogue sent.

## Canonical change

- Marinara-Engine `149fadb72a` on `change/CR084-game-example-dialogue` (published), merged into local `main` as `5a1f29b166`. Remote `origin/main` stays parked.

## Behavior to retain

In `packages/server/src/services/generation/game-gm-prompt-runtime.ts`:

- Every library-card party member's example dialogue goes to the GM with the rest of the card, marked as style samples and not story events.
- `{{char}}` becomes that character's own name before the prompt's single macro pass, which would otherwise give the whole party's lines to one name.
- `{{user}}` becomes "Someone", so samples never read as things the player said.
- A card without example dialogue adds nothing.

Not covered: the separate GM character card, tracked NPC companions (they have no library card) and the game creation prompt.

## Proof

- `persona-card-dialogue.regression.ts` checks that two characters' samples arrive under their own names and that a card without samples adds nothing.
- 11/11 focused regression files, server type check and lint, Prettier and a full build pass.
- No test checks the model's behaviour. Manual check pending (user): regenerate a reply or play a new conversation.
