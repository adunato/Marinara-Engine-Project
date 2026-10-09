# Low-Level Design: CR076 Archive Chats

Status: Approved for implementation (2026-10-09)

## 1. Change Overview

Persist nullable archive state on ordinary chats and expose idempotent archive/restore routes. Server storage guards target writes and awareness-source dependencies through file-backed transactions; scheduler, generation, and dependent awareness work are cancelled or revalidated at the archive boundary. Client chat views remain navigable and readable while archived, with mutation controls disabled.

## 2. File Changes

### `packages/shared/src/types/chat.ts`

**Action:** Modify

Add `archivedAt: string | null` to `Chat`. Treat absent legacy data as `null` during normalization so existing records stay active. API responses and list/detail state preserve this property.

### `packages/server/src/db/schema/chats.ts`

**Action:** Modify

Add the optional serialized field to the file-backed chat row schema with legacy normalization to `null`. No SQL migration is expected.

### `packages/server/src/services/storage/chat-lifecycle.service.ts`

**Action:** Create

Centralize archive eligibility and write ordering, using the injected `app.db` instance as the transaction owner. Export:

- `assertChatActive(chatId): Promise<void>` for preflight checks; throw the existing route error shape with status 409 and code `CHAT_ARCHIVED` for an archived target.
- `getArchivedChatIds(chatIds): Promise<Set<string>>` for filtering eligible awareness sources and archived-source memory records.
- `withEligibleChatsWrite<T>({ targetChatId?, sourceChatIds? }, write: (tx: FileBackedTransaction) => Promise<T>): Promise<T>` to check eligibility and run associated file-backed writes in one short transaction owned by the same injected database instance.
- `setChatArchivedAt(chatId, archivedAt: Chat['archivedAt']): Promise<Chat>` for idempotent state changes; a missing chat returns 404.
- `runWithChatSourceScope<T>({ targetChatId, sourceConversationIds: readonly string[] }, operation: () => Promise<T>): Promise<T>` and `getScopedSourceIds(targetChatId)` for async provenance. Store immutable, deduplicated snapshots in `AsyncLocalStorage`, not a shared host or global per-target map. Nested scopes for the same target union source IDs; a different target gets an isolated scope and the parent scope is restored on exit. A detached timer/spawn created inside the scope retains that immutable snapshot; work started outside the scope passes explicit source IDs.

The service receives the owning `app.db` instance, and callers use that same instance. Use the existing file-backed store's proven reentrant transaction context: a nested transaction call on the exact same database/context reuses the active transaction. Do not infer this guarantee for a different database instance or cross-database work, and do not put network calls or unrelated service side effects inside the transaction callback. Do not introduce a process-local lock as the correctness boundary. Final eligibility gates combine explicit source IDs with `getScopedSourceIds(targetChatId)` only for the matching target. Archive/restore administration runs without inheriting a chat-source scope. An archived target returns 409 `CHAT_ARCHIVED`; an archived awareness source suppresses the dependent operation according to its caller contract.

### `packages/server/src/services/storage/chats.storage.ts`

**Action:** Modify

Normalize old rows to `archivedAt: null`. Guard `createMessage` and batch message insertion through `withEligibleChatsWrite`, keeping each operation's related row writes in the guarded transaction. Audit all direct message inserts and route them through the same lifecycle boundary; capability persistence paths are specifically handled below.

### `packages/server/src/routes/chats.routes.ts`

**Action:** Modify

Register `POST /api/chats/:chatId/archive` and `POST /api/chats/:chatId/restore`. Both accept an empty body and return `200 { chat: Chat }`; repeated requests are idempotent, and an unknown chat returns 404. Archive updates state using `setChatArchivedAt`, then aborts target generation and informs scheduler/dependency registries before returning. Restore clears the timestamp without replaying missed triggers. Preserve the complete row in backup/restore serialization; transcript imports create new active chats. Leave Professor Mari's separate lifecycle unchanged.

### `packages/server/src/services/capability-packages/capability-persistence.service.ts`

**Action:** Modify

Guard capability-driven direct message inserts with the same transaction boundary as ordinary message writes. Do not permit this persistence path to bypass the archived-target check.

