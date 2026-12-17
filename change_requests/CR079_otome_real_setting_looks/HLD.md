# CR079: Otome Hearth Real-Setting Looks

Status: Draft. Awaiting user approval.
Owner: Marinara-Agents fork (`adunato/Marinara-Agents`)
Scope: Otome Hearth paints character looks in a real setting instead of on a flat chroma or grey backdrop. Their cut-outs are made by Marinara's AI background remover instead of colour keying.

## Problem

Otome Hearth (`otome-forge`) paints every character look (portrait, outfit, side sprite, banner look) on a flat backdrop. `lookFraming` in `prompts.ts` appends `plain flat solid chroma <green|magenta|cyan> #XXXXXX background`, and every look call site passes `matte: true`. The add-on then asks Marinara to cut the person out with `engine: "builtin"` (`art/cutout.ts`): colour keying of that flat backdrop.

Evidence, gathered 2026-12-17 with Krea 2 Turbo, the Krea 2 Identity Edit LoRA, Beth's avatar and a fixed seed. Quality was judged by the user.

- Otome's exact look prompt on its chroma backdrop: the person is degraded, faces included.
- The same prompt with the add-on's own grey wording (`plain flat mid-grey background`): also degraded.
- The same prompt with the backdrop phrase replaced by `standing in a softly lit room, daylight from a window, background slightly out of focus`: good.
- Natural prompt plus real scene, and tag prompt plus real scene: good. Natural prompt plus chroma: degraded.
- Marinara's built-in colour keying on today's looks: poor.
- Marinara's AI remover (`backgroundremover`, U²-Net, run through Marinara's own `removeSpriteBackgroundPng` with `engine: "backgroundremover"`) on the real-setting look: good cut-out.

Expressions are edits of the look whose prompt preserves its background. They inherit whatever backdrop the look has.

## Goals

- Character looks are painted in a real, softly lit setting, never on a flat backdrop.
- Their cut-outs come from Marinara's AI background remover.
- Nothing changes for other art (places, CGs, keepsakes, selfies, couple photos).

## Proposed solution

### Look prompt (`prompts.ts`)

- `lookFraming` returns `full body, standing, neutral pose, standing in a softly lit room, daylight from a window, background slightly out of focus` whether or not `matte` is set. `lookMatte`/`MATTES` stop being used for looks.
- The look negative drops `MATTE_NEGATIVE` (`cast shadow, floor shadow, gradient background, colour spill`) and `busy background, scenery`. Both push the model back towards a flat backdrop.

### Cut-out engine (`art/cutout.ts`)

- `cutOut` requests `engine: "backgroundremover"` instead of `"builtin"` for revision ≥ 2. If the remover is missing or fails, Marinara returns an error rather than a colour-keyed result. The add-on already records that as a failed cut-out, and Home shows the uncut look.
- The client's `use-sprite-display.ts` makes the same choice for speaker sprites, so it changes the same way.

### Release

- Bump the Otome Hearth patch version, rebuild with the repository's builders, regenerate `fork-catalog/` (as in CR077 and CR078).

## Decisions for the user

1. **Scope.** Stickers, kittens and figurines also use the chroma backdrop (`prompts.ts` lines ~7109, 7162, 7209). No evidence was gathered for them. Proposed: looks only.
2. **Engine choice.** `"backgroundremover"` (proposed: deterministic, a missing remover shows the uncut look) or `"auto"`. With `"auto"`, a missing remover falls back to colour keying, which on a room background gives a bad cut-out.
3. **Setting wording.** One fixed room phrase for every look (proposed, the tested one), or a setting that follows the character's world.

## Dependency outside this CR: Marinara's AI remover

- The user installs it once with `pnpm backgroundremover:install` in Marinara-Engine.
- On today's PyTorch (2.16), `backgroundremover` 0.4.5 cannot load its `u2net.pth`: PyTorch ≥ 2.6 refuses old-format checkpoints by default. Marinara then silently falls back to colour keying.
- The test worked with `TORCH_FORCE_NO_WEIGHTS_ONLY_LOAD=1`. Marinara passes its environment to the remover, so the user adds that line to the Engine `.env` (agents do not open `.env`).
- A durable Engine fix (pin `torch<2.6` in `scripts/install-backgroundremover.mjs`) would be a separate Marinara-Engine CR. The Engine fork is currently parked at upstream.

## Risks

- **Expressions** keep the room background, so their cut-outs also depend on the AI remover. The CPU run takes a few seconds per image.
- **Uncut looks** now show a room wherever the add-on falls back to them (Home while a cut-out is pending or failed, phone stickers).
- **Existing art** is unchanged. Each character needs repainting to benefit.
- **Cut-out quality** was checked on one look only. Hair and loose clothing edges vary.
- **Security.** The remover's model is only loadable with PyTorch's weights-only check disabled (user decision, 2026-12-17).

## Validation

- Update the existing Otome Hearth prompt and cut-out tests for the new framing, negative and engine; run the otome suite and the repository gates used in CR077.
- Render check: a repainted look through the user's ComfyUI connection, its cut-out, and one expression. The user judges the quality.
- Manual (user): update Otome Hearth from the fork catalogue, repaint a character, check Home and the reader sprites.
