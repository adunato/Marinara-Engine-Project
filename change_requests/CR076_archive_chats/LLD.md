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

Persist `archivedAt` and a private `lifecycleEpoch` on the file-backed `chats` row. Normalize missing `archivedAt` to `null` and missing `lifecycleEpoch` to `0`; do not add the epoch to the public shared `Chat` type or API responses. No SQL migration is expected.

### `packages/server/src/services/storage/chat-lifecycle.service.ts`

**Action:** Create

Centralize archive eligibility and write ordering, using the injected `app.db` instance as the transaction owner. Export:

- `assertChatActive(chatId): Promise<void>` for preflight checks; throw the existing route error shape with status 409 and code `CHAT_ARCHIVED` for an archived target.
- `getArchivedChatIds(chatIds): Promise<Set<string>>` for filtering eligible awareness sources and archived-source memory records.
- `withEligibleChatsWrite<T>({ targetChatId?, sourceChatIds?, lifecycleTokens? }, write: (tx: FileBackedTransaction) => Promise<T>): Promise<T>` to check eligibility and run associated file-backed writes in one short transaction owned by the same injected database instance. Preserve the existing ID-only call form; generation paths pass their original lifecycle tokens too.
- `setChatArchivedAt(chatId, archivedAt: Chat['archivedAt']): Promise<Chat>` for idempotent state changes; a missing chat returns 404.
- `runWithChatSourceScope<T>({ targetToken, sourceTokens: readonly ChatLifecycleToken[] }, operation: () => Promise<T>): Promise<T>` and `getScopedSourceIds(targetChatId)` for async provenance. Define the private token as `{ chatId, lifecycleEpoch }`. Source-selection helpers capture tokens before reading or rendering source content and return them alongside existing source IDs; generation/capability work consumes those exact tokens without a fresh lookup. Store immutable, deduplicated snapshots in `AsyncLocalStorage`, not a shared host or global per-target map. Nested scopes for the same target union source tokens but retain the original target token; a different target gets an isolated scope and the parent scope is restored on exit. A detached timer/spawn created inside the scope retains that immutable snapshot; work started outside the scope passes explicit source tokens.
- `getScopedLifecycleTokens(targetChatId)` (or an equivalent internal accessor) for final-write/publication gates that need captured epochs as well as source IDs.

The service receives the owning `app.db` instance, and callers use that same instance. `setChatArchivedAt` increments `lifecycleEpoch` in the same ordered transaction as an actual state transition; repeated idempotent archive/restore calls do not increment it. Use the existing file-backed store's proven reentrant transaction context: a nested transaction call on the exact same database/context reuses the active transaction. Do not infer this guarantee for a different database instance or cross-database work, and do not put network calls or unrelated service side effects inside the transaction callback. Do not introduce a process-local lock as the correctness boundary. Final eligibility gates combine explicit source tokens with matching-target scoped tokens; they validate the captured tokens without looking up replacement epochs. Reject if any captured epoch is stale, even when the chat has since been restored. Archive/restore administration runs without inheriting a chat-source scope. An archived target returns 409 `CHAT_ARCHIVED`; an archived awareness source suppresses the dependent operation according to its caller contract.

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

Check target chat eligibility before the first presence, status, activity, or request side effect. Capture the target admission token and carry it to delayed/final operations. Reject archived chat mutations with 409 `CHAT_ARCHIVED`; also reject stale target tokens if the chat was archived and restored while the operation ran. Recheck at write boundaries for any message/activity persistence not already covered by `chats.storage.ts`.

### `packages/server/src/routes/generate.routes.ts`

**Action:** Modify

Register active generations with their target token and all source tokens actually used by awareness, including final Game dice-pool and spatial owner-turn context. Wrap capability prepare/finalize callbacks in `runWithChatSourceScope` without changing the long-lived provider signature. Awareness and final Game context builders return original source tokens with existing source IDs; generation consumes those exact tokens rather than re-fetching current epochs. Forward explicit source tokens for work queued outside that scope. On archive, abort the target's active generation and generations depending on the archived source. Revalidate captured explicit and matching-target scoped tokens before publishing stream chunks and before every final visible or hidden message write. Once a token becomes stale, permanently block publication from that SSE run, even after restore; future work must start under fresh tokens. Guard final writes using `withEligibleChatsWrite`; output already published before archive commits cannot be retracted.

### `packages/server/src/services/conversation/autonomous-candidates.ts`

**Action:** Modify

Exclude archived chats from server autonomous candidate selection. Candidate selection is a filter; dispatch must still recheck eligibility because state can change after selection.

### `packages/server/src/services/conversation/server-autonomous-scheduler.service.ts`

**Action:** Modify

Index delayed timers by chat. When a chat is archived, cancel its indexed timers. Recheck eligibility at dispatch to discard work already dequeued or scheduled before archival.

### `packages/server/src/services/conversation/awareness.service.ts`

**Action:** Modify

Build awareness context together with unique source conversation IDs and lifecycle tokens, captured before reading or rendering source content. Include final Game dice-pool and spatial owner-turn sources. Retain existing ID projections and any string-returning compatibility wrapper required by callers; pass the original tokens to generation so an archive/restore cycle cannot replace them with fresh epochs.