### `packages/server/src/routes/conversation.routes.ts`

**Action:** Modify

Check target chat eligibility before the first presence, status, activity, or request side effect. Reject archived chat mutations with 409 `CHAT_ARCHIVED`. Recheck at write boundaries for any message/activity persistence not already covered by `chats.storage.ts`.

### `packages/server/src/routes/generate.routes.ts`

**Action:** Modify

Register active generations with their target chat and all source chat IDs actually used by awareness, including final Game dice-pool and spatial owner-turn context. Wrap capability prepare/finalize callbacks in `runWithChatSourceScope` without changing the long-lived provider signature. Forward explicit sources for work queued outside that scope. On archive, abort the target's active generation and generations depending on the archived source. Revalidate the union of explicit and matching-target scoped sources before publishing stream chunks and before every final visible or hidden message write. Guard final writes using `withEligibleChatsWrite`; output already published before archive commits cannot be retracted, but no later output or write may proceed.

### `packages/server/src/services/conversation/autonomous-candidates.ts`

**Action:** Modify

Exclude archived chats from server autonomous candidate selection. Candidate selection is a filter; dispatch must still recheck eligibility because state can change after selection.

### `packages/server/src/services/conversation/server-autonomous-scheduler.service.ts`

**Action:** Modify

Index delayed timers by chat. When a chat is archived, cancel its indexed timers. Recheck eligibility at dispatch to discard work already dequeued or scheduled before archival.

### `packages/server/src/services/conversation/awareness.service.ts`

**Action:** Modify

Build awareness context together with the unique IDs of source conversations whose content was actually included, including final Game dice-pool and spatial owner-turn sources. Retain a string-returning compatibility wrapper if current callers require it. Register the source IDs with the active-generation dependency registry so an archive transition can abort dependent work.

### `packages/server/src/services/conversation/current-day-context.service.ts`

**Action:** Modify

Filter archived conversations before including messages in current-day awareness. Return provenance IDs with the context; IDs must represent only sources that contributed content.

### `packages/server/src/services/character-daily-memories/formation.service.ts`

**Action:** Modify

Exclude archived source chats when constructing awareness for memory formation. Persist generated memory output inside `withEligibleChatsWrite` using the attributed source chat IDs so an archive transition cannot be followed by a commit based on that source. Records without source-chat attribution retain their existing behavior.

### `packages/server/src/services/character-daily-memories/retrieval.service.ts`

**Action:** Modify

Filter historical memories attributed to archived chats from retrieval and preview results. Memories without a source-chat attribution remain eligible. Restoring a source chat makes its attributed memories eligible again; do not rebuild or rewrite stored memories.

### `packages/server/src/services/storage/character-daily-memories.storage.ts`

**Action:** Modify if required by transaction API

Provide transaction-scoped persistence for the formation write if the existing storage interface cannot accept the lifecycle transaction. Keep the operation inside the caller's `withEligibleChatsWrite` transaction; do not start a nested transaction.

### `packages/server/src/routes/character-daily-memories.routes.ts`

**Action:** Modify

Ensure preview and retrieval route projections use the archive-aware retrieval behavior. Do not alter manual or imported records that have no source-chat attribution.

### `packages/client/src/hooks/use-chats.ts`

**Action:** Modify

Expose archive and restore mutations, update the affected chat in detail and list caches, and stop the current chat's active generation on successful archive. Preserve archived rows in normal list and search results.

### `packages/client/src/hooks/use-background-autonomous.ts`

**Action:** Modify

Skip archived chats in client background candidate selection and per-chat delayed timers. Cancel timers when archive state changes. Server dispatch checks remain authoritative for stale tabs.

### `packages/client/src/components/chat/ChatSidebar.tsx`

**Action:** Modify

Keep archived chats visible, subdued, and marked with an accessible archived label. Provide archive/restore actions and retain normal navigation and read access.

### `packages/client/src/components/chat/ChatArea.tsx`

**Action:** Modify

For archived Conversation, Roleplay, and Game chats, preserve reading, navigation, and copy controls while disabling message submission, generation, scene/mode mutation, and other chat mutations. Keep restore available.

