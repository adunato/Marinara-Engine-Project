# CR080: Game Dialogue Tone

Status: Implemented and merged into local fork `main` (2026-12-27). Approved by the user on the same date.

## Problem

In Game Mode, characters sounded sarcastic, controlled and alike. The built-in Game Master prompt gave the narrator a snarky personality, and the same model voices every character. The link between each instruction and the dialogue was inferred from logged prompts, reasoning and replies; it has not been tested by comparing replies.

## Canonical change

- Marinara-Engine `a1dc2d5787` on `change/CR080-game-dialogue-tone` (published), merged into local `main` as `492b926be1`. Remote `origin/main` stays parked.

## Behavior to retain

In `packages/server/src/services/game/gm-prompts.ts`:

- The standalone GM role has no joking instruction. The narrator's personality applies only to narration; dialogue follows each character's card and current emotional state.
- Planning the return of player agency says that no question or demand is required.
- `side` lines are brief secondary remarks, not banter.
- The sample worried line sounds worried, not curt.

The setup wizard label and the two Game Mode docs pages no longer call the narrator snarky.

Line labels and parsing are unchanged. The GM character card role is unchanged.

## Related local file

`prompts/Marinara Universal Preset - Natural Emotion.json` holds the revised Game Prompt (rules 4, 6 and 7). `prompts/` is ignored by Git, so the file is local only.

## Proof

- 15/15 focused Game Mode prompt regressions, server type check, and Prettier on the changed code pass.
- Manual check pending (user): compare replies in a real game.
