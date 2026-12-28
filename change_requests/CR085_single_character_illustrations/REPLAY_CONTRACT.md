# CR085: Single-character illustrations in Game Mode

Status: Implemented and merged into local fork `main`. Requested by the user on 2026-12-28. See the [HLD](HLD.md).

## Canonical change

- Marinara-Engine `11950407ea` and `a1c92ea2f0` on `change/CR085-single-character-illustrations` (published), merged into local `main` as `94d01bd7bd`. Remote `origin/main` stays parked.

## Behavior to retain

- A Game illustration shows the main character of the moment, with their own picture attached first, or no people. Never the persona, never a substitute.
- `services/game/illustration-subject.ts` holds the rules. `prepareGameIllustration` in `game.routes.ts` is the only path for both the preview and generation routes.
- Scene analysis returns one `mainCharacter`. The Illustrate button and boss splash send `subject: "choose"`, and the server makes one extra AI request. After prompt review the client returns `subject: "resolved"`, and nothing is chosen again.
- A chosen name matches a cast member exactly or as a shorter form. One shared word, such as a surname, is not enough. Names outside the game's cast give scenery, even if a library card has that name.
- `imageConnectionReferencePictureLimit` decides whether the image service passes a picture on, including per model for NanoGPT and SpicyAPI. If not, the result is scenery. A backup service that ignores pictures is not used for a character.
- A failed or malformed description becomes a plain one, never the original request or the raw reply.
- The rule is added after editable templates and after prompt rewriting. Storyboards leave `mainCharacter` undefined and keep several characters.

## Proof

- `game/illustration-subject.regression.ts` runs both routes against stand-in text and image services. Image appearance and Storyboard regressions were updated. `illustration-library-scope.regression.ts` was removed with the function it tested.
- `pnpm check` and the build in the primary checkout pass.
- Full suite on `a1c92ea2f0`: 1,979 of 1,995 files pass, counting a rerun of 468 at lower concurrency after the first run overloaded the machine. The other 16 also fail on `main` before this change (`5a1f29b166`). Several are caused by Windows refusing symlinks or `pnpm` missing from PATH.
- An independent review of `11950407ea` found seven defects, all fixed in `a1c92ea2f0`. The fixes were tested but not reviewed again.
- No test checks the model's judgement or whether an image service obeys. Manual check pending (user).
