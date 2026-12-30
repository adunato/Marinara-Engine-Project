# CR088: Cross-chat awareness on v2.5.3

Status: Implemented and merged into local fork `main` on 2026-12-30, as directed by the user. Manual check pending (user).

Replays the parked cross-chat work (CR059, CR060, CR061, CR049) onto v2.5.3.

## Canonical change

- Branch `change/CR088-cross-chat-awareness` (published), tip `c7d88f88ea`, merged into local `main` as `262b38cb81`. Remote `origin/main` stays parked.

| CR | Commit | Outcome |
| --- | --- | --- |
| CR059 | `776f1d3fc5` | adapted: rewritten prompt assembly, shared-room and whisper rules, new chat settings sections |
| CR060 | `99d583bd75` | rewritten by hand: Scene creation was redone upstream (package origins, cast, persona, preset, starred profile, one active Scene) |
| CR061 | `64957c3b41` | adapted: the setup window's newer choices apply to empty Scenes; clones keep the source chats |
| CR049 | `e0b11aea9b` | reapplied; editor reconciliation dropped because the editor now merges refreshed cards itself |
| | `c7d88f88ea` | test and documentation: Scenes started from a Game read it live too |

## Behavior to retain

- A Conversation reply sees today's messages from the character's other Conversations. Roleplay chats read only the Source Chats picked for them.
- The block is atomic: whole or left out with a notice, never cut. It has no fixed token budget.
- Shared multiplayer rooms never receive messages from other chats.
- `/scene [description]` makes no model call and creates no messages. The user's words are kept, unchanged, as editable Scene Instructions.
- A create request without an `intent` is a planned Scene, so packages keep working.
- A Scene has the chat it started from as its first source chat and stores no copy of its history. A package origin is not a chat, so its history is stored.
- Failed Scene setup leaves no chat and frees the origin.
- The per-character switch stops only new Scene summaries.
- The existing `chat_context_sources` rows from the parked fork are used as they are.

## Proof

- All seven `pnpm check` lanes, the locale checks and the regression layout check pass.
- Related regressions pass (chat, scene, conversation, generation, roleplay, multiplayer, characters, prompt, storage), except `sillytavern-import-fidelity` and `storage-writer-lock`, which already failed on `main` before CR087 and CR088.
- New regressions: `chat/current-day-context`, `chat/empty-scene`, `chat/session-memories`.
- The primary checkout is built from the merge. No live model call was made and the UI was not opened.
