# CR087: Character daily memories on v2.5.3

Status: Implemented and merged into local fork `main` on 2026-12-30, as directed by the user. Manual check pending (user).

Replays the parked daily-memories work (CR042, CR047, CR057, CR058, CR064, CR072, CR074, CR075) onto v2.5.3. Character emotions, shared chat context, Lorebook Keeper, prefill, Professor Mari and tracing were excluded by the user.

## Canonical change

- Branch `change/CR087-character-daily-memories` (published), tip `d3944646b3`, merged into local `main` as `67d4c0dab3`. Remote `origin/main` stays parked.

| CR | Commit | Outcome |
| --- | --- | --- |
| CR042 | `298b69e87a` | adapted: storage registration, editor sections, user identity, provider types |
| CR047 | `d1f74dd0bc` | reapplied; Character Briefing part dropped (retired) |
| CR057 | `6010d50cdc` | adapted: new injection point in the rewritten prompt assembly |
| CR058 | `51f4581306` | adapted: per-responder block in individual group chats |
| CR064 | `b602a967fe` | reapplied, with `058fdf75c3` and the daily-memory part of `326e387c1e` |
| CR072 | `1b10dac7eb` | reapplied; source-reading test dropped |
| CR074 | `139c08b4b0` | reapplied; trace attributes dropped (no tracing in this fork) |
| CR075 | `d39983ffb1` | reapplied |
| | `d3944646b3` | formatting, user documentation, one-line primary key for the launcher guard |

## Behavior to retain

- Memories belong to the character. Only Conversations are read; two are never mixed in one extraction.
- Automatic retrieval in Conversation, and in Roleplay with exactly one prompted character.
- In group Conversations with individual replies, each responder receives only their own memories.
- Shared multiplayer rooms never receive daily memories, by prompt or by tool.
- Regeneration keeps the active day until the replacement is complete.
- No fixed limit on the number of retrieved memories (original policy).
- The existing `character_daily_memor*` tables from the parked fork are used as they are.

## Proof

- All seven `pnpm check` lanes, locale checks and the regression layout check pass.
- Related regressions pass except `termux-client-build`, `sillytavern-import-fidelity` and `storage-writer-lock`, which fail the same way on `main` without this change.
- On a scratch copy of the user's data: 8 settings and 1,168 memories load, retrieval works for all 8 characters, and every recorded source whose messages still exist is rediscovered.
- No live model call was made and the primary checkout was not built, because the user's app was running.
