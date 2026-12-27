# Implementation Plan: CR082 Attributes, checks and relationships

**Status:** Built, reviewed and pushed on 2026-12-27; merged into each fork `main` the same day at the user's request; validation in play is pending. Section 4 describes 0.1.0; after playing it the user had skills, events and relationships between characters removed in 0.2.0, as the HLD now describes. Differences from this plan are marked *(build)* in the HLD. The user approved the [HLD](HLD.md) and the build on 2026-12-27.
**Branch:** `change/CR082-attributes-checks-relationships` in both repositories, from each fork `main`.

## 1. Summary

The engine change comes first because the add-on depends on it. The add-on keeps all rules in one plain JavaScript module that runs both in the check tool (server) and on screen (client), so both always show the same numbers.

## 2. Findings that shaped the plan

- Marinara already saves each relationship tag on the reply it came from. If check results are saved there too, current values can be calculated from the chat. This replaces the separately saved history in the first HLD and removes the ways it could drift.
- An add-on tool receives only the chat id. It also needs to know which reply is being written, or a regenerated reply would start from the wrong values.
- The narrator instructions are sent in two parts: a stable part that providers can cache and a part that changes each turn. Check instructions go in the first, current values in the second.
- Dice text appears in the check line, dice notation, "never skip a check", the DICE block, the thrown-die note and the closing reminder. Reputation text appears in the tag line, the character list, the party prompt and world creation.

## 3. Engine work

1. **Manifest** (`capability-package.schema.ts`): `contributions.gameSurface.provides` with `checks.tool` and `reputation`, and `keepOnScreen` beside it; new interface version; validation that a named tool comes with the `tools` permission.
2. **Ownership** (new server module): read the game's selected Experience from the installed list. An installed add-on keeps ownership even if its code fails. Shared rooms and other games own nothing.
3. **Prompt** (`gm-prompts.ts`, `party-prompts.ts`): leave out dice and reputation text; insert the add-on's instructions and current values.
4. **Turn** (`generate.routes.ts`): withhold `roll_dice`; skip Marinara's dice passes; remove leftover tags; refuse a reply that contains a success/failure fork; save check results on the reply.
5. **Tool context**: which reply is being written, and a key that stays the same while the same reply is retried.
6. **World creation** (`game.routes.ts`): no Bonds widget when reputation is owned.
7. **Client** (`GameSurface.tsx`, `GameInput.tsx`): keep declared screen parts, hide the dice button, never use the backup roll.
8. **Docs and tests**: interface documentation, one regression file, existing prompt tests unchanged.

## 4. Add-on work (`packages/traits-and-ties`)

1. **Rules module**: validation of generated values, difficulty, bonus, result, effects, and calculation of current values from the chat.
2. **Server**: check tool, instructions and current values.
3. **Client**: preparation and review screen, check card, characters and relationships panel, history, editing, clearing the text abilities.
4. **Relationship events**: one narrator tag (`gm-verbs.json`).
5. **Package**: build script, README, changelog, cover, guidance, catalogue and fork catalogue.

## 5. Order

Engine 1-6, engine tests, engine client, add-on rules with tests, add-on server, add-on client, packaging, then a scripted game in a browser with a fake AI.

## 6. Low-level design

Not needed. The engine edits are gates at known places, and the add-on is new code behind one rules module.

## 7. Checks

- Engine: `pnpm check`, the new regression file, and existing prompt, dice and add-on regressions.
- Add-on: rules and tool tests, package validation, lint and format.
- Together: a scripted game on a temporary data folder, never the user's data.
- Independent review of both diffs, because the change touches a shared interface and saved data.
- Left for the user: a real game with their own AI connection.
