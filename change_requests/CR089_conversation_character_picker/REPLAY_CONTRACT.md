# CR089: Character picker in Conversation chats, Manual order only

Status: Implemented and merged into local fork `main`. Approved by the user on 2026-12-31.

## Problem

In a Conversation group set to Individual and Manual, nobody replies until called, but the message bar had no button to choose who speaks. The only ways were `@mention`, replying to a message, or `/guided respond as`.

## Canonical change

On `change/CR089-conversation-character-picker` (published), merged into local `main` as `157c8766c8`. Remote `origin/main` stays parked.

- `3f49301cfe`: cherry-pick of Pasta-Devs `7da1a72303` (their issue 10225). Already in Pasta-Devs `main` (2.5.4): **drop this commit when aligning to a baseline that contains it.**
- `706263a54f`: the fork's own rule, shown only in Manual. **Keep this commit.**

## Behavior to retain

- In Conversation, the Trigger Response button shows only when Mode is Individual, Response Order is Manual, and the chat has more than one character. Pasta-Devs shows it in every group Conversation.
- Picking a character makes them reply at once, without a presence delay. A reply still waiting out its delay is dropped. With Guide swipes/regens on, the draft guides the reply.
- Roleplay is unchanged.

## Proof

- `e2e/roleplay-commands.e2e.ts`, run against the production build in installed Chrome at desktop and phone size: the Conversation picker test passes, including hidden in Sequential, Smart and Grouped. The two Roleplay picker tests pass; one desktop case timed out on the first cold run, then passed 3 of 3 repeats.
- Client and E2E type checks, lint on the touched client files and builds pass. The full `pnpm check` was not run.
- Manual check pending (user).