### `packages/server/src/services/conversation/current-day-context.service.ts`

**Action:** Modify

Filter archived conversations before including messages in current-day awareness. Return provenance IDs and original lifecycle tokens with the context; IDs/tokens must represent only sources that contributed content, and tokens are captured before source reads.

### `packages/server/src/services/character-daily-memories/formation.service.ts`

**Action:** Modify

Capture a source-only lifecycle token before memory formation begins. Exclude already archived sources, and gate both final memory writes and successful-formation bookkeeping with the captured token so archive/restore during formation cannot publish stale results. Records without source-chat attribution retain their existing behavior.

### `packages/server/src/services/character-daily-memories/retrieval.service.ts`

**Action:** Modify

Filter historical memories attributed to archived chats from retrieval and preview results. Records without a source-chat attribution retain their existing behavior. Restoring a source chat makes its attributed memories eligible again; do not rebuild or rewrite stored memories.

### `packages/server/src/services/storage/character-daily-memories.storage.ts`

**Action:** Modify if required by transaction API

Provide transaction-scoped persistence for the formation write if the existing storage interface cannot accept the lifecycle transaction. Keep it inside the caller's `withEligibleChatsWrite` operation and reuse the same injected `app.db` transaction context; do not open a separate or cross-database transaction.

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

Cover archive/restore API shape, idempotence, 404/409 behavior, legacy normalization (`lifecycleEpoch: 0`), one epoch increment per actual transition, unchanged public `Chat` payload, guarded message/capability writes, pre-side-effect rejection, candidate/scheduler cancellation and dispatch recheck, backup preservation, and active transcript-import behavior.

### `scripts/regressions/chat-archive-awareness.regression.ts`

**Action:** Create

Cover epoch idempotence and stale-target/source-token rejection after archive and restore. Cover source-scope isolation: concurrent writes for the same active target with source sets A and B must show archiving A blocks the delayed A write while B proceeds; nested same-target scopes union; detached work retains its immutable snapshot; external queued work passes explicit tokens. Assert awareness/Game source tokens are captured before context reads and generation never refreshes them. Also cover archived-source filtering, dependent-generation abort/revalidation, permanent SSE-run publication block, source-attributed Daily Memory filtering/formation, and fresh future work after restore without trigger replay.

### Additional activity and chat-attributed writer routes

**Action:** Modify

Guard chat-target mutations before their first side effect in `packages/server/src/routes/scene.routes.ts`, `encounter.routes.ts`, `turn-games.routes.ts`, `game.routes.ts`, and `avatars.routes.ts`. Capture the target admission token in each async request path and carry it to the final mutation so a restore cannot revive old work. `packages/server/src/services/game/checkpoint.service.ts` must preserve target/source chat IDs/tokens and use the lifecycle boundary. Administrative cancellation and empty-status cleanup may finish after archive without creating content or autonomous activity.

Guard the used storage paths `packages/server/src/services/storage/game-state.storage.ts`, `game-engine-state.storage.ts`, `game-storyboards.storage.ts`, and `game-scene-videos.storage.ts` for chat-target or source-attributed writes. Guard chat-attributed operations in `packages/server/src/services/image/generated-image-entity-gallery.ts` and `packages/server/src/services/storage/persona-gallery.storage.ts`; leave unrelated gallery actions unchanged. Core-owned direct writers are `packages/server/src/services/storage/game-dice-pools.storage.ts` and `packages/server/src/services/spatial-context/owner-turn.ts`; capture source lifecycle tokens before reading/rendering their context, return them alongside existing IDs, and pass those original tokens to the final eligibility gate.

`packages/server/src/services/generation/game-journal-runtime.ts` forwards optional source tokens from the metadata queue into the lifecycle guard. Preserve lock order by entering the metadata queue before source gating; do not place an outer lifecycle gate around queue entry. Spatial-context storage and the turn-game runner call through guarded providers/engine paths and do not require direct edits. Any additional writer found during implementation must be added here before editing.

Capability prepare/finalize callbacks run under async-local source scopes carrying the target admission token and source tokens captured before source reads. For the same target, nested scopes union immutable deduplicated source snapshots while retaining the original target token; a different target is isolated and the parent scope is restored afterward. Async context propagates to detached timers/spawns, so work created inside the scope retains the snapshot after the callback returns. Jobs queued outside the scope carry explicit source tokens. Final writes combine explicit tokens with only the matching target's scoped tokens and reject stale epochs; they never refresh a token after archive or restore. No shared host or global per-target mutable source state is introduced. Archive/restore administration does not inherit a source scope.

### `docs/chats/archive-restore.md`

**Action:** Create

Explain how to archive and restore from a chat-row action, what stays available in archived chats, the effect on future activity/awareness, and backup/import behavior. Keep the guide user-facing; do not describe internal route or transaction details.

## 3. Cross-File Dependencies

1. `Chat.archivedAt`, private row `lifecycleEpoch`, normalization, and `chat-lifecycle.service.ts` establish persisted state and the serialized eligibility/write boundary on one injected database instance.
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
| `packages/server/src/services/game/checkpoint.service.ts`, `packages/server/src/services/generation/game-journal-runtime.ts` | Modify | Forward source tokens and guard attributed persistence without changing queue lock order |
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
