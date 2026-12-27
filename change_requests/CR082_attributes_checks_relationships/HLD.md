# High-Level Design: CR082 Attributes, checks and relationships for Game Mode

**Status:** Approved by the user 2026-12-27, including the Marinara Engine change. Details marked *(planning)* were settled while writing the implementation plan, and *(build)* while building.
**Repositories:** Marinara-Agents fork (new add-on) and Marinara Engine fork (general settings the add-on uses)
**Working name:** Traits and Ties (package id `traits-and-ties`)

## 1. Summary

A new Game Mode add-on that:

1. replaces the text character sheet with numeric attributes, for the player and the characters;
2. works out the difficulty of dice checks with fixed rules instead of letting the AI choose a number;
3. replaces the single "Bonds" value with several relationship values per person, which affect checks and change by fixed rules.

The AI invents the attributes, skills and relationship types for each new game, so they fit that world. A school game might get Charm and Rivalry; a horror game might get Composure and Suspicion.

The AI decides **what** is happening. The add-on decides the **numbers**, and shows its working on screen.

Marinara Engine gets a small, general change: an add-on can declare that it handles checks and reputation, and Marinara then leaves its own versions out. The engine contains nothing specific to this add-on.

## 2. Current State

**Character sheet.** World creation writes short text lists of abilities, strengths and weaknesses for each character. They largely repeat the character card and do not affect dice.

**Checks.** The narrator AI picks any skill name and a difficulty from 1 to 20. Marinara rolls a d20 and adds a bonus from hidden combat stats. Flirtation, for example, uses the combat stat called Skill, and Persuasion uses Luck. By default the narrator writes a success and a failure version in one reply, and Marinara keeps the one that matches the roll.

**Relationships.** Bonds is an on-screen widget with one value per party member. The narrator changes it freely. Side characters have a separate single reputation value. Neither affects checks.

**What the design builds on.** All of this exists today:

- An *Experience* is an add-on that is selected in the game setup wizard and stays with that game. It can draw inside the game screen and hold back Start Game while it prepares.
- An add-on can offer the narrator a *tool*. The narrator asks for it, Marinara runs the add-on's code, and the narrator is called again with the result. The built-in `roll_dice` tool works the same way. Add-on tools are always offered, whatever the user's tool settings, if the AI provider supports tools.
- An add-on can add text to the narrator's instructions every turn.
- An Experience can already tell Marinara that it handles **inventory**, and Marinara then leaves its inventory instructions out. No such setting exists for checks, reputation or the parts of the screen that are hidden.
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
- Marinara's own dice instructions are never sent to the AI in these games, and its story dice never roll.
- The map, party bar, widgets and story clocks stay available.

### Constraints

- Engine changes are general settings that any add-on can use. Attributes, difficulty rules and relationships stay in the add-on.
- A turn without a check makes no extra AI request. A turn with a check normally makes one extra.
- Existing games and games without the add-on do not change.
- The combat screen, items, sessions, world creation and narration stay as they are. The combat screen keeps its own dice.
- Random amounts in the story, such as damage or gold, do not need dice. The narrator may choose them.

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

Marinara currently hides the party bar, map, on-screen widgets and story clocks for any Experience that draws its own screen. The engine change lets the add-on keep them.

### Decision: use a tool for checks

The result is known before the scene is written, so the success/failure fork is not needed. The second request happens only when the narrator asks for a check.

### Decision: let an add-on declare which systems it handles

Marinara's inventory setting is extended into a set of parameters:

| Parameter | Meaning | This add-on |
|---|---|---|
| `inventory` (exists) | The add-on handles items | Not set, Marinara keeps it |
| `checks` | The add-on handles checks and all story dice | Set |
| `checks.tool` | The add-on tool the AI calls for a check | The check tool |
| `checks.instructions` | Text that takes the place of Marinara's dice instructions | How to use the tool, plus this game's skill list |
| `reputation` | The add-on handles relationships and reputation | Set |
| `keepOnScreen` | Built-in screen parts that stay visible: map, party bar, widgets, story clocks. Declared beside the ownership settings, not inside them *(build)* | All four |

If a parameter is not set, Marinara behaves exactly as it does today.

**Ownership is fixed; only the text varies.** Everything except `checks.instructions` is written in the add-on's own description file (its manifest). The instructions come from the add-on's code each turn, because skills differ by game. If that code fails or is slow, the turn has no check instructions, but the old dice do not come back.

Only the Experience selected for a game can use these parameters, and only in that game.

**Rejected alternatives:** arguing against Marinara's instructions in the prompt (unreliable), editing the prompt with find-and-replace rules (fragile, and cannot stop a roll), a standalone game mode (rebuilds about nine narrator systems and their screens), and putting the difficulty formula in the engine (every rule change would become an engine change).

