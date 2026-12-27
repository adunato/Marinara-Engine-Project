# High-Level Design: CR082 Attributes, checks and relationships for Game Mode

**Status:** Approved by the user 2026-12-27, with the prototype stage and model test removed at their request
**Repository:** Marinara-Agents fork (new add-on). No Marinara Engine changes.
**Working name:** Traits and Ties (package id `traits-and-ties`)

## 1. Summary

A new Game Mode add-on that:

1. replaces the text character sheet with numeric attributes, for the player and the characters;
2. works out the difficulty of dice checks with fixed rules instead of letting the AI choose a number;
3. replaces the single "Bonds" value with several relationship values per person, which affect checks and change by fixed rules.

The AI invents the attributes, skills and relationship types for each new game, so they fit that world. A school game might get Charm and Rivalry; a horror game might get Composure and Suspicion.

The AI decides **what** is happening. The add-on decides the **numbers**, and shows its working on screen.

## 2. Current State

**Character sheet.** World creation writes short text lists of abilities, strengths and weaknesses for each character. They largely repeat the character card and do not affect dice.

**Checks.** The narrator AI picks any skill name and a difficulty from 1 to 20. Marinara rolls a d20 and adds a bonus from hidden combat stats. Flirtation, for example, uses the combat stat called Skill, and Persuasion uses Luck. By default the narrator writes a success and a failure version in one reply, and Marinara keeps the one that matches the roll.

**Relationships.** Bonds is an on-screen widget with one value per party member. The narrator changes it freely. Side characters have a separate single reputation value. Neither affects checks.

**What the design builds on.** All of this exists today:

- An *Experience* is an add-on that is selected in the game setup wizard and stays with that game. It can draw inside the game screen and hold back Start Game while it prepares.
- An add-on can offer the narrator a *tool*. The narrator asks for it, Marinara runs the add-on's code, and the narrator is called again with the result. The built-in `roll_dice` tool works the same way. Add-on tools are always offered, whatever the user's tool settings, if the AI provider supports tools.
- An add-on can add text to the narrator's instructions every turn.
- An Experience can save its own state against each reply. That state follows regenerated replies, branches and checkpoints.

## 3. Requirements

### Functional requirements

- Attributes, skills, relationship types and relationship events are created by the AI after the world exists. None are hard-coded.
- The player's persona and every party member have numeric attributes. They replace the text abilities, strengths and weaknesses.
- The player can review and edit the generated values before the game starts.
- The narrator decides when a check is needed and picks a skill from the game's list.
- Code calculates the difficulty, rolls the dice and decides the result.
- Relationships have several values per person, affect checks, and change by fixed amounts.
- The player can see the full calculation for every check.

### Constraints

- Add-on only, with no Marinara Engine changes.
- A turn without a check makes no extra AI request. A turn with a check normally makes one extra.
- Existing games and games without the add-on do not change.
- Combat, items, sessions, world creation and narration stay as they are.

## 4. Expected Outcome

| | Before | After |
|---|---|---|
| Character sheet | Text lists that do not affect dice | Numeric attributes that affect every check |
| Skill | Any name the narrator writes | One from this game's list |
| Difficulty | Number chosen by the narrator | Calculated from attributes and relationships |
| Bonus | Hidden combat stat | The attribute that matches the skill |
| Scene | Success and failure versions, one discarded | One version, written after the result is known |
| Relationships | One value, changed freely, no effect on checks | Several values, changed by fixed rules, used in checks |
| On screen | Total, one bonus and one difficulty | Every number and where it came from |

## 5. Proposed Design

### Decision: build it as an Experience

Only an Experience can draw inside the game screen and hold back Start Game for the review. An ordinary add-on would be limited to the Chat Settings panel.

The cost: Marinara hides the party bar, map button, on-screen widgets and story clocks while an Experience that draws its own screen runs the game. The add-on supplies its own party and relationship panel. **The map button, story clocks and other widgets are not available in these games in this version.**

### Decision: use a tool for checks

The result is known before the scene is written, so the success/failure fork is not needed. The second request happens only when the narrator asks for a check.

### Decision: rewrite Marinara's built-in check instructions

Marinara tells the narrator to write its own check tag, which triggers the old roll. The add-on removes those instructions instead of arguing against them.

It uses Marinara's existing find-and-replace rules (Regex Scripts). A rule tied to a party member runs on the whole Game Mode prompt just before it is sent, built-in instructions included. The add-on installs a small set of rules that:

- replace the check-tag instruction with "call the check tool";
- remove the success/failure fork instructions and examples;
- change the closing reminder from "a check tag" to "a check tool call".

Ordinary number rolls, such as damage, are left alone.

The rules only work in Traits and Ties games. Each rule looks for a marker saved in the game, and without it the rule matches nothing. The same character can therefore be used in ordinary games, which keep the normal dice.

This was tested on 2026-12-27 by running Marinara's real instruction and find-and-replace code on a sample prompt. All check-tag and fork instructions were removed when the marker was present, and nothing changed when it was absent or for an unrelated character. It has not been run in a live game.

### Flow A: creating a game

1. The user selects Traits and Ties in the setup wizard. Everything else in the wizard works as today.
2. Marinara creates the world, as today.
3. The add-on makes **one AI request** containing the finished world, characters and persona. The reply lists attributes, skills, relationship types, relationship events and everyone's starting values.
4. Code checks the reply: names match real characters, every skill points to a real attribute, and values are in range.
5. The review screen opens. The user edits, regenerates or accepts.
6. The add-on saves the values, clears the text abilities, strengths and weaknesses, and installs the instruction rules. Start Game becomes available.

### Flow B: a turn with a check

1. The user types: "I tell Mira she looks nice, hoping she'll go out with me."
2. **AI request 1.** The narrator receives the normal prompt, the add-on's rules and skill list, and the check tool. It replies with a tool request: Flirtation, aimed at Mira.
3. **Add-on code.** It calculates the difficulty, rolls, decides the result and applies the fixed relationship change.
4. **AI request 2.** The narrator receives the result and writes one scene to match.
5. The card and the updated relationships appear with the reply.

### Flow C: a turn without a check

The narrator answers request 1 with the scene. There is no second request.

### Flow D: something important happens without a check

The narrator can add one hidden tag to its normal reply, naming who was affected and an event from the game's list, such as "promise broken". Marinara removes the tag from the text and passes it to the add-on, which applies the fixed change. This makes no extra request. Marinara accepts one such tag per reply.

### Rules

Attributes run from 1 to 10, with 5 as average. Relationship values run from 0 to 10.

**Bonus** = attribute − 5.

**Difficulty when someone opposes the action:**

| Part | Amount |
|---|---|
| Starting difficulty | 10 |
| Their opposing attribute | attribute − 5 |
| Relationship value that helps this skill | minus half the value, rounded down |
| Relationship value that hinders this skill | plus half the value, rounded down |

The final difficulty is kept between 5 and 20.

**Difficulty when nobody opposes the action:** the narrator chooses easy (8), normal (12) or hard (16).

**Result:** d20 + bonus. Equal to or above the difficulty is a success. A 1 or a 20 has no special effect.

**Example.** The player's Charm is 6. Mira's Insight is 7, her attraction 4 and her rivalry 2. Difficulty is 10 + 2 − 2 + 1 = **11**. A roll of 14 + 1 = **15**, a success. Mira's attraction rises from 4 to 5.

## 6. Backend Changes

All in the new add-on.

- **World values request.** Uses Marinara's existing generation request for Experiences. That request has a size limit, so character text is shortened evenly to fit. An invalid reply is retried once, then shown as an error with a Retry button.
- **Check tool.** Takes the skill, who attempts it (the player by default), the target if any, and easy/normal/hard if nobody opposes it. An unknown skill or character returns an error listing the valid names, so the narrator can correct itself.
- **Repeated requests.** If the narrator asks for the same check twice while writing one reply, it gets the same result, so it cannot re-roll until it succeeds.
- **Narrator instructions.** Added every turn: when a check is needed, how to use the tool, the skill and event lists, and current relationships for the people present. The AI is told the result, not the calculation.
- **Instruction rules.** Created when the first game is set up and extended with each new game's party members. They appear in the user's Regex Scripts list under a clear name, because that is where Marinara keeps them. The add-on checks them each time a game opens and restores any that are missing, switched off or changed.
- **Relationship changes.** Each skill has fixed success and failure effects, and each event a fixed effect. Each effect changes one value by 1 or 2.
- **Other chats.** Marinara offers add-on tools in every chat while the add-on is installed. In any chat that is not a Traits and Ties game, the tool changes nothing and replies that it is not available.

## 7. UI and User Experience Changes

**Setup wizard.** Traits and Ties appears in the Experiences section. Selecting it turns off the generated widgets, which include Bonds.

**Review screen (before Start Game).**
- A table of attributes for the player and each party member, all editable.
- The skill list, showing the attribute each skill uses and what opposes it.
- Starting relationship values, all editable.
- Regenerate and Accept buttons, plus loading and error states.