### `packages/client/src/components/chat/ConversationAutonomousEffects.tsx`

**Action:** Modify

Do not start or continue polling/autonomous effects for archived chats. Clear per-chat pending client timers when archive state changes.

### Chat mode composers, localization resources, and chat-state store in `packages/client`

**Action:** Modify

Apply the read-only archived state consistently to Conversation, Roleplay, and Game composers and mutation affordances; add localized archive/restore/archived labels; keep the archived flag synchronized with chat-list and detail state. Preserve readable history and unaffected non-chat controls.

### `scripts/regressions/chat-archive.regression.ts`

**Action:** Create

Cover archive/restore API shape, idempotence, 404/409 behavior, legacy normalization, guarded message and capability writes, pre-side-effect rejection, candidate/scheduler cancellation and dispatch recheck, backup preservation, and active transcript-import behavior.

### `scripts/regressions/chat-archive-awareness.regression.ts`

**Action:** Create

Cover source-scope isolation: concurrent writes for the same active target with source sets A and B must show archiving A blocks the delayed A write while B proceeds; nested same-target scopes union; detached work retains its immutable snapshot; external queued work passes explicit IDs. Also cover archived-source filtering, dependent-generation abort/revalidation, no post-archive stream publication/final write, source-attributed Daily Memory filtering/formation, and restore eligibility without trigger replay.

### Additional activity and chat-attributed writer routes

**Action:** Modify

Guard chat-target mutations before their first side effect in `packages/server/src/routes/scene.routes.ts`, `encounter.routes.ts`, `turn-games.routes.ts`, `game.routes.ts`, and `avatars.routes.ts`. `packages/server/src/services/game/checkpoint.service.ts` must preserve target/source chat IDs and use the lifecycle boundary. Administrative cancellation and cleanup that creates no content or autonomous activity may finish after archive.

Guard the used storage paths `packages/server/src/services/storage/game-state.storage.ts`, `game-engine-state.storage.ts`, `game-storyboards.storage.ts`, and `game-scene-videos.storage.ts` for chat-target or source-attributed writes. Guard chat-attributed operations in `packages/server/src/services/image/generated-image-entity-gallery.ts` and `packages/server/src/services/storage/persona-gallery.storage.ts`; leave unrelated gallery actions unchanged. Core-owned direct writers are `packages/server/src/services/storage/game-dice-pools.storage.ts` and `packages/server/src/services/spatial-context/owner-turn.ts`; use the same eligibility gate for target and source IDs.

`packages/server/src/services/generation/game-journal-runtime.ts` forwards optional source IDs from the metadata queue into the lifecycle guard. Preserve lock order by entering the metadata queue before source gating; do not place an outer lifecycle gate around queue entry. Spatial-context storage and the turn-game runner call through guarded providers/engine paths and do not require direct edits. Any additional writer found during implementation must be added here before editing.

Capability prepare/finalize callbacks run under async-local source scopes. For the same target, nested scopes union immutable deduplicated source snapshots; a different target is isolated and the parent scope is restored afterward. Async context propagates to detached timers/spawns, so work created inside the scope retains the snapshot after the callback returns. Jobs queued outside the scope carry explicit IDs. Final writes combine explicit IDs with only the matching target's scoped IDs. No shared host or global per-target mutable source state is introduced. Archive/restore administration does not inherit a source scope.

### `docs/chats/archive-restore.md`

**Action:** Create

Explain how to archive and restore from a chat-row action, what stays available in archived chats, the effect on future activity/awareness, and backup/import behavior. Keep the guide user-facing; do not describe internal route or transaction details.

## 3. Cross-File Dependencies

1. `Chat.archivedAt`, row normalization, and `chat-lifecycle.service.ts` establish persisted state and the serialized eligibility/write boundary on one injected database instance.
2. Chat routes, generation, conversation handlers, capability persistence, game/scene/encounter/avatar routes, their storage paths, and both autonomous schedulers use that boundary and cancel work at archive time.
3. Awareness builders provide source provenance; generation registration uses it to cancel dependent work and revalidate before publication and persistence. Daily Memory formation and retrieval apply the same source eligibility rule.
4. Client hooks and components reflect server state for list, navigation, timers, and read-only controls; stale clients are still stopped by server guards.