### Flow A: creating a game

1. The user selects Traits and Ties in the setup wizard. Everything else in the wizard works as today.
2. Marinara creates the world, as today.
3. The add-on makes **one AI request** containing the finished world, characters and persona. The reply lists attributes, skills, relationship types, relationship events and everyone's starting values.
4. Code checks the reply: names match real characters, every skill points to a real attribute, and values are in range.
5. The review screen opens. The user edits, regenerates or accepts.
6. The add-on saves the values and clears the text abilities, strengths and weaknesses. Start Game becomes available.

### Flow B: a turn with a check

1. The user types: "I tell Mira she looks nice, hoping she'll go out with me."
2. **AI request 1.** The narrator receives the normal prompt with the add-on's check instructions in place of Marinara's, and the check tool. It replies with a tool request: Flirtation, aimed at Mira.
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

### Marinara Engine

**Before the AI request, when the add-on handles checks:**
- All dice instructions are left out: the check tag, "never skip a check", other dice notations, the success/failure fork, number rolls, and the closing reminder about check tags.
- The add-on's check instructions go in the same place.
- The built-in `roll_dice` tool is not offered, even if the user has turned tools on.

**After the reply, when the add-on handles checks:** any leftover check, dice or fork tag is removed without rolling. If the AI wrote a success/failure fork, the reply is treated as failed and the user is offered a retry, because there is no result to choose between the two halves.

**When the add-on handles reputation:** the reputation instruction is left out, also from scene analysis *(build)*, a leftover reputation tag changes nothing, and world creation is not asked to design a Bonds widget. Other widgets are still created.

This applies to every way a game turn can start: the opening, normal messages, retry, regenerate, choices, item use, timed prompts and the end of a fight. 

### Add-on

- **World values request.** Uses Marinara's existing generation request for Experiences. That request has a size limit, so character text is shortened evenly to fit. An invalid reply is retried once, then shown as an error with a Retry button.
- **Check tool.** Takes the skill, who attempts it (the player by default), the target if any, and easy/normal/hard if nobody opposes it. An unknown skill or character returns an error listing the valid names, so the narrator can correct itself.
- **Which reply a check belongs to** *(planning)*. Marinara tells the tool which reply is being written, so a regenerated reply starts from the right values.
- **Repeated requests.** If the narrator asks for the same check twice while writing one reply, it gets the same result, so it cannot re-roll until it succeeds. A retry after a failed attempt keeps the die, but only the checks the retry asks for count *(build)*.
- **Narrator instructions.** Supplied every turn: when a check is needed, how to use the tool, the skill and event lists, and current relationships for the people present. The AI is told the result, not the calculation.
- **Relationship changes.** Each skill has fixed success and failure effects, and each event a fixed effect. Each effect changes one value by 1 or 2.
- **Other chats** *(build)*. Marinara normally offers add-on tools in every chat while the add-on is installed. A tool declared under `checks` is the exception: the engine offers it only in that add-on's own games. If it is called elsewhere anyway, it changes nothing and replies that it is not available.

## 7. UI and User Experience Changes

**Setup wizard.** Traits and Ties appears in the Experiences section. Generated widgets still work, without Bonds.

**Review screen (before Start Game).**
- A table of attributes for the player and each party member, all editable.
- The skill list, showing the attribute each skill uses and what opposes it.
- Starting relationship values, all editable.
- Regenerate and Accept buttons, plus loading and error states.

**During play.**
- **Existing screen.** The map, party bar, widgets and story clocks stay where they are. The add-on's panel is placed so it does not cover them.
- **Player dice.** Marinara's own dice button is hidden in these games, because the add-on rolls. Its backup roll for unresolved checks is also switched off.
- **Check card.** A short line with the reply, such as "Flirtation on Mira: 15 vs 11, success". Clicking it shows each part of the difficulty, the roll, the bonus and any relationship change.
- **Characters and relationships panel.** Opened from a button. It shows attributes and relationship values, with the latest change marked.
- **History.** Earlier checks can be opened again for as long as their reply is in the chat.

**Editing during play.** Values can be changed in the panel. Edits apply from the next check.

## 8. Data and State

| Data | Contents | Stored in |
|---|---|---|
| World rules | Attributes, skills, relationship types, events | The game's own record |
| Starting values and edits | The accepted starting values, and later edits by the user | The game's own record |
| Checks and events | Each check's full calculation and effect, and each relationship event | On the reply itself, per version of that reply *(planning)* |

