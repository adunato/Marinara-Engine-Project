# CR091: Source chats for Conversations

Status: Implemented and merged into local fork `main`. Manual check pending (user). Approved by the user on 2027-01-02.

## Problem

The user talks to a main character and wants to talk about them with a side character. The side character could not see the main Conversation: Cross-Chat Awareness needs a shared character, and Source Chats worked only in Roleplay. Both read today's messages only.

## Behavior to retain

- **Chat Settings → Source Chats** exists in Conversations and offers other Conversations only. It reuses the `chat_context_sources` rows of CR088.
- Each reply, regenerated ones included, reads the last days of a picked chat in full. `sourceChatFullDays` counts today: default 2 (the user's choice), 1 to 30.
- Older days use the source chat's own week summary, else its day summary, each with key details. A day with no summary yet is read in full, because a chat's summaries are only written when it replies again.
- Days whose messages are all hidden from the AI are left out, summary included.
- One direction only. Character memories are not shared. Shared multiplayer rooms never receive source chats.
- When the prompt does not fit, the sources' earlier days go first, then the chat's own oldest messages, then the sources' recent days. `contextDropFirst` marks the first block.
- Cross-Chat Awareness skips picked chats. Branches of a Conversation keep their source chats.
- Roleplay and Scene source chats are unchanged: today's messages only (the user's choice).

## Canonical change

Branch `change/CR091-conversation-source-chats` (published), tip `48efdfc36a`, based on `main` `70290533e3`, merged into local `main` as `c2a5fcad8a`. Remote `origin/main` stays parked. Depends on CR088.

## Proof

- `pnpm check` and the primary build pass.
- New regression `chat/conversation-source-chats` and new browser test `conversation-source-chats.e2e.ts` pass; `chat-settings-sections.e2e.ts` passes with Source Chats added to its lists (the Roleplay entry was missing since CR088). Browser tests ran in installed Chrome, desktop and phone size; WebKit was not installed.
- 75 chat, prompt and multiplayer regressions: `sillytavern-import-fidelity` fails the same on `main`; `multiplayer-control-security` is flaky under load on both and passes alone.
- Not tried with a real model.
