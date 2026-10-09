# CR076 — Archive Chats

Status: Approved for implementation (2026-10-09)
Owner: Marinara Engine
Scope: Reversible archival of ordinary chat conversations and exclusion from autonomous activity and cross-chat awareness

## Problem

Users need to retain conversations without having them continue to participate in background activity. Today a chat has no archive state, and archived chats cannot be excluded consistently from autonomous scheduling, chat activity, or awareness supplied to other chats.

## Goals

- Let a user archive and restore an ordinary chat.
- Keep archived chats visible and readable, with a subdued appearance and a clear archived marker.
- Prevent archived chats from sending messages or generating autonomous activity, including activity from stale clients or already queued work.
- Prevent archived chats from contributing to awareness in other chats, including work that began before the archive transition.
- Preserve chat history and settings, and restore future eligibility without replaying triggers missed while archived.

## Proposed solution

Add an optional persisted `archivedAt` timestamp to ordinary chat records. A missing or null value means active. Archive and restore operations are reversible and idempotent, preserve the existing chat data, and return the updated chat. Archived chats remain in the normal chat list and search results. The UI dims them, marks them as archived, keeps their history readable, and disables sending and generation until restored.

Enforce archive state throughout the activity lifecycle. Client autonomous effects skip archived chats. Server candidate selection excludes them; indexed scheduler timers and queued work are cancelled, with a dispatch-time recheck for work already dequeued. Request handlers reject archived chats before changing presence, status, activity timestamps, or other state. A shared lifecycle service uses the injected `app.db` to check target/source eligibility and guard file-backed writes in one transaction. All direct message/activity writers, including Game, Scene, Encounter, Avatar, spatial, checkpoint, gallery, and capability persistence paths, use this boundary. Nested transaction calls are safe only when they reuse the exact same database instance and existing file-backed transaction context; callbacks must not perform network or unrelated service work. Administrative cancellation and run cleanup may finish after archive if they create no conversation content or autonomous activity.

Filter archived chats from shared-awareness source selection and return provenance IDs for source conversations whose content was actually included. Register those dependencies with active generations. Archiving a source aborts dependent work, and stream publication and final writes revalidate source eligibility. Content already published before the archive transition commits cannot be recalled.

For Daily Memory formation, archived source chats are excluded and source-dependent writes use the same eligibility boundary. Retrieval and preview omit memories with an explicit archived source-chat attribution. Records without source-chat attribution retain their existing behavior. Restoring a source makes its attributed memories eligible again without rebuilding them.

Restore makes the chat eligible for future triggers; it does not replay triggers that arrived while archived. This change covers ordinary chats. Professor Mari's separate lifecycle is out of scope.

## Invariants

1. An archived chat's content and settings remain intact and readable.
2. Once the archive transition succeeds, no queued or in-flight autonomous work can publish new conversation content or trigger new activity for that chat. Administrative cancellation and cleanup may finish without producing content or activity.
3. An archived chat contributes no source content to awareness consumed by other chats, including contexts used after the archive transition.
4. Restoring a chat does not replay work missed during its archived period.
5. Legacy records without `archivedAt` continue to behave as active chats.

## Risks

- Activity and message writes may use multiple routes and storage operations; a partial audit could leave a path that acts on an archived chat.
- Cancelling generation alone may not stop a late message write. Archive and final writes need a serialized or otherwise race-safe boundary.
- Awareness context may already have been prepared when a source chat is archived; filtering only at source selection would not satisfy immediate exclusion.
- Chat lists, search, backup/restore, import, and platform-specific callers may serialize chat records differently and need compatibility checks.

## Validation

- Cover archive/restore idempotence, persistence across restart, legacy records, list/search visibility, and backup/import behavior.
- Verify archived requests are rejected before presence/status/activity side effects and that candidate selection and client polling skip archived chats.
- Exercise queued and in-flight generation races; prove no message or activity write can commit after archive succeeds.
- Verify archived chats are excluded from newly prepared awareness and that already prepared contexts cannot be consumed after archive.
- Verify archived-source Daily Memories are excluded from formation, retrieval, and preview; unsourced manual/imported memories remain eligible.
- Verify restoration permits future work without replaying missed triggers.
- Run focused regressions and the repository baseline `pnpm check` for this substantive cross-cutting change. Discuss focused Playwright E2E coverage after behavior is implemented, following the repository workflow.
