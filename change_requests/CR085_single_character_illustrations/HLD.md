# High-Level Design: CR085 Single-character illustrations in Game Mode

**Status:** Design agreed with the user on 2026-12-28. Implemented and merged into local fork `main`; see the [replay contract](REPLAY_CONTRACT.md).
**Repository:** Marinara Engine fork

## 1. Summary

A Game Mode illustration shows either one character, drawn from their own reference picture, or no people at all. The character is the one the moment is about. It is never the player's persona.

## 2. Current state

An illustration is a picture of a dramatic moment that temporarily replaces the background. Today:

1. The Scene effects model reads the finished turn, decides whether it deserves a picture, and lists every visible named character. It can include the persona, because it is not told who the persona is.
2. A text model rewrites the request from the full turn. It is told to preserve every visually important named character, up to six.
3. The engine attaches the reference pictures it can find. A character without one is still drawn, from text alone.
4. The current location's map picture is placed before character pictures. On an image service that accepts one reference, the character's picture is dropped.

The Gallery's **Illustrate** button skips step 1 and sends up to six names. Boss splash pictures send up to six fighters.

Result: group pictures, and characters whose faces are invented.

## 3. Requirements

1. An illustration request names one character or none.
2. A named character always has their reference picture attached. Otherwise the picture shows no people.
3. The character is the main character of the moment, chosen by the rule in section 4.
4. If the main character has no usable picture, the result is scenery. Another character is never substituted.
5. The persona is never the subject, and is not shown, including hands and arms.
6. The rule applies to automatic illustrations, the Gallery's **Illustrate** button, `/illustrate`, and boss splash pictures.
7. The rule is fixed behaviour, with no new setting.

### Unchanged

- How often illustrations happen and which moments qualify.
- Art style, scene image instructions, where the picture appears, and saving to the Gallery.
- Location backgrounds, NPC portraits, Storyboards, Roleplay and Conversation pictures, and custom image agents started from the Gallery.

## 4. Proposed solution

### Choosing the main character

The model is given this rule, in order:

1. The character who does or goes through the important thing: confesses, strikes the final blow, is revealed, dies.
2. If two matter equally, the one whose action or reaction carries the scene. In a confession, that is the person confessing.
3. If still tied, the one the text spends the most time on.
4. If the moment is not about a person, nobody.

Being present, speaking or being named first is not enough. If the moment is mainly about the persona, choose the person they are facing if that person is central to it, otherwise nobody.

The model chooses without being told who has a picture, so availability cannot influence the choice.

- **Automatic illustrations:** the Scene effects model chooses when it requests the picture. No extra AI request.
- **Illustrate button and boss splash:** nothing has chosen yet, so the engine makes one short extra AI request.

### Steps after the choice

1. **Check.** The engine finds the character and loads their picture. It uses scenery if there is no choice, the choice is the persona, the name is unknown, no picture can be read, **Send Avatar References** is off, or the image service accepts no references.
2. **Describe.** The text model writes the description under one of two rules. *One character:* only this person; everyone else is left out. *Scenery:* only the place, objects or aftermath; no people.
3. **Attach.** The character's picture goes first. The map picture is added only if there is room. Scenery may still use the map picture.
4. **Draw.** The final request names the one character and says nobody else may appear, or says there are no people.

The engine adds these rules outside the editable prompt templates, so a customised template cannot remove them. The optional prompt rewriting step gets the same rules.

### If something fails

- **The choice fails** (button or boss): use scenery.
- **The description fails:** use a simple description built from the character's name, or no one, plus location, weather and time. Never reuse the original request, which may describe several people.

### Checking its choices

The engine log records the chosen character, the reason, and why it switched to scenery when it did.

## 5. Examples

| Moment | Main character | Picture? | Result |
|---|---|---|---|
| Lyra defeats Korr | Lyra | Yes | Lyra alone |
| Korr confesses to Lyra | Korr | No | The setting, no people |
| The persona discovers a ruined city | Nobody | - | The city, no people |

## 6. Risks and limits

- **Judgement.** The choice is the model's and may sometimes differ from the user's.
- **Extra people.** The engine controls the request, not the drawing. An image service may still add a figure. Checking finished pictures is out of scope unless this proves to be a problem.
- **Lost interactions.** A kiss, duel or argument shows one side, or only the setting.
- **More scenery.** Games with many characters without pictures will get more scenery.
- **User edits.** If the user edits the prompt in the review window, their text is sent as written.

## 7. Validation

Automated checks cover the engine's rules (section 6 of the [implementation plan](IMPLEMENTATION_PLAN.md)). Whether the right character is chosen, and whether the image service obeys, needs a manual check in play.