**During play.**
- **Check card.** A short line with the reply, such as "Flirtation on Mira: 15 vs 11, success". Clicking it shows each part of the difficulty, the roll, the bonus and any relationship change.
- **Characters and relationships panel.** Portraits, attributes and relationship values, with the latest change marked.
- **History.** Earlier checks can be opened again, for as long as Marinara keeps the saved state (the latest 100 saved replies).

**Editing during play.** Values can be changed in the panel. Edits apply from the next check.

## 8. Data and State

| Data | Contents | Stored in |
|---|---|---|
| World rules | Attributes, skills, relationship types, events | The game's own record |
| Current values | Everyone's attributes and relationships now | The game's own record, where the check tool can read them |
| Per-reply history | Values before and after the reply, and its checks | Marinara's saved state for Experiences, tied to that reply |

- **Relationships have a direction.** Mira's feelings about the player are separate from the player's feelings about Mira. The add-on stores how each character feels about the player and how party members feel about each other. It does not store the player's own feelings.
- **Regenerating a reply** starts from the values before that reply and rolls again, so changes never add up twice.
- **Switching between versions of a reply, branching or restoring a checkpoint** restores the values saved with the reply on screen.
- **New characters met during play** start with average attributes and neutral relationships at their first check. The user can edit them. This avoids an extra AI request.
- **Session end.** Marinara rewrites character cards at the end of a session, which can bring back the text abilities. The add-on clears them again.

There is no database change and no migration. The add-on is available only for new games.

## 9. Interfaces and Integrations

The add-on uses these existing Marinara features: Experience setup and start preparation, Experience generation, Experience saved state, add-on tools, add-on narrator instructions, narrator tags, and Regex Scripts. It needs permission to read and write chats, add narrator instructions, provide tools and draw UI.

It is published through the existing fork catalogue.

## 10. Error and Edge-Case Behaviour

| Situation | Behaviour |
|---|---|
| The AI connection does not support tools | Shown on the review screen. Start Game stays blocked until a suitable connection is chosen. |
| The narrator writes the old check tag anyway | Unlikely, because it is no longer told about it. Marinara would still roll it, so the add-on detects it, says the roll did not use this game's rules, and offers to regenerate the reply. |
| The game has no party members | Not supported, because the instruction rules need one. The review screen says so. |
| The narrator describes an uncertain action without a check | Nothing is rolled. This is an AI judgement error. |
| The narrator forgets a relationship tag | Relationships do not change. The user can edit the value. |
| The game screen is closed while a reply with a relationship tag is being written | That tag is lost. The user can edit the value. |
| The reply is stopped or fails after the roll | The roll is kept and reused when the turn is retried. |
| The game uses a Marinara ruleset | Not supported. The review screen says so, because the ruleset has its own checks and stats. |
| Multiplayer room | Not available. Marinara does not run Experiences or add-on tools there. |

## 11. Risks

1. **A Marinara update could reword the built-in instructions,** and the rules would then stop matching. An automated test compares the rules with Marinara's real instructions and must pass before each Marinara update is adopted.
2. **The narrator may ask for too many or too few checks.** This is also adjusted through the wording.
3. **A turn with a check costs more.** The second request sends the story again, so input roughly doubles for that turn.

## 12. Delivery

The add-on is built and delivered as one change. There is no separate prototype and no test of the AI model.

## 13. Validation Considerations

- **Automated:** no check-tag or fork instruction left in the full prompt sent by a Traits and Ties game, and ordinary games' prompts unchanged; difficulty and result calculations, value limits, validation of the AI's generated values, repeated checks, regenerating and switching replies, branches, checkpoints, and other chats being left alone.
- **Integration:** the tool running through Marinara's real tool loop with a scripted AI reply.
- **Manual (user):** one new game from setup through several turns, a regenerated reply and a session end.

## 14. Open Questions

None that block the design. The numbers in the rules (starting difficulty, easy/normal/hard, size of changes) are starting points to tune after playing.

## 15. Design Summary

- One new Experience add-on, with no engine changes.
- One extra AI request when the game is created, and normally one more on turns that need a check.
- The AI chooses the skill and target. Code decides difficulty, roll, result and relationship changes.
- Marinara's own check instructions are removed from these games' prompts, so the old roll is not requested.
- Every calculation is visible to the player.
- The map button, story clocks and other widgets are not available in these games in this version.
- Built as one change, with no prototype stage.