- **Current values are calculated, not stored** *(planning)*. They are the starting values, plus the effects saved on each reply shown in the chat, plus the user's edits. Regenerating, switching versions, branching and checkpoints therefore cannot leave the numbers out of step with the story. Marinara saves each check's result on its reply, which is one more small general addition.
- **Relationships have a direction.** Mira's feelings about the player are separate from the player's feelings about Mira. The add-on stores how each character feels about the player and how party members feel about each other. It does not store the player's own feelings.
- **Regenerating a reply** starts from the values before that reply and rolls again, so changes never add up twice.
- **Switching between versions of a reply, branching or restoring a checkpoint** restores the values saved with the reply on screen. A restored checkpoint uses the values at the time it was saved, which Marinara records on the restore marker *(build)*.
- **The user's own edits** stay when the reply they were made on is deleted *(build)*.
- **New characters met during play** start with average attributes and neutral relationships at their first check. The user can edit them. This avoids an extra AI request. The narrator must say that the person is new *(build)*; otherwise a misspelt name returns an error with the valid names instead of creating a stranger.
- **New session** *(build)*. Marinara starts each session as a new chat. The add-on moves the last session's final values into it before Start Game, with no AI request.
- **Session end.** Marinara rewrites character cards at the end of a session, which can bring back the text abilities. The add-on clears them again.

The per-game data above belongs to the add-on. The engine's only new record is the check result on each reply. There is no database change and no migration. The add-on is available only for new games.

## 9. Interfaces and Integrations

The add-on uses these existing Marinara features: Experience setup and start preparation, Experience generation, add-on tools, add-on narrator instructions, and narrator tags. It needs permission to read and write chats, add narrator instructions, provide tools and draw UI.

The new parameters are a new version of Marinara's add-on interface. The add-on requires that version, so it cannot be installed on a Marinara without them.

The add-on is published through the existing fork catalogue. The engine change is written so it can be offered to Marinara's developers. Offering it is a separate decision for the user.

## 10. Error and Edge-Case Behaviour

| Situation | Behaviour |
|---|---|
| A separate connection asks for the checks | Marinara asks it before every reply and gives it one try. Continuing a reply cannot ask for a check. Stated in the README. |
| The AI connection does not support tools | Shown on the review screen, with a list of connections that do. Start Game stays blocked until a suitable connection is chosen. |
| The narrator writes an old check or dice tag anyway | Marinara removes it and does not roll. |
| The add-on's code fails or is slow during a turn | No check is available that turn. The old dice do not come back. |
| The add-on is uninstalled | Marinara handles the game normally again, including its own dice. |
| The narrator describes an uncertain action without a check | Nothing is rolled. This is an AI judgement error. |
| The narrator forgets a relationship tag | Relationships do not change. The user can edit the value. |
| The game screen is closed while a reply is being written | Nothing is lost. Checks and relationship tags are saved with the reply. |
| The reply is stopped or fails after the roll | The roll is kept and reused when the turn is retried. |
| The game uses a Marinara ruleset | Not supported. The review screen says so, because the ruleset has its own checks and stats. |
| Multiplayer room | Not available. Marinara does not run Experiences or add-on tools there. |

## 11. Risks

1. **The engine change must be carried through Marinara updates.** It touches the narrator instructions, reply handling and game screen, which change often. It is kept small, and automated tests cover each parameter.
2. **The narrator may ask for too many or too few checks.** This is adjusted through the add-on's wording.
3. **A turn with a check costs more.** The second request sends the story again, so input roughly doubles for that turn.

## 12. Delivery

One change request covers both repositories. The engine change is built first, then the add-on on top of it, and they are delivered together. There is no separate prototype and no test of the AI model.

## 13. Validation Considerations

- **Automated, engine:** no built-in dice or reputation instruction in the prompt when the add-on handles them, for every way a turn can start; leftover tags removed with no roll; the add-on failing does not restore the old dice; each screen part kept or hidden as declared; and with nothing declared, prompts and behaviour identical to today, including for PixelForge.
- **Automated, add-on:** difficulty and result calculations, value limits, validation of the AI's generated values, repeated checks, regenerating and switching replies, branches, checkpoints, and other chats being left alone.
- **Integration:** the tool running through Marinara's real tool loop with a scripted AI reply.
- **Manual (user):** one new game from setup through several turns, a regenerated reply and a session end.

## 14. Open Questions

None that block the design. The numbers in the rules (starting difficulty, easy/normal/hard, size of changes) are starting points to tune after playing.

## 15. Design Summary

- One new Experience add-on, plus a small general engine change.
- The engine only needs to know that an add-on handles checks and reputation. All rules stay in the add-on.
- One extra AI request when the game is created, and normally one more on turns that need a check.
- The AI chooses the skill and target. Code decides difficulty, roll, result and relationship changes.
- Marinara's dice instructions are never sent in these games, and its story dice cannot roll.
- Every calculation is visible to the player.
- The map, party bar, widgets and story clocks stay.
- Built as one change, with no prototype stage.