## 4. File Change Summary

| File | Action | Purpose |
| --- | --- | --- |
| `packages/shared/src/types/chat.ts` | Modify | Shared nullable archive state |
| `packages/server/src/db/schema/chats.ts` | Modify | Persist and normalize archive state |
| `packages/server/src/services/storage/chat-lifecycle.service.ts` | Create | Eligibility checks and guarded transaction API using the injected app database |
| `packages/server/src/services/storage/chats.storage.ts` | Modify | Guard message and batch writes |
| `packages/server/src/routes/chats.routes.ts` | Modify | Archive/restore endpoints and backup/import compatibility |
| `packages/server/src/services/capability-packages/capability-persistence.service.ts` | Modify | Guard capability-driven direct inserts |
| `packages/server/src/routes/conversation.routes.ts` | Modify | Reject before side effects |
| `packages/server/src/routes/generate.routes.ts` | Modify | Abort/revalidate target and awareness-dependent work |
| `packages/server/src/services/conversation/autonomous-candidates.ts` | Modify | Exclude archived candidates |
| `packages/server/src/services/conversation/server-autonomous-scheduler.service.ts` | Modify | Cancel timers and recheck dispatch |
| `packages/server/src/services/conversation/awareness.service.ts` | Modify | Return context source provenance |
| `packages/server/src/services/conversation/current-day-context.service.ts` | Modify | Filter archived awareness sources |
| `packages/server/src/services/character-daily-memories/formation.service.ts` | Modify | Filter and guard source-dependent formation |
| `packages/server/src/services/character-daily-memories/retrieval.service.ts` | Modify | Filter source-attributed archived memories |
| `packages/server/src/services/storage/character-daily-memories.storage.ts` | Modify if required | Support transaction-scoped formation writes |
| `packages/server/src/routes/character-daily-memories.routes.ts` | Modify | Return archive-aware retrieval/preview |
| `packages/server/src/routes/scene.routes.ts`, `packages/server/src/routes/encounter.routes.ts`, `packages/server/src/routes/turn-games.routes.ts`, `packages/server/src/routes/game.routes.ts`, `packages/server/src/routes/avatars.routes.ts` | Modify | Guard chat-target mutations before side effects |
| `packages/server/src/services/game/checkpoint.service.ts`, `packages/server/src/services/generation/game-journal-runtime.ts` | Modify | Forward source IDs and guard attributed persistence without changing queue lock order |
| `packages/server/src/services/storage/game-state.storage.ts`, `packages/server/src/services/storage/game-engine-state.storage.ts`, `packages/server/src/services/storage/game-storyboards.storage.ts`, `packages/server/src/services/storage/game-scene-videos.storage.ts` | Modify | Guard chat-attributed writes |
| `packages/server/src/services/image/generated-image-entity-gallery.ts`, `packages/server/src/services/storage/persona-gallery.storage.ts` | Modify | Guard only chat-attributed gallery operations |
| `packages/server/src/services/storage/game-dice-pools.storage.ts`, `packages/server/src/services/spatial-context/owner-turn.ts` | Modify | Guard final Game context writes with all source IDs |
| `packages/client/src/hooks/use-chats.ts` | Modify | Mutations and cache/timer updates |
| `packages/client/src/hooks/use-background-autonomous.ts` | Modify | Stop archived client scheduling |
| `packages/client/src/components/chat/ChatSidebar.tsx` | Modify | Visible archived rows and actions |
| `packages/client/src/components/chat/ChatArea.tsx` | Modify | Read-only chat behavior |
| `packages/client/src/components/chat/ConversationAutonomousEffects.tsx` | Modify | Suppress polling for archived chats |
| Chat mode composers, localization resources, and chat-state store in `packages/client` | Modify | Consistent controls and labels across modes |
| `scripts/regressions/chat-archive.regression.ts` | Create | Core lifecycle regression coverage |
| `scripts/regressions/chat-archive-awareness.regression.ts` | Create | Awareness and dependent-write regression coverage |
| `docs/chats/archive-restore.md` | Create | User instructions for archive/restore behavior |
