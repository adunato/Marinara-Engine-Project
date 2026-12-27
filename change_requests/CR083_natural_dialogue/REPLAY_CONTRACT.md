# CR083: Natural Dialogue

Status: Implemented and merged into local fork `main`. Approved by the user on 2026-12-27.

## Problem

Game Mode characters gave long, polished speeches analysing their own feelings, and recited facts from their character card as confessions. In the reviewed game one character spoke 194 to 255 words per reply without a pause. The model's notes showed it knew the card's way of speaking but followed its own recent replies instead.

## Canonical change

- Marinara-Engine `128a66bd0b` on `change/CR083-natural-dialogue` (published), merged into local `main` as `28222fd532`. Remote `origin/main` stays parked.

## Behavior to retain

In the `<output_format>` rules in `packages/server/src/services/game/gm-prompts.ts`:

- Characters use everyday words and short sentences, with no speeches.
- Their way of talking comes from the character card, even if earlier replies drifted from it.
- The card describes how they behave; they do not explain it about themselves.
- In a conversation, a character makes one point, then stops so the player can answer.

The user rejected an extra planning instruction ("decide what they would really say out loud") as meaningless. Do not add it.

## Proof

- 7/7 focused game prompt and setup regression files, server type check, Prettier and a full build pass.
- No test checks the model's behaviour. Manual check pending (user): play a conversation and see whether replies are short and plain.
