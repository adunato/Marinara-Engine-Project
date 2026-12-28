# Implementation Plan: CR085 Single-character illustrations

**Status:** Implemented. See the [HLD](HLD.md).
**Branch:** `change/CR085-single-character-illustrations`, from fork `main` (`5a1f29b166` when written), in a dedicated worktree.

## 1. Prerequisites

- No dependency on another CR, no database change, no new setting.
- Read `packages/client/.instructions.md` before the client edit.

## 2. Findings that shape the work

- `/game/generate-assets/preview` and `/game/generate-assets` in `game.routes.ts` contain near-identical illustration code. The rule must live in one shared function used by both.
- `mergeSummarizedIllustration` ignores an empty character list and keeps the old names, so "nobody" cannot be expressed today.
- After a prompt review the client sends the resolved prompt and characters back without the narration. The server must recognise that the choice is already made, and must not choose again.
- `sceneWrapCharacterNames` in `GameSurface.tsx` puts the persona, or "Player", first. The scene analysis prompt does not use that list; it only reached a model through the Illustrate button's request.
- `resolveSceneIllustrationReferenceImageLimit` returns 1 for some services, and the map picture is currently given that place.
- `collectIllustrationCharacterAssets` and `generateSceneIllustration` are also used by Storyboards. Their default behaviour must not change.

## 3. Tasks

1. **Request shape** (`packages/shared/src/types/sidecar.ts`, `packages/shared/src/schemas/game-routes.schema.ts`): illustrations carry one main character or none, and can state that the choice is already resolved. Storyboards keep multi-character support. Older clients that send several names must not fail validation.
2. **Scene effects model** (`scene-analyzer.ts`, `scene-postprocess.ts`, and the structured output in `sidecar-inference.service.ts`): add the selection rule, exclude the persona, and return at most one name. Cover both the built-in model and a connected model.
3. **Shared resolver** (new server module, for example `services/game/illustration-subject.ts`): choose when needed, exclude the persona, load the picture, and return either one character with their picture or scenery with a reason. Log the outcome.
4. **Description** (`game.routes.ts` summarizer): add the one-character or scenery rule outside the editable template, drop "every visually important named character" and "max 6", drop the hands and arms exception, and replace the fallback with the simple description.
5. **Final prompt** (`game-asset-generation.ts`, dynamic prompt rewriting in `game.routes.ts`): append the same rule after the template and to the rewriting step, for Game illustrations only.
6. **Reference order** (`game.routes.ts`): character first, map picture if there is room, and correct wording about which attached picture is which.
7. **Routes** (`game.routes.ts`): use the resolver in both the preview and generation routes.
8. **Client** (`GameSurface.tsx`): the Illustrate button and boss splash send no character list and leave the choice to the server; return the resolved choice after a prompt review.
9. **Docs**: update the Game Mode section of `docs/media/illustrator-agent.md`.

## 4. Order

1, 3, 2, 4 to 7, 8, 9. One commit series on one branch.

## 5. Not to change

Storyboards, NPC portraits, location backgrounds, Roleplay and Conversation pictures, the waiting rule between illustrations, and which moments qualify.

## 6. Verification

One focused regression file covering:

- one character with a picture: one name and their picture, attached first;
- main character without a picture: scenery, with no substitute even when another character has one;
- persona chosen, unknown name, references off, or a service that accepts none: scenery;
- a service that accepts one reference: the character's picture wins over the map picture;
- "nobody" survives the description step;
- a failed description never sends the original multi-character text;
- a customised template still gets the rule;
- preview and generation give the same subject, and a reviewed request is not chosen again;
- Storyboards still send several characters.

Then existing illustration and storyboard regressions, `pnpm check`, and a build in the primary checkout after merge.

**Manual check (user):** play until an automatic illustration appears, and use **Illustrate** on a scene with several characters. Confirm that the right character is chosen, matches their picture and is alone.

## 7. Rollback

Revert the merge commit. No stored data changes, and existing pictures are unaffected.
